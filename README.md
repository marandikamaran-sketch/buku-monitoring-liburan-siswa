# Buku Monitoring Liburan Siswa — Kelas VII B + Foto (Perbaikan)

## Perbaikan pada versi ini
- Memperbaiki kesalahan rekursi pada fungsi `ensureRecord()` yang menghentikan JavaScript saat halaman dibuka. Kesalahan ini menyebabkan daftar kegiatan tidak tampil dan kontrol upload tetap nonaktif.
- Memulihkan 10 kegiatan bawaan apabila data lokal/database sebelumnya tersimpan dengan daftar kegiatan kosong.
- Daftar kegiatan tetap dirender; ceklis baru aktif setelah orang tua memilih nama siswa.
- Input foto aktif setelah nama siswa dipilih dan koneksi Supabase tersedia.
- Pesan di area foto menjelaskan bahwa nama siswa harus dipilih terlebih dahulu.
- Mempertahankan daftar 26 siswa kelas VII B, penyimpanan foto privat, dan ekspor Excel dengan sheet Bukti Foto.

## Cara memperbarui website Vercel
1. Ganti file `index.html` pada proyek Vercel dengan file `index-monitoring-liburan-vii-b-foto-perbaikan.html` yang disediakan (ubah nama file tersebut menjadi `index.html`).
2. Commit perubahan atau upload file ke proyek GitHub yang terhubung dengan Vercel.
3. Tunggu deployment selesai, lalu buka website dan lakukan hard refresh (Ctrl + F5).
4. Pilih nama siswa pada bagian Identitas Siswa. Daftar 10 kegiatan akan terlihat.
5. Setelah nama dipilih dan koneksi Supabase aktif, input foto dapat digunakan.
6. Pilih foto JPG, PNG, atau WEBP (maksimal 3 foto per tanggal), kemudian tunggu status penyimpanan berhasil.

## Penting
- Tidak perlu menjalankan SQL ulang hanya untuk perbaikan JavaScript ini; struktur database foto tetap sama.
- Jika input foto tetap nonaktif setelah nama siswa dipilih, periksa pesan koneksi Supabase pada bagian atas halaman dan konfigurasi Project URL/Publishable Key.
- Jangan pernah memasukkan Secret Key atau service_role key ke file HTML.
