# Buku Monitoring Liburan Siswa — Kelas VII B + Foto

## Isi paket
- `index.html`: aplikasi orang tua dan panel guru terbaru.
- `supabase_update_vii_b_foto.sql`: migrasi data kelas VIII B ke VII B dan fitur penyimpanan foto privat.

## Perubahan
- Kelas ditetapkan menjadi **VII B**.
- Daftar pilihan orang tua tetap berisi 26 siswa yang sebelumnya diberikan.
- Orang tua dapat mengunggah maksimal 3 foto per tanggal kegiatan.
- Foto otomatis dikompres menjadi JPEG (maksimal sekitar 240 KB per foto) agar ukuran database tetap terkendali.
- Foto disimpan dalam tabel privat `student_report_photos` di Supabase, bukan sebagai tautan publik.
- Orang tua dapat melihat kembali foto dari laporan miliknya melalui kunci akses laporan yang tersimpan pada perangkat.
- Guru hanya dapat membaca foto setelah login dan hanya saat memilih siswa; akses foto dibatasi dengan kebijakan RLS.
- Panel guru menampilkan thumbnail foto berdasarkan tanggal.
- Excel menggunakan ExcelJS dan berisi 4 sheet: `Monitoring Kegiatan`, `Catatan Harian`, `Bukti Foto`, dan `Ringkasan`. Foto ditanam langsung pada sheet `Bukti Foto`, bersama tanggal, kegiatan selesai, dan catatan hari yang sama.

## Cara pembaruan Supabase
1. Pastikan skrip dasar `supabase_setup_monitoring_liburan.sql` yang lama sudah pernah dijalankan.
2. Buka Supabase Dashboard → SQL Editor → New Query.
3. Buka `supabase_update_vii_b_foto.sql`, salin seluruh isinya, tempelkan ke SQL Editor, lalu klik Run.
4. Skrip ini membuat tabel privat foto, memperbarui fungsi simpan/muat laporan, dan memindahkan data 26 siswa tersebut dari kelas VIII B ke VII B.
5. Jalankan sekali saja. Jangan hapus tabel `student_reports` atau `teacher_profiles`.

## Cara memperbarui website Vercel
1. Ganti file `index.html` di proyek Vercel dengan file `index.html` dari paket ini.
2. Commit perubahan atau upload file, lalu deploy ulang.
3. Buka website melalui alamat Vercel, pilih salah satu nama siswa, pilih tanggal, centang kegiatan, isi catatan, dan unggah foto.
4. Tekan `Simpan Laporan` atau tunggu proses simpan otomatis setelah foto diproses.
5. Login sebagai guru, pilih nama siswa, tunggu foto termuat, lalu unduh Excel.

## Batas foto
- Maksimal 3 foto per tanggal untuk satu siswa.
- File asli maksimal 12 MB per foto; browser akan mengubahnya menjadi JPEG terkompresi maksimal sekitar 240 KB.
- Foto hanya didukung jika browser bisa membaca format gambar yang dipilih. Bila HEIC/format kamera tertentu tidak terbaca, simpan dahulu sebagai JPG atau PNG.
- Foto tersimpan di database privat. Jangan ubah tabel foto menjadi public dan jangan masukkan Secret Key / service_role ke HTML.

## Catatan migrasi kelas
Laporan untuk 26 nama yang tercantum dalam skrip akan diubah dari `VIII B` menjadi `VII B`. Laporan kelas lain tidak disentuh.
