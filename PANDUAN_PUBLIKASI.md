# Panduan publikasi DNR Control

Panduan ini untuk salinan aman di folder `DNR_Project_Budget_Control_public`. Folder proyek asli tidak diubah.

## Sebelum diunggah

1. Tambahkan metode kontak privat di profil GitHub pemilik proyek. Code of Conduct meminta laporan disampaikan secara privat.
2. Baca kembali [LICENSE](LICENSE). Lisensi MIT mengizinkan penggunaan ulang oleh orang lain, termasuk penggunaan komersial.
3. Pastikan proyek ini tetap untuk belajar/komunitas nonkomersial jika mengajukan Netlify Open Source. Netlify meninjau dan memutuskan kelayakan.

## Buat repositori GitHub publik

1. Masuk atau buat akun GitHub. Anda boleh memakai alamat email yang sama dengan akun Google, tetapi GitHub tetap akun terpisah.
2. Pilih **New repository**, beri nama `dnr-project-budget-control`, lalu pilih **Public**.
3. Jangan centang pilihan untuk membuat README, license, atau `.gitignore`; berkas tersebut sudah ada di folder ini.
4. Unggah isi folder `DNR_Project_Budget_Control_public` ke repositori. Pastikan `.gitignore`, `LICENSE`, `CODE_OF_CONDUCT.md`, `README.md`, `index.html`, dan folder `supabase` ikut terunggah.
5. Periksa halaman repositori di browser. Jangan unggah folder proyek asli atau folder `foto lampiran transaksi`.

## Deploy salinan publik ke Netlify

1. Masuk ke Netlify menggunakan **akun Google yang sama** dengan akun Netlify Anda.
2. Pilih **Add new project** lalu impor repositori GitHub publik yang baru dibuat.
3. Untuk situs template, direktori publikasi adalah folder utama repositori. Situs akan menampilkan instruksi setup sampai konfigurasi Supabase milik Anda dimasukkan.
4. Jangan menimpa situs Netlify yang sedang dipakai untuk data nyata. Buat situs terpisah untuk proyek open source.
5. Buka situs hasil deploy dan pastikan halaman dapat dibuka. Tautan Netlify sudah tampil pada halaman login.

## Ajukan program Open Source

1. Buka halaman [Netlify Open Source](https://www.netlify.com/open-source/) dan pilih **Apply for the Open Source plan**.
2. Isi formulir dengan URL repositori publik dan URL situs Netlify yang baru dibuat.
3. Jelaskan secara jujur bahwa DNR Control adalah proyek belajar/komunitas nonkomersial. Jangan menyebut data perusahaan atau transaksi pribadi sebagai demo publik.
4. Tunggu peninjauan Netlify. Halaman program saat ini mencantumkan 10.000 credit per bulan untuk proyek yang disetujui; pengajuan tidak menjamin persetujuan.

## Konfigurasi Supabase

Sebelum memakai fitur login/transaksi, siapkan proyek Supabase Anda sendiri sesuai [README](README.md). Jangan menghubungkan repositori publik ke database yang berisi data nyata.
