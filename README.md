# SahamKu

Aplikasi **simulasi** jual beli saham dengan saldo virtual Rp100.000.000. Harga saham fiktif
dan diatur oleh admin (sekuritas).

**Masalah:** pemula ingin belajar membeli dan menjual saham, tetapi takut rugi dengan uang asli.

**Nama:** [isi] | **NIM:** [isi] | **Kelas:** SI 5

## Fitur
- User: register, login, logout; portofolio; pencarian saham; beli dan jual; riwayat
- Admin: login (tanpa register); tambah, lihat, ubah, hapus saham dengan konfirmasi
- Semua data tersimpan di SQLite, password disimpan sebagai hash

Akun admin contoh: `admin@sahamku.com` / `admin123`

## Screenshot
Simpan file di folder `screenshots/` dengan nama berikut.

| Login | Portofolio | Pasar |
|---|---|---|
| ![](screenshots/1_login.png) | ![](screenshots/2_portofolio.png) | ![](screenshots/3_pasar.png) |

| Transaksi | Riwayat | Admin |
|---|---|---|
| ![](screenshots/4_transaksi.png) | ![](screenshots/5_riwayat.png) | ![](screenshots/6_admin.png) |

## Teknologi
Flutter 3.x (versi: [isi hasil `flutter --version`]), Dart 3.x, Material 3, SQLite.
Paket pub.dev: provider, sqflite, path, shared_preferences, crypto, flutter_lints,
flutter_launcher_icons. Ikon aplikasi dibuat dengan bantuan AI.

## Cara menjalankan
    flutter pub get
    flutter run

## Tautan
- APK: [isi tautan GitHub Releases]
- Video: [isi tautan]

## Catatan pemakaian AI
Kode dan ikon dibantu Claude (Anthropic). [Tulis bagian yang Anda ubah sendiri.]
