# DNR Project Budget Control

Aplikasi web untuk mencatat cashflow proyek, petty cash, dan biaya. Proyek ini dikembangkan untuk belajar dan digunakan secara nonkomersial.

## Fitur

- Ringkasan cashflow dan saldo per proyek
- Pencatatan uang masuk, biaya jasa, dan pembelian barang
- Riwayat transaksi, kategori biaya, serta rekapitulasi bulanan
- Ekspor CSV dan cetak laporan ke PDF melalui browser
- Foto transaksi opsional dengan penyimpanan terenkripsi di browser sebelum diunggah
- Link laporan hanya-baca dengan pengaturan akses foto

Proyek ini masih dalam pengembangan. Sebelum dipakai, tinjau kode dan kebijakan akses database untuk kebutuhan Anda.

## Menjalankan salinan sendiri

1. Buat proyek Supabase milik Anda sendiri.
2. Di `index.html`, ganti `YOUR_SUPABASE_PROJECT_URL` dan `YOUR_SUPABASE_PUBLISHABLE_KEY` dengan URL proyek dan publishable key dari proyek Supabase Anda.
3. Jalankan berkas SQL di `supabase/migrations/` pada SQL Editor Supabase, berurutan dari nama file paling awal.
4. Deploy Edge Function `get-shared-transaction-photo` dari `supabase/functions/` menggunakan Supabase CLI.
5. Set `SUPABASE_URL` dan `SUPABASE_SERVICE_ROLE_KEY` sebagai rahasia function di Supabase. Jangan masukkan service role key ke `index.html`, GitHub, atau Netlify.
6. Set URL aplikasi Anda di Supabase Authentication > URL Configuration.
7. Sajikan `index.html` melalui hosting statis seperti Netlify.

Gunakan database dan akun Supabase Anda sendiri. Repositori ini tidak menyediakan akses ke database pengembang. Pastikan Row Level Security (RLS), role pengguna, dan aturan bucket privat sudah ditinjau sebelum memasukkan data.

## Keamanan dan privasi

- Jangan commit data transaksi, bukti pembayaran, kredensial, atau kunci rahasia.
- `foto lampiran transaksi/`, `.env` dan `supabase/.temp/` dikecualikan dari repositori.
- Publishable key memang digunakan di browser; keamanan data tetap bergantung pada RLS dan kebijakan database yang benar.
- Foto dienkripsi di browser, tetapi pengelola backend secara teknis dapat mengakses kunci yang tersimpan di backend. Ini bukan enkripsi end-to-end terhadap penyedia backend.
- Siapa pun yang memiliki link foto lengkap dapat melihat foto yang diizinkan oleh link tersebut.

## Berkontribusi

Kontribusi mengikuti [Code of Conduct](CODE_OF_CONDUCT.md). Silakan buat issue untuk melaporkan bug atau mengusulkan perubahan.

## Lisensi

Kode proyek ini tersedia di bawah lisensi MIT. Lihat [LICENSE](LICENSE). MIT mengizinkan orang lain memakai atau mengembangkan kode ini, termasuk untuk tujuan komersial. Syarat nonkomersial Netlify berlaku pada penggunaan paket Netlify untuk proyek ini.

## Hosting

Situs proyek ini dapat di-host di [Netlify](https://www.netlify.com/).
“This site is powered by Netlify”
