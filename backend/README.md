# Praktikum 12A: PHP Native + MySQL REST API

1. Siapkan PHP 8.1+ dengan `pdo_mysql`, MySQL/MariaDB, VS Code.
2. Jalankan isi `database.sql` pada MySQL/phpMyAdmin.
3. Pastikan kredensial pada `config.php` sesuai environment lokal (`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASS`).
4. Jalankan `php -S 127.0.0.1:8000` dari folder `backend/`.
5. Buka `http://127.0.0.1:8000/barang.php` dan uji metode HTTP.
6. Untuk pembelajaran bertahap, **salin isi** `tahap/Tahap_N_barang.php` ke `backend/barang.php` (jangan ubah `config.php`).
7. Hanya gunakan server lokal untuk pengembangan. Jangan mengekspos kredensial database atau server PHP development ke internet.

## Praktikum 12 – Integrasi Flutter, PHP dan MySQL

Aplikasi ini menggunakan Flutter sebagai frontend, PHP sebagai REST API, dan MySQL sebagai database.

### Fitur Aplikasi

**Menu Inventaris**
- Menampilkan data barang.
- Menambahkan data barang.
- Mengedit data barang.
- Menghapus data barang.

**Menu Data Mahasiswa**
- Menampilkan tabel data mahasiswa.
- Menampilkan NIM, nama, program studi, fakultas, angkatan, dan semester.
- Menampilkan foto mahasiswa melalui URL.
- Menambahkan, mengedit, dan menghapus data mahasiswa.

### Teknologi yang Digunakan

- Flutter dan Dart
- PHP REST API
- MySQL
- Laragon
- Visual Studio Code
- Git dan GitHub

### Cara Menjalankan Aplikasi

1. Jalankan Apache dan MySQL melalui Laragon.
2. Buka project Praktikum12 menggunakan Visual Studio Code.
3. Masuk ke folder inventaris_flutter.
4. Jalankan flutter pub get.
5. Jalankan flutter run -d chrome --web-port=3000.