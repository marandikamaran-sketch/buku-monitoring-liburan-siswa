# Buku Monitoring Liburan Siswa

Aplikasi HTML sederhana untuk orang tua mengisi monitoring liburan dan guru mengunduh laporan per siswa dalam format Excel.

## Perubahan fitur

- Orang tua dapat mengisi identitas, checklist kegiatan, dan catatan/refleksi.
- Perubahan disimpan otomatis sebagai draft di perangkat dan dikirim ke Supabase setelah nama serta kelas diisi.
- Tombol **Simpan Laporan** dapat digunakan untuk menyimpan secara langsung.
- Tidak ada fitur cetak atau ekspor PDF.
- Guru login menggunakan akun Supabase Auth yang telah diberi izin.
- Guru dapat memilih nama siswa yang sudah mengirim laporan.
- Guru dapat mengunduh file `.xlsx` yang berisi sheet **Ringkasan** dan **Detail Harian**.

## 1. Siapkan Supabase

1. Buat project di https://supabase.com.
2. Buka **SQL Editor** pada dashboard Supabase.
3. Salin seluruh isi file `supabase_setup.sql`, lalu jalankan.
4. Buka **Project Settings > API**. Salin **Project URL** dan **anon/public key**.
5. Buka `index.html`, lalu isi bagian konfigurasi berikut dengan milik project Anda:

   ```js
   const SUPABASE_URL = "https://PROJECT-ANDA.supabase.co";
   const SUPABASE_ANON_KEY = "ANON_PUBLIC_KEY_ANDA";
   ```

   Gunakan hanya anon/public key di browser. **Jangan pernah memasukkan `service_role` key** ke `index.html` atau membagikannya kepada pengguna.

## 2. Daftarkan akun guru

1. Di Supabase Dashboard buka **Authentication > Users**.
2. Tambahkan akun guru dengan email dan password.
3. Salin UUID/ID pengguna guru tersebut.
4. Jalankan query berikut di SQL Editor dengan mengganti UUID contoh:

   ```sql
   insert into public.teacher_profiles (user_id)
   values ('UUID-AKUN-GURU');
   ```

5. Ulangi untuk setiap guru yang diizinkan mengakses laporan.

Akun yang tidak tercatat di `teacher_profiles` tidak dapat membuka daftar laporan siswa.

## 3. Jalankan aplikasi

Untuk uji coba, buka `index.html` melalui browser. Aplikasi membutuhkan koneksi internet untuk memuat Supabase JS dan pustaka Excel dari CDN.

Untuk penggunaan sekolah, unggah file `index.html` ke hosting statis HTTPS, misalnya Vercel, Netlify, atau hosting sekolah. Pastikan URL situs yang digunakan sudah sesuai dengan pengaturan Authentication Supabase apabila Anda mengubah pengaturan redirect URL.

## 4. Cara kerja data orang tua

- Saat orang tua pertama kali menyimpan, browser membuat ID laporan dan kunci akses acak.
- ID serta kunci akses disimpan pada localStorage perangkat tersebut. Database hanya menyimpan hash dari kunci akses.
- Orang tua dapat melanjutkan/mengubah laporan dari perangkat dan browser yang sama.
- Bila data browser dihapus atau orang tua berganti perangkat, kunci akses lama tidak otomatis berpindah. Siapkan mekanisme bantuan/admin sekolah apabila orang tua perlu memindahkan akses.

## Catatan keamanan dan operasional

- RLS membatasi pembacaan tabel laporan hanya kepada akun guru yang terdaftar.
- Orang tua menyimpan dan memuat laporan melalui RPC yang memeriksa kunci akses, bukan melalui akses tabel langsung.
- `anon/public key` memang dirancang untuk digunakan di browser; keamanan data bergantung pada RLS dan fungsi RPC di SQL.
- Sebelum dipakai secara luas, uji alur dengan satu akun orang tua dan satu akun guru, lalu verifikasi akun guru yang tidak terdaftar ditolak.
- Backup database Supabase secara berkala sesuai kebijakan sekolah.
