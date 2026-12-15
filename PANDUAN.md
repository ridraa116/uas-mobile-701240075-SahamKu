# Menyiapkan proyek

1. Ekstrak folder `sahamku`, buka terminal di dalamnya.
2. Buat folder Android (file yang sudah ada tidak ditimpa):
   `flutter create --project-name sahamku --org id.ac.uinjambi --platforms android .`
3. Buka `android/app/src/main/AndroidManifest.xml`, ganti
   `android:label="sahamku"` menjadi `android:label="SahamKu"`.
4. `flutter pub get`
5. Pasang ikon: `dart run flutter_launcher_icons`
6. Periksa: `flutter analyze` lalu `flutter test`
7. Jalankan di HP/emulator Android: `flutter run` (tidak bisa di Chrome karena memakai SQLite).
8. Buat APK: `flutter build apk --release`, lalu ganti nama menjadi `SahamKu_<NIM>_v1.0.0.apk`.

## Memasang di HP Infinix
- Lewat kabel: aktifkan Opsi Pengembang (ketuk **Nomor build** 7 kali), nyalakan
  **USB debugging**, sambungkan kabel, lalu `flutter run`.
- Lewat APK: kirim file APK ke HP, buka, izinkan **Instal aplikasi tidak dikenal**.

## Akun untuk dicoba
Admin: admin@sahamku.com / admin123. Buat juga satu akun user untuk dicantumkan di laporan,
dan sebutkan bahwa akun user harus didaftarkan dulu di HP yang dipakai menguji.

## Commit GitHub
Syarat dosen: minimal 10 commit di minimal 4 hari berbeda. Batas kumpul 21 Desember 2026,
jadi mulai sekarang. Masukkan kode bertahap sambil dipelajari, jangan sekaligus. Contoh urutan:

- Hari 1: buat proyek; tambah model data; tambah service SQLite dan tema biru
- Hari 2: tambah provider; tambah halaman pasar; tambah form saham dengan validasi
- Hari 3: tambah detail saham dan hapus; tambah transaksi beli jual; tambah riwayat
- Hari 4: tambah portofolio; tambah unit test; ganti nama dan ikon; lengkapi README

Catatan: masukkan `main.dart` setelah file yang dipanggilnya ada.
