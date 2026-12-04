-- =========================================================
-- DATABASE: SISTEM MANAJEMEN APOTEK DAN FARMASI
-- Versi revisi: 10 tabel sesuai ERD Crow's Foot
-- Dibuat sebagai database baru agar database lama tidak terhapus.
-- =========================================================

CREATE DATABASE IF NOT EXISTS db_apotek_final
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE db_apotek_final;

-- 1. KATEGORI OBAT
CREATE TABLE kategori_obat (
    id_kategori INT AUTO_INCREMENT PRIMARY KEY,
    nama_kategori VARCHAR(100) NOT NULL,
    keterangan TEXT
) ENGINE=InnoDB;

-- 2. PELANGGAN
CREATE TABLE pelanggan (
    id_pelanggan INT AUTO_INCREMENT PRIMARY KEY,
    nama_pelanggan VARCHAR(100) NOT NULL,
    alamat TEXT,
    no_hp VARCHAR(20)
) ENGINE=InnoDB;

-- 3. APOTEKER
CREATE TABLE apoteker (
    id_apoteker INT AUTO_INCREMENT PRIMARY KEY,
    nama_apoteker VARCHAR(100) NOT NULL,
    no_hp VARCHAR(20),
    email VARCHAR(100),
    no_sipa VARCHAR(50)
) ENGINE=InnoDB;

-- 4. SUPPLIER
CREATE TABLE supplier (
    id_supplier INT AUTO_INCREMENT PRIMARY KEY,
    nama_supplier VARCHAR(100) NOT NULL,
    alamat TEXT,
    no_hp VARCHAR(20),
    email VARCHAR(100)
) ENGINE=InnoDB;

-- 5. OBAT
CREATE TABLE obat (
    id_obat INT AUTO_INCREMENT PRIMARY KEY,
    id_kategori INT NOT NULL,
    nama_obat VARCHAR(100) NOT NULL,
    jenis_obat VARCHAR(50),
    satuan VARCHAR(30),
    harga_jual DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_obat_kategori
        FOREIGN KEY (id_kategori)
        REFERENCES kategori_obat(id_kategori)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 6. PEMBELIAN STOK
-- Satu baris mencatat satu transaksi pembelian dari supplier.
CREATE TABLE pembelian_stok (
    id_pembelian INT AUTO_INCREMENT PRIMARY KEY,
    id_supplier INT NOT NULL,
    tanggal_pembelian DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_pembelian DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    status_pembelian VARCHAR(30) NOT NULL DEFAULT 'Selesai',
    CONSTRAINT fk_pembelian_supplier
        FOREIGN KEY (id_supplier)
        REFERENCES supplier(id_supplier)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 7. PENJUALAN
-- id_pelanggan boleh NULL untuk transaksi pelanggan umum.
CREATE TABLE penjualan (
    id_penjualan INT AUTO_INCREMENT PRIMARY KEY,
    id_pelanggan INT NULL,
    id_apoteker INT NOT NULL,
    tanggal_penjualan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_penjualan DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    metode_pembayaran VARCHAR(30),
    CONSTRAINT fk_penjualan_pelanggan
        FOREIGN KEY (id_pelanggan)
        REFERENCES pelanggan(id_pelanggan)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    CONSTRAINT fk_penjualan_apoteker
        FOREIGN KEY (id_apoteker)
        REFERENCES apoteker(id_apoteker)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 8. BATCH STOK
-- Rincian obat yang diterima pada suatu transaksi pembelian.
-- Tabel ini menggantikan fungsi detail_pembelian_stok.
CREATE TABLE batch_stok (
    id_batch INT AUTO_INCREMENT PRIMARY KEY,
    id_pembelian INT NOT NULL,
    id_obat INT NOT NULL,
    nomor_batch VARCHAR(50) NOT NULL,
    tanggal_masuk DATE NOT NULL,
    tanggal_kedaluwarsa DATE NOT NULL,
    jumlah_masuk INT NOT NULL,
    harga_beli DECIMAL(12,2) NOT NULL,
    stok INT NOT NULL DEFAULT 0,
    CONSTRAINT uq_batch_obat_nomor
        UNIQUE (id_obat, nomor_batch),
    CONSTRAINT fk_batch_pembelian
        FOREIGN KEY (id_pembelian)
        REFERENCES pembelian_stok(id_pembelian)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_batch_obat
        FOREIGN KEY (id_obat)
        REFERENCES obat(id_obat)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_batch_jumlah_masuk
        CHECK (jumlah_masuk >= 0),
    CONSTRAINT chk_batch_stok
        CHECK (stok >= 0 AND stok <= jumlah_masuk),
    CONSTRAINT chk_batch_harga_beli
        CHECK (harga_beli >= 0),
    CONSTRAINT chk_batch_tanggal
        CHECK (tanggal_kedaluwarsa >= tanggal_masuk)
) ENGINE=InnoDB;

-- 9. DETAIL PENJUALAN
-- Menghubungkan transaksi penjualan dengan batch obat yang dijual.
CREATE TABLE detail_penjualan (
    id_detail_penjualan INT AUTO_INCREMENT PRIMARY KEY,
    id_penjualan INT NOT NULL,
    id_batch INT NOT NULL,
    jumlah INT NOT NULL,
    harga_jual DECIMAL(12,2) NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_detail_penjualan
        FOREIGN KEY (id_penjualan)
        REFERENCES penjualan(id_penjualan)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_detail_batch
        FOREIGN KEY (id_batch)
        REFERENCES batch_stok(id_batch)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_detail_jumlah
        CHECK (jumlah > 0),
    CONSTRAINT chk_detail_harga
        CHECK (harga_jual >= 0),
    CONSTRAINT chk_detail_subtotal
        CHECK (subtotal >= 0)
) ENGINE=InnoDB;

-- 10. RESEP DOKTER
-- UNIQUE pada id_penjualan berarti satu penjualan maksimal
-- memiliki satu resep dokter.
CREATE TABLE resep_dokter (
    id_resep INT AUTO_INCREMENT PRIMARY KEY,
    id_penjualan INT NOT NULL UNIQUE,
    nomor_resep VARCHAR(50) NOT NULL,
    nama_dokter VARCHAR(100) NOT NULL,
    tanggal_resep DATE NOT NULL,
    keterangan TEXT,
    CONSTRAINT fk_resep_penjualan
        FOREIGN KEY (id_penjualan)
        REFERENCES penjualan(id_penjualan)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- =========================================================
-- PEMERIKSAAN: menampilkan seluruh tabel yang telah dibuat.
-- =========================================================
SHOW TABLES;
