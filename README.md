# Buku Monitoring Liburan Siswa — Kelas VIII B

## Isi paket
- `index.html`: aplikasi orang tua dan panel guru.
- `supabase_setup.sql`: skrip database Supabase yang sudah disiapkan sebelumnya.

## Perubahan daftar siswa
- Form orang tua menggunakan pilihan nama (dropdown), bukan kolom ketik bebas.
- Dropdown berisi 26 nama siswa yang diberikan untuk kelas VIII B.
- Kelas otomatis terisi `VIII B` dan tidak dapat diubah orang tua.
- Nomor identitas siswa tidak ditampilkan pada halaman publik karena tidak diperlukan untuk memilih nama.
- Penyimpanan draft dan kunci sesi orang tua dipisahkan per siswa pada browser/perangkat yang digunakan.
- Panel guru hanya mengambil laporan dengan kelas `VIII B`.

## Fitur laporan Excel
- Sheet `Monitoring Kegiatan`: baris berisi daftar kegiatan siswa, kolom berisi tanggal.
- Tanda `✓` ditampilkan pada tanggal saat kegiatan dilakukan.
- Kolom tanggal dibuat berurutan dari tanggal laporan pertama sampai satu hari setelah tanggal terakhir.
- Sheet `Catatan Harian`: rincian kegiatan selesai dan catatan orang tua.
- Sheet `Ringkasan`: ringkasan siswa.

## Menjalankan aplikasi
1. Pastikan skrip `supabase_setup.sql` sudah pernah dijalankan di Supabase SQL Editor.
2. `index.html` sudah menggunakan Project URL dan Publishable Key dari project yang Anda tunjukkan. Jangan memasukkan Secret Key atau `service_role` ke file HTML.
3. Ganti file `index.html` pada proyek Vercel dengan file di paket ini, lalu deploy ulang.
4. Buka aplikasi dan coba pilih salah satu nama siswa, isi satu kegiatan, lalu tekan `Simpan Laporan`.
5. Login sebagai guru untuk memeriksa apakah nama siswa muncul pada panel laporan.

Catatan: kunci akses laporan orang tua disimpan pada browser/perangkat yang digunakan. Orang tua sebaiknya memakai perangkat dan browser yang sama saat melanjutkan laporan anak yang sama. Pemilihan nama belum menjadi verifikasi identitas orang tua; siapa pun yang memiliki tautan dapat memilih nama dari daftar. Untuk penggunaan dengan data siswa sungguhan, pertimbangkan menambahkan kode akses individual yang dibagikan secara privat kepada masing-masing orang tua.
