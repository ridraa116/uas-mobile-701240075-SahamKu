# A. Server login di XAMPP

1. Jalankan **Apache** dan **MySQL** di XAMPP Control Panel.
2. Buka `http://localhost/phpmyadmin`, menu **Import**, pilih `backend/sahamku.sql`.
   (File ini menghapus database `sahamku` lama.) Akun admin: admin@sahamku.com / admin123.
3. Salin isi folder `backend` ke `C:\xampp\htdocs\sahamku_api\`.
4. Di laptop jalankan `ipconfig`, catat **IPv4 Address** pada adaptor Wi-Fi.
5. Sambungkan HP ke Wi-Fi yang sama, buka `http://IP-LAPTOP/sahamku_api/ping.php`
   di browser HP. Harus muncul "Server SahamKu aktif".
   Bila tidak terbuka, izinkan Apache di Windows Firewall (jaringan Private).
6. Tulis IP tersebut di `lib/config/api_config.dart`. Bila IP berubah, ubah lagi dan build ulang.

# B. Menyiapkan proyek Flutter

1. Ekstrak folder `sahamku`, buka terminal di dalamnya.
2. Buat folder Android (file yang sudah ada tidak ditimpa):
   `flutter create --project-name sahamku --org id.ac.uinjambi --platforms android .`
3. Buka `android/app/src/main/AndroidManifest.xml`, ganti
   `android:label="sahamku"` menjadi `android:label="SahamKu"`.
   Di file yang sama, tambahkan izin internet di atas `<application`:
   `<uses-permission android:name="android.permission.INTERNET"/>`
   dan tambahkan atribut ini di dalam tag `<application`:
   `android:usesCleartextTraffic="true"` (karena XAMPP memakai http).
4. `flutter pub get`
5. Pasang ikon: `dart run flutter_launcher_icons`
6. Periksa: `flutter analyze` lalu `flutter test`
7. Jalankan di HP/emulator Android: `flutter run` (tidak bisa di Chrome karena memakai SQLite).
8. Buat APK: `flutter build apk --release`, lalu ganti nama menjadi `SahamKu_<NIM>_v1.0.0.apk`.

## Memasang di HP Infinix
- Lewat kabel: aktifkan Opsi Pengembang (ketuk **Nomor build** 7 kali), nyalakan
  **USB debugging**, sambungkan kabel, lalu `flutter run`.
- Lewat APK: kirim file APK ke HP, buka, izinkan **Instal aplikasi tidak dikenal**.

## Agar dosen bisa mencoba
XAMPP di laptop hanya terjangkau dari jaringan Anda. Sebelum mengumpulkan, unggah folder
`backend` ke hosting PHP + MySQL, sesuaikan `config.php` (jangan unggah password hosting
ke GitHub), ganti alamat di `api_config.dart` dengan alamat https hosting, lalu build ulang APK.
Buat satu akun uji dan cantumkan di laporan.

## Commit GitHub
Syarat dosen: minimal 10 commit di minimal 4 hari berbeda. Batas kumpul 21 Desember 2026,
jadi mulai sekarang. Masukkan kode bertahap sambil dipelajari, jangan sekaligus. Contoh urutan:

- Hari 1: buat proyek; tambah model data; tambah service SQLite
- Hari 2: tambah provider; tambah halaman pasar; tambah form saham dengan validasi
- Hari 3: tambah detail saham dan hapus; tambah transaksi beli jual; tambah riwayat
- Hari 4: tambah portofolio; tambah unit test; ganti nama dan ikon; lengkapi README

Catatan: `lib/main.dart` dan `home_shell.dart` memanggil file lain, jadi masukkan setelah
file yang dipanggilnya ada.
