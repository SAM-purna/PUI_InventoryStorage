-- ============================================================
-- SCHEMA UPDATE v2 — Sistem Inventory Stock UMKM
-- Jalankan file ini setelah schema.sql awal sudah ada
-- ============================================================

USE minimarket_inventory;

-- ============================================================
-- 1. UPDATE TABEL items
-- ============================================================

-- Tambah harga beli dari supplier
ALTER TABLE items 
  ADD COLUMN IF NOT EXISTS purchase_price DECIMAL(10,2) DEFAULT 0 
  AFTER price;

-- Rename price menjadi selling_price (harga jual)
ALTER TABLE items 
  RENAME COLUMN price TO selling_price;

-- Tambah tanggal masuk produk ke gudang
ALTER TABLE items 
  ADD COLUMN IF NOT EXISTS date_in DATE DEFAULT (CURRENT_DATE) 
  AFTER expiry_date;

-- ============================================================
-- 2. UPDATE TABEL transactions — ubah jadi output only
-- ============================================================

-- Ubah tipe transaksi menjadi output saja
ALTER TABLE transactions 
  MODIFY COLUMN type ENUM(
    'out_to_store',  -- Keluar ke toko / display
    'out_damage',    -- Keluar karena rusak
    'out_lost',      -- Keluar karena hilang
    'out_expired'    -- Keluar karena kadaluarsa
  ) NOT NULL;

-- Tambah kolom alasan keluar
ALTER TABLE transactions 
  ADD COLUMN IF NOT EXISTS reason TEXT 
  AFTER note;

-- Tambah kolom tanggal keluar
ALTER TABLE transactions 
  ADD COLUMN IF NOT EXISTS date_out DATE DEFAULT (CURRENT_DATE) 
  AFTER reason;

-- ============================================================
-- 3. TABEL BARU: pending_items
-- Produk hasil scan struk yang belum diapprove admin
-- ============================================================

CREATE TABLE IF NOT EXISTS pending_items (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  name           VARCHAR(150) NOT NULL,
  sku            VARCHAR(100),
  barcode        VARCHAR(100),
  quantity       INT DEFAULT 0,
  purchase_price DECIMAL(10,2) DEFAULT 0,
  selling_price  DECIMAL(10,2) DEFAULT 0,
  expiry_date    DATE,
  supplier_id    INT,
  scanned_text   TEXT,
  status         ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
  notes          TEXT,
  created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL
);

-- ============================================================
-- 4. TABEL BARU: item_stock_logs
-- Log setiap pergerakan stok masuk (input)
-- ============================================================

CREATE TABLE IF NOT EXISTS item_stock_logs (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  item_id        INT NOT NULL,
  type           ENUM('manual', 'barcode_scan', 'receipt_scan') NOT NULL,
  quantity_in    INT NOT NULL,
  purchase_price DECIMAL(10,2),
  supplier_id    INT,
  date_in        DATE DEFAULT (CURRENT_DATE),
  notes          TEXT,
  created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (item_id)    REFERENCES items(id)     ON DELETE CASCADE,
  FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL
);

-- ============================================================
-- 5. VERIFIKASI STRUKTUR
-- ============================================================

-- Cek struktur tabel items
DESCRIBE items;

-- Cek struktur tabel transactions
DESCRIBE transactions;

-- Cek tabel baru
SHOW TABLES;