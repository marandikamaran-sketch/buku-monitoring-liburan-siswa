-- Buku Monitoring Liburan Siswa
-- Jalankan seluruh skrip ini melalui Supabase Dashboard > SQL Editor.

create schema if not exists extensions;
create extension if not exists pgcrypto with schema extensions;

-- Data laporan yang dikirim orang tua.
-- Kunci akses disimpan dalam bentuk hash dan tidak dibaca oleh aplikasi browser.
create table if not exists public.student_reports (
  id uuid primary key,
  student_name text not null,
  student_class text not null,
  tasks jsonb not null default '[]'::jsonb,
  records jsonb not null default '{}'::jsonb,
  access_key_hash text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists student_reports_student_name_idx
  on public.student_reports (lower(student_name));
create index if not exists student_reports_updated_at_idx
  on public.student_reports (updated_at desc);

-- Daftar akun yang diizinkan masuk ke panel guru.
create table if not exists public.teacher_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.student_reports enable row level security;
alter table public.teacher_profiles enable row level security;

-- Orang tua tidak mendapat akses langsung ke tabel.
revoke all on table public.student_reports from anon, authenticated;
grant select (id, student_name, student_class, tasks, records, updated_at) on table public.student_reports to authenticated;
-- Guru hanya dapat membaca profilnya sendiri untuk pemeriksaan hak akses.
grant select on table public.teacher_profiles to authenticated;
revoke insert, update, delete on table public.teacher_profiles from anon, authenticated;

drop policy if exists teacher_can_read_own_profile on public.teacher_profiles;
create policy teacher_can_read_own_profile
  on public.teacher_profiles
  for select
  to authenticated
  using (auth.uid() = user_id);

-- Fungsi pemeriksa peran guru, dipakai oleh kebijakan RLS.
create or replace function public.is_teacher()
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select exists (
    select 1
    from public.teacher_profiles
    where user_id = auth.uid()
  );
$$;

revoke all on function public.is_teacher() from public, anon;
grant execute on function public.is_teacher() to authenticated;

-- Guru yang terdaftar dapat membaca laporan siswa.
drop policy if exists teachers_can_read_student_reports on public.student_reports;
create policy teachers_can_read_student_reports
  on public.student_reports
  for select
  to authenticated
  using (public.is_teacher());

-- RPC ini menjadi satu-satunya jalur penyimpanan orang tua.
-- Saat pertama kali menyimpan, aplikasi membuat UUID + kunci acak.
-- Penyimpanan berikutnya hanya berhasil jika kuncinya cocok dengan hash pada database.
create or replace function public.save_parent_report(
  p_report_id uuid,
  p_access_key text,
  p_student_name text,
  p_student_class text,
  p_tasks jsonb,
  p_records jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, extensions
as $$
declare
  existing_hash text;
  key_hash text;
  saved_at timestamptz;
begin
  if p_report_id is null then
    raise exception 'ID laporan tidak valid';
  end if;
  if p_access_key is null or length(p_access_key) < 32 then
    raise exception 'Kunci akses tidak valid';
  end if;
  if nullif(trim(p_student_name), '') is null or nullif(trim(p_student_class), '') is null then
    raise exception 'Nama siswa dan kelas wajib diisi';
  end if;
  if jsonb_typeof(p_tasks) <> 'array' or jsonb_typeof(p_records) <> 'object' then
    raise exception 'Format data laporan tidak valid';
  end if;

  key_hash := encode(digest(convert_to(p_access_key, 'UTF8'), 'sha256'), 'hex');
  select access_key_hash into existing_hash
  from public.student_reports
  where id = p_report_id
  for update;

  if not found then
    insert into public.student_reports (
      id, student_name, student_class, tasks, records, access_key_hash, created_at, updated_at
    ) values (
      p_report_id, trim(p_student_name), trim(p_student_class), p_tasks, p_records, key_hash, now(), now()
    ) returning updated_at into saved_at;
  else
    if existing_hash is distinct from key_hash then
      raise exception 'Kunci akses laporan tidak cocok';
    end if;
    update public.student_reports
      set student_name = trim(p_student_name),
          student_class = trim(p_student_class),
          tasks = p_tasks,
          records = p_records,
          updated_at = now()
      where id = p_report_id
      returning updated_at into saved_at;
  end if;

  return jsonb_build_object('id', p_report_id, 'updated_at', saved_at);
end;
$$;

-- RPC untuk mengambil kembali laporan pada perangkat orang tua yang sama.
create or replace function public.get_parent_report(
  p_report_id uuid,
  p_access_key text
)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, extensions
as $$
declare
  result jsonb;
  stored_hash text;
  key_hash text;
begin
  if p_report_id is null or p_access_key is null or length(p_access_key) < 32 then
    raise exception 'Kredensial laporan tidak valid';
  end if;
  key_hash := encode(digest(convert_to(p_access_key, 'UTF8'), 'sha256'), 'hex');

  select access_key_hash into stored_hash
  from public.student_reports
  where id = p_report_id;

  if stored_hash is null or stored_hash is distinct from key_hash then
    raise exception 'Laporan tidak ditemukan atau kunci akses tidak cocok';
  end if;

  select jsonb_build_object(
    'id', id,
    'student_name', student_name,
    'student_class', student_class,
    'tasks', tasks,
    'records', records,
    'updated_at', updated_at
  ) into result
  from public.student_reports
  where id = p_report_id;

  return result;
end;
$$;

revoke all on function public.save_parent_report(uuid, text, text, text, jsonb, jsonb) from public;
revoke all on function public.get_parent_report(uuid, text) from public;
grant execute on function public.save_parent_report(uuid, text, text, text, jsonb, jsonb) to anon, authenticated;
grant execute on function public.get_parent_report(uuid, text) to anon, authenticated;

-- PENTING: setelah membuat akun guru di Authentication > Users,
-- tambahkan user_id akun tersebut ke teacher_profiles.
-- Contoh (ganti UUID dengan ID pengguna guru yang sebenarnya):
-- insert into public.teacher_profiles (user_id)
-- values ('00000000-0000-0000-0000-000000000000');
