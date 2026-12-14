-- PERHATIAN: database lama dihapus lalu dibuat ulang (akun lama ikut hilang).
DROP DATABASE IF EXISTS sahamku;
CREATE DATABASE sahamku CHARACTER SET utf8mb4;
USE sahamku;

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('user','admin') NOT NULL DEFAULT 'user',
  token_hash CHAR(64) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stocks (
  id INT AUTO_INCREMENT PRIMARY KEY,
  code CHAR(4) NOT NULL UNIQUE,
  name VARCHAR(100) NOT NULL,
  price INT NOT NULL,
  previous_price INT NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1
);

-- Akun admin: admin@sahamku.com / admin123
INSERT INTO users (name, email, password_hash, role) VALUES
  ('Admin Sekuritas', 'admin@sahamku.com', '$2y$10$05n/JZNtOOHyXW0F4cCQbuH3s01rlw77ZuhqtDImRJ7G1wOmYgukG', 'admin');

-- Harga contoh (fiktif).
INSERT INTO stocks (code, name, price, previous_price) VALUES
  ('BBCA', 'Bank Central Asia', 9000, 8900),
  ('BBRI', 'Bank Rakyat Indonesia', 4200, 4300),
  ('TLKM', 'Telkom Indonesia', 3000, 2950),
  ('ASII', 'Astra International', 5100, 5100);
