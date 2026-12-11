CREATE DATABASE IF NOT EXISTS praktikum_mobile;

USE praktikum_mobile;

CREATE TABLE IF NOT EXISTS mahasiswa (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nim VARCHAR(20) NOT NULL UNIQUE,
    nama VARCHAR(100) NOT NULL,
    prodi VARCHAR(100) NOT NULL,
    semester INT NOT NULL,
    foto VARCHAR(255) DEFAULT NULL
);

INSERT INTO mahasiswa (nim, nama, prodi, semester)
VALUES
('240112010', 'Syahrul Setiawan', 'Sistem Informasi', 5);