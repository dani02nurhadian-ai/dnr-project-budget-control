# DNR Project Budget Control

Aplikasi web statis untuk pencatatan cashflow proyek menggunakan Supabase.

## Isi paket
- `index.html`: aplikasi browser, konfigurasi Supabase sudah diisi dengan Project URL dan Publishable Key yang diberikan pemilik proyek.
- `README_SETUP.md`: panduan publikasi.

## Memperbarui situs Netlify yang sudah ada
1. Terapkan migrasi Supabase di bawah sebelum mengunggah aplikasi.
2. Buka dashboard proyek Netlify yang sudah ada.
3. Dari **Project overview**, seret folder proyek ini ke area **Production deploys**. Jangan gunakan halaman pembuatan proyek baru.
4. Tunggu deploy selesai, lalu muat ulang situs.

## Migrasi database Supabase
1. Buat backup database terlebih dahulu.
2. Buka Supabase **SQL Editor**.
3. Buka dan jalankan `supabase/migrations/20261201000000_transaction_photo_shares.sql`.
4. Jalankan juga `supabase/migrations/20261201010000_delete_project.sql` untuk mengaktifkan penghapusan proyek.
5. Jalankan `supabase/migrations/20261202000000_activity_log_asset_category.sql` agar link monitor juga menerima kolom transaksi lengkap.
6. Jalankan `supabase/migrations/20261202010000_allow_tools_consumable_type.sql` agar kategori Tools Consumable diterima tabel transaksi.
7. Pastikan query selesai tanpa error sebelum deploy aplikasi.
8. Jalankan `supabase/migrations/20261212010000_project_photo_keys.sql` agar kunci foto dapat disinkronkan antarperangkat.
9. Deploy Edge Function `get-shared-transaction-photo` dari `supabase/functions/get-shared-transaction-photo/index.ts`. Dengan Supabase CLI, login, jalankan `supabase link --project-ref yzbqonlllebzddowbscq`, lalu `supabase functions deploy get-shared-transaction-photo`; `supabase/config.toml` menonaktifkan verifikasi JWT untuk endpoint link monitor.
10. Pastikan environment function memiliki `SUPABASE_URL` dan `SUPABASE_SERVICE_ROLE_KEY` melalui konfigurasi Supabase. Jangan masukkan key tersebut ke file frontend atau kirimkan melalui chat.
11. Authentication > URL Configuration: set Site URL ke URL Netlify dan tambahkan URL tersebut ke Redirect URLs.
12. Pastikan akun Super User memiliki role `superuser` di `user_profiles` dan pendaftaran publik dinonaktifkan.
13. Setelah migrasi, login sekali dari browser/profil yang masih menyimpan kunci foto lama supaya kunci tersinkron ke Supabase sebelum memakai perangkat lain.

## Keamanan
- File hanya memakai Supabase Publishable Key, bukan `service_role` atau secret key.
- Data proyek dan transaksi dilindungi RLS sesuai schema yang dijalankan.
- Foto dienkripsi di browser memakai AES-GCM sebelum diunggah ke bucket privat; file foto tidak diunggah sebagai gambar polos.
- Kunci AES proyek disimpan di tabel Supabase yang tidak dapat dibaca langsung oleh client; hanya akun superuser yang dapat mengambilnya melalui RPC terotorisasi. Ini memungkinkan admin membuka foto dari browser/perangkat berbeda dengan akun yang sama. Administrator database/Supabase secara teknis tetap dapat mengakses kunci dan foto; sistem ini bukan lagi enkripsi end-to-end terhadap penyedia backend.
- Link laporan biasa hanya menerima status `Foto`/`Kosong` dan tidak menerima path atau kunci dekripsi foto.
- Link foto memakai fragmen URL untuk membawa kunci dekripsi. Fragmen tidak dikirim ke server. Edge Function memeriksa token share, lalu memberi URL sementara 60 detik hanya untuk share yang diizinkan melihat foto.
- Siapa pun yang menerima link foto lengkap dapat melihat foto; bagikan secara terbatas.
- Kunci proyek juga di-cache di localStorage browser admin. Setelah migrasi, browser lama yang masih memiliki kunci akan menyinkronkannya ke Supabase saat login. Jika kunci lama sudah hilang dari semua browser sebelum disinkronkan, foto terenkripsi lama tidak dapat dipulihkan; unggah ulang foto asli/backup pada transaksi terkait. Aplikasi akan meminta konfirmasi sebelum membuat kunci baru, dan setiap foto lama perlu diganti agar dapat dibuka kembali.
- Simpan link foto monitor yang dibuat; link tersebut membawa kunci dekripsi yang diperlukan untuk akses foto.
- Batas unggah foto: 10 MB per transaksi.

## Fitur
- Login Super User
- Multi proyek
- Input uang masuk, biaya jasa, dan pembelian barang
- Edit dan hapus transaksi
- Hapus proyek beserta transaksi dan link monitor terkait
- Foto opsional per transaksi
- Ringkasan cashflow dan saldo
- Ringkasan total biaya Aset (Tools Consumable)
- Rekapitulasi anggaran bulanan gabungan dengan pilihan beberapa proyek
- Navigasi terpisah untuk dashboard, pengelolaan proyek, input, riwayat, rekapitulasi, dan link monitor
- Activity Log dengan qty, satuan, vendor/pihak, referensi, dan catatan
- Filter 7 hari terakhir / bulan berjalan
- Ekspor CSV dan cetak ke PDF melalui browser
- Link laporan hanya-baca dengan/tanpa akses foto

## Catatan
- Belum ada approval workflow, rencana anggaran, atau audit log.
- Tidak ada fitur reset/revoke link monitor dari UI; pengelolaan link dapat dilakukan melalui tabel `project_shares` di Supabase.
- Uji login, edit/hapus, unggah foto, dan kedua jenis link monitor setelah migrasi dan deploy.
