# SahamKu

Aplikasi **simulasi** jual beli saham dengan saldo virtual Rp100.000.000, untuk berlatih
bertransaksi tanpa risiko uang asli. Harga saham fiktif dan diatur oleh admin.

**Masalah:** pemula ingin belajar cara beli dan jual saham, tetapi takut rugi dengan uang asli.

**Nama:** [isi] | **NIM:** [isi] | **Kelas:** SI 5

## Fitur
- Portofolio: saldo, nilai saham, untung/rugi, grafik porsi
- Daftar saham dengan pencarian
- Admin (sekuritas): tambah, lihat, ubah, hapus saham (dengan konfirmasi)
- Beli dan jual dengan validasi saldo dan jumlah lot
- Riwayat transaksi
- Register, login, logout (PHP + MySQL di XAMPP), password disimpan sebagai hash
- Data saham di MySQL; saldo, portofolio, dan riwayat tiap user di SQLite
- Akun admin contoh: admin@sahamku.com / admin123 (tidak ada registrasi admin)

## Screenshot
Simpan file di folder `screenshots/` dengan nama berikut.

| Portofolio | Pasar | Detail |
|---|---|---|
| ![](screenshots/1_portofolio.png) | ![](screenshots/2_pasar.png) | ![](screenshots/3_detail.png) |

| Form saham | Transaksi | Riwayat |
|---|---|---|
| ![](screenshots/4_form.png) | ![](screenshots/5_transaksi.png) | ![](screenshots/6_riwayat.png) |

## Teknologi
Flutter 3.x (versi: [isi hasil `flutter --version`]), Dart 3.x, Material 3, SQLite.
Backend: PHP dan MySQL (XAMPP).
Paket pub.dev: provider, sqflite, path, http, shared_preferences, flutter_lints, flutter_launcher_icons.
Ikon aplikasi: dibuat dengan bantuan AI (lihat catatan di bawah).

## Cara menjalankan
Siapkan server login dulu (lihat PANDUAN.md), lalu:

    flutter pub get
    flutter run

## Tautan
- APK: [isi tautan GitHub Releases]
- Video: [isi tautan]

## Catatan pemakaian AI
Kode awal, ikon, dan naskah video dibantu Claude (Anthropic). [Tulis bagian yang Anda ubah sendiri.]
