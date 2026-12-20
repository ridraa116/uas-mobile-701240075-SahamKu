# SahamKu

Aplikasi mobile **simulasi jual beli saham** berbasis Flutter. Pengguna mendapat saldo virtual
Rp100.000.000 untuk berlatih membeli dan menjual saham, sedangkan admin (sekuritas) mengatur
daftar saham dan harganya. Semua data tersimpan di SQLite, jadi aplikasi berjalan tanpa server
dan tanpa internet.

> Aplikasi ini hanya simulasi. Tidak ada uang asli, tidak terhubung ke bursa, dan harga
> sahamnya fiktif.

## Masalah yang Diselesaikan

Banyak pemula ingin belajar membeli dan menjual saham, tetapi takut rugi bila langsung memakai
uang asli. Istilah seperti lot, harga rata-rata, serta untung rugi juga sering membingungkan.
SahamKu menyediakan tempat berlatih tanpa risiko.

## Identitas

| |                                   |
|---|-----------------------------------|
| Nama | Ridra Pratama Kurniawan           |
| NIM | 701240075                         |
| Kelas | Sistem Informasi 5C               |
| Mata kuliah | Pemrograman Mobile (SIF65005)     |
| Dosen pengampu | Ahmad Nasukha, S.Hum., M.S.I      |
| Kampus | UIN Sulthan Thaha Saifuddin Jambi |

## Daftar Fitur

**Pengguna (user)**
- Registrasi, login, dan logout (sesi tersimpan, tidak perlu login ulang)
- Portofolio: saldo tunai, nilai saham, untung/rugi, dan grafik porsi tiap saham
- Daftar saham dengan pencarian berdasarkan kode atau nama
- Detail saham beserta perubahan harga dalam persen
- Beli dan jual saham dengan validasi saldo dan jumlah lot
- Riwayat transaksi

**Admin (sekuritas)**
- Login saja, tidak ada registrasi admin
- CRUD saham: tambah, lihat, ubah, dan hapus (dengan dialog konfirmasi)
- Form dengan validasi: kode 4 huruf dan unik, nama minimal 3 karakter, harga 50 sampai 10.000.000

**Umum**
- Penanganan keadaan memuat (loading), data kosong (empty), dan galat (error)
- Password disimpan sebagai hash (SHA-256 dengan salt), bukan teks asli
- Satu transaksi mengubah saldo, portofolio, dan riwayat sekaligus (database transaction)
- Data tersimpan permanen dan tetap ada saat aplikasi dibuka ulang

## Akun Uji

| Peran | Email | Password |
|---|---|---|
| Admin | `admin@sahamku.com` | `admin123` |
| User | Daftar sendiri lewat tombol **Daftar** di halaman login | - |

<!--
## Screenshot
Tambahkan minimal 5 layar di folder screenshots/ lalu tampilkan di sini, contoh:

| Login | Portofolio | Pasar |
|---|---|---|
| ![](screenshots/1_login.png) | ![](screenshots/2_portofolio.png) | ![](screenshots/3_pasar.png) |

| Transaksi | Riwayat | Admin |
|---|---|---|
| ![](screenshots/4_transaksi.png) | ![](screenshots/5_riwayat.png) | ![](screenshots/6_admin.png) |
-->

## Screenshot

| Daftar | Portofolio | Pasar Saham |
|:---:|:---:|:---:|
| <img src="screenshots/daftar.jpeg" width="200"> | <img src="screenshots/portfolio.jpeg" width="200"> | <img src="screenshots/pasarsaham.jpeg" width="200"> |

| Detail Saham | Riwayat | Halaman Admin |
|:---:|:---:|:---:|
| <img src="screenshots/detailsaham.jpeg" width="200"> | <img src="screenshots/riwayat.jpeg" width="200"> | <img src="screenshots/halamanadmin.jpeg" width="200"> |

| Tambah Saham |
|:---:|
| <img src="screenshots/tambahsaham.jpeg" width="200"> |

## Teknologi dan Paket

- **Framework:** Flutter 3.47.4, Dart 3.x, Material 3
- **Penyimpanan data:** SQLite (tanpa backend atau server)
- **State management:** Provider

| Paket (pub.dev) | Fungsi |
|---|---|
| [provider](https://pub.dev/packages/provider) | State management |
| [sqflite](https://pub.dev/packages/sqflite) | Database SQLite |
| [path](https://pub.dev/packages/path) | Menyusun lokasi file database |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | Menyimpan sesi login |
| [crypto](https://pub.dev/packages/crypto) | Hash password |
| [flutter_lints](https://pub.dev/packages/flutter_lints) | Aturan analisis kode |
| [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) | Membuat ikon aplikasi |



## Struktur Folder

```
lib/
├── main.dart          Titik awal aplikasi dan pemilihan halaman
├── models/            Class data (Stock, Holding, Trade, User)
├── services/          Akses SQLite dan sesi login
├── providers/         State yang dipakai banyak halaman
├── screens/           Halaman aplikasi
├── widgets/           Komponen yang dipakai ulang
├── theme/             Warna dan tema biru
└── utils/             Format, validasi, hash, dan aturan transaksi
test/                  Unit test dan widget test
```

## Cara Menjalankan

Prasyarat: Flutter 3.47.4, Android Studio atau VS Code, dan HP atau emulator Android.

```bash
git clone https://github.com/ridraa116/uas-mobile-701240075-SahamKu.git
cd sahamku
flutter pub get
dart run flutter_launcher_icons
flutter run
```

Tidak perlu konfigurasi tambahan karena tidak memakai Firebase, REST API, maupun file rahasia.
Aplikasi ini tidak bisa dijalankan di Chrome karena memakai SQLite, gunakan perangkat Android.

Pemeriksaan kode:

<img src="screenshots/flutter analyze dan flutter test.png" width="200"> 

Membuat APK release:

```bash
flutter build apk --release
```

## Tautan

| | |
|---|---|
|  **APK Release** | [**Unduh SahamKu v1.0.0**](https://github.com/ridraa116/uas-mobile-701240075-SahamKu/releases/tag/v1.0.0) |
|  **Video Penjelasan** | [**Tonton di YouTube**](https://youtu.be/yM_Ta--yRMY?si=dr7FduX8zpkFjKL6) |
## Catatan Pemakaian AI

Alat bantu AI yang dipakai: Claude (Anthropic). Bagian yang dibantu AI: kerangka kode aplikasi
(model, service SQLite, provider, halaman)

## Lisensi dan Penggunaan

Proyek ini dibuat sebagai tugas Ujian Akhir Semester dan tidak untuk transaksi saham sungguhan.
