-- ============================================================
-- Warehouse Management System - MySQL Schema
-- Version: 1.0  |  Author: WMS Project
-- Run this script as: mysql -u root -p < schema.sql
-- ============================================================

CREATE DATABASE IF NOT EXISTS warehouse_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE warehouse_db;

-- ============================================================
-- TABLE: categories
-- Stores product categories (3NF: no partial/transitive deps)
-- ============================================================
CREATE TABLE IF NOT EXISTS categories (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(50)  NOT NULL UNIQUE,
    description TEXT,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE: racks
-- Physical warehouse storage locations
-- ============================================================
CREATE TABLE IF NOT EXISTS racks (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    code         VARCHAR(20)  NOT NULL UNIQUE COMMENT 'E.g. A-1-3 (zone-aisle-shelf)',
    zone         VARCHAR(50)  NOT NULL,
    aisle        VARCHAR(10)  NOT NULL,
    shelf        VARCHAR(10)  NOT NULL,
    capacity     INT          NOT NULL CHECK (capacity > 0),
    current_load INT          NOT NULL DEFAULT 0 CHECK (current_load >= 0),
    created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE: suppliers
-- ============================================================
CREATE TABLE IF NOT EXISTS suppliers (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    phone      VARCHAR(20)  NOT NULL,
    email      VARCHAR(100) NOT NULL UNIQUE,
    address    TEXT         NOT NULL,
    created_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE: products
-- INDEX on name for fast text searches
-- ============================================================
CREATE TABLE IF NOT EXISTS products (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(100)   NOT NULL,
    description   TEXT,
    quantity      INT            NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    price         DECIMAL(10,2)  NOT NULL CHECK (price >= 0),
    min_threshold INT            NOT NULL DEFAULT 10 CHECK (min_threshold >= 0),
    category_id   INT,
    rack_id       INT,
    supplier_id   INT,
    created_at    TIMESTAMP      DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_product_category FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
    CONSTRAINT fk_product_rack     FOREIGN KEY (rack_id)     REFERENCES racks(id)      ON DELETE SET NULL,
    CONSTRAINT fk_product_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(id)  ON DELETE SET NULL
);
CREATE INDEX IF NOT EXISTS idx_product_name ON products(name);

-- ============================================================
-- TABLE: users
-- Passwords stored as SHA-256 hash (hex). Never plain-text.
-- ============================================================
CREATE TABLE IF NOT EXISTS users (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    password_hash VARCHAR(256) NOT NULL,
    role          ENUM('ADMIN','USER') NOT NULL DEFAULT 'USER',
    created_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE: stock_transactions
-- Ledger of stock-in / stock-out events
-- ============================================================
CREATE TABLE IF NOT EXISTS stock_transactions (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    product_id  INT          NOT NULL,
    rack_id     INT,
    supplier_id INT,
    type        ENUM('IN','OUT') NOT NULL,
    quantity    INT          NOT NULL CHECK (quantity > 0),
    remarks     TEXT,
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_txn_product  FOREIGN KEY (product_id)  REFERENCES products(id)  ON DELETE CASCADE,
    CONSTRAINT fk_txn_rack     FOREIGN KEY (rack_id)     REFERENCES racks(id)     ON DELETE SET NULL,
    CONSTRAINT fk_txn_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL
);

-- ============================================================
-- TABLE: orders
-- ============================================================
CREATE TABLE IF NOT EXISTS orders (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    product_id  INT          NOT NULL,
    supplier_id INT,
    type        ENUM('INCOMING','OUTGOING') NOT NULL,
    quantity    INT          NOT NULL CHECK (quantity > 0),
    status      ENUM('PENDING','APPROVED','FULFILLED','CANCELLED') NOT NULL DEFAULT 'PENDING',
    created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_order_product  FOREIGN KEY (product_id)  REFERENCES products(id)  ON DELETE CASCADE,
    CONSTRAINT fk_order_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL
);

-- ============================================================
-- TABLE: activity_logs
-- ============================================================
CREATE TABLE IF NOT EXISTS activity_logs (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    activity_type VARCHAR(50)  NOT NULL,
    description   TEXT         NOT NULL,
    created_at    TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- SEED DATA
-- ============================================================

-- Default admin: admin / admin123  (SHA-256 hex of 'admin123salt_wms')
-- Default user:  user  / user123   (SHA-256 hex of 'user123salt_wms')
-- NOTE: PasswordHasher.java generates these same hashes; update if you
--       change the salt constant in PasswordHasher.java
INSERT IGNORE INTO users (username, password_hash, role) VALUES
  ('admin', SHA2(CONCAT('admin123','salt_wms'), 256), 'ADMIN'),
  ('user',  SHA2(CONCAT('user123', 'salt_wms'), 256), 'USER'),
  ('saad',  SHA2(CONCAT('saad', 'salt_wms'), 256), 'ADMIN');

-- Categories
INSERT IGNORE INTO categories (name, description) VALUES
  ('Electronics',   'Electronic devices and components'),
  ('Furniture',     'Office and warehouse furniture'),
  ('Packaging',     'Boxes, tapes, and wrapping materials'),
  ('Safety',        'Safety gear and protective equipment'),
  ('Stationery',    'Office supplies and stationery');

-- Racks
INSERT IGNORE INTO racks (code, zone, aisle, shelf, capacity, current_load) VALUES
  ('A-1-1', 'Zone-A', '1', '1', 200, 0),
  ('A-1-2', 'Zone-A', '1', '2', 150, 0),
  ('B-2-1', 'Zone-B', '2', '1', 300, 0),
  ('B-2-2', 'Zone-B', '2', '2', 250, 0),
  ('C-3-1', 'Zone-C', '3', '1', 100, 0);

-- Suppliers
INSERT IGNORE INTO suppliers (name, phone, email, address) VALUES
  ('TechSupply Co.',    '+1-800-111-2222', 'contact@techsupply.com',   '123 Tech Street, Silicon Valley, CA'),
  ('FurniCorp Ltd.',    '+1-800-333-4444', 'sales@furnicorp.com',       '456 Wood Ave, Portland, OR'),
  ('PackPro Inc.',      '+1-800-555-6666', 'info@packpro.com',          '789 Box Road, Chicago, IL'),
  ('SafeGuard LLC.',    '+1-800-777-8888', 'support@safeguard.com',     '321 Safety Blvd, Houston, TX'),
  ('OfficeWorld Corp.', '+1-800-999-0000', 'orders@officeworld.com',    '654 Pen Lane, New York, NY');

-- Products
INSERT IGNORE INTO products (name, description, quantity, price, min_threshold, category_id, rack_id, supplier_id) VALUES
  ('Laptop Dell XPS 15',    'High-performance laptop',            50,  1299.99, 5,  1, 1, 1),
  ('USB-C Hub 7-Port',      '7-port USB-C hub with HDMI',         120, 45.99,  10, 1, 1, 1),
  ('Office Chair Ergonomic','Ergonomic office chair',             30,  349.99,  5, 2, 2, 2),
  ('Standing Desk',         'Height-adjustable standing desk',   15,  649.99,  3, 2, 2, 2),
  ('Bubble Wrap Roll 50m',  '50m bubble wrap protective roll',   200, 12.99,  20, 3, 3, 3),
  ('Cardboard Box Large',   'Large cardboard boxes, pack of 20', 150, 24.99,  30, 3, 3, 3),
  ('Safety Helmet',         'Hard hat construction helmet',      80,  29.99,  10, 4, 4, 4),
  ('Safety Goggles',        'Anti-fog safety goggles',           60,  14.99,  15, 4, 4, 4),
  ('A4 Paper Ream',         '500 sheets A4 80gsm paper',         7,   8.99,   20, 5, 5, 5),
  ('Ballpoint Pens Box',    'Box of 50 blue ballpoint pens',     3,   6.99,   15, 5, 5, 5);

-- Activity Logs
INSERT INTO activity_logs (activity_type, description) VALUES
  ('SYSTEM',   'Warehouse Management System initialized'),
  ('PRODUCT',  'Initial inventory seeded with 10 products'),
  ('USER',     'Default admin and user accounts created');
