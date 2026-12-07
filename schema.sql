-- schema.sql — Table definitions for agritrade_db
-- Re-runnable: drops tables in reverse dependency order first.
-- Engine: InnoDB | Charset: utf8mb4 | Collation: utf8mb4_unicode_ci

-- ============================================================
-- 0. Create & select the database
-- ============================================================
CREATE DATABASE IF NOT EXISTS agritrade_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE agritrade_db;

-- ============================================================
-- 1. Drop tables in reverse dependency order
--    (children before parents so FK constraints don't block)
-- ============================================================
DROP TABLE IF EXISTS Deliveries;
DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS Order_Items;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Grain_Quality;
DROP TABLE IF EXISTS Listings;
DROP TABLE IF EXISTS Harvests;
DROP TABLE IF EXISTS Farms;
DROP TABLE IF EXISTS Crops;
DROP TABLE IF EXISTS Users;

-- ============================================================
-- 2. Users
--    Central identity table. Roles: farmer posts listings,
--    buyer places orders, admin manages the platform.
-- ============================================================
CREATE TABLE Users (
    user_id       INT            NOT NULL AUTO_INCREMENT,
    full_name     VARCHAR(150)   NOT NULL,
    email         VARCHAR(254)   NOT NULL,
    password_hash VARCHAR(256)   NOT NULL,
    phone         VARCHAR(20)    DEFAULT NULL,
    role          ENUM('farmer','buyer','admin') NOT NULL DEFAULT 'buyer',
    district      VARCHAR(100)   DEFAULT NULL,
    state         VARCHAR(100)   DEFAULT NULL,
    is_active     TINYINT(1)     NOT NULL DEFAULT 1,
    created_at    DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (user_id),
    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 3. Crops
--    Master catalogue of grain/crop types (wheat, rice, etc.).
--    Listings reference this table to stay normalised.
-- ============================================================
CREATE TABLE Crops (
    crop_id   INT          NOT NULL AUTO_INCREMENT,
    crop_name VARCHAR(100) NOT NULL,
    category  VARCHAR(100) DEFAULT NULL,   -- e.g. "Cereal", "Pulse", "Oilseed"

    PRIMARY KEY (crop_id),
    UNIQUE KEY uq_crops_name (crop_name)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 4. Farms
--    A farmer may own multiple farms. Stores location and
--    total cultivable area for traceability.
-- ============================================================
CREATE TABLE Farms (
    farm_id    INT             NOT NULL AUTO_INCREMENT,
    farmer_id  INT             NOT NULL,
    farm_name  VARCHAR(150)    NOT NULL,
    district   VARCHAR(100)    NOT NULL,
    state      VARCHAR(100)    NOT NULL,
    area_acres DECIMAL(10, 2)  NOT NULL CHECK (area_acres > 0),

    PRIMARY KEY (farm_id),
    CONSTRAINT fk_farms_farmer
        FOREIGN KEY (farmer_id) REFERENCES Users (user_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    INDEX idx_farms_farmer   (farmer_id),
    INDEX idx_farms_district (district)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 5. Harvests
--    Records a specific harvest event: which farm grew which
--    crop, in which season, and how much was produced.
-- ============================================================
CREATE TABLE Harvests (
    harvest_id             INT             NOT NULL AUTO_INCREMENT,
    farm_id                INT             NOT NULL,
    crop_id                INT             NOT NULL,
    season                 VARCHAR(50)     DEFAULT NULL,   -- e.g. "Rabi 2025", "Kharif 2024"
    harvest_date           DATE            DEFAULT NULL,
    quantity_harvested_qtl DECIMAL(10, 2)  NOT NULL CHECK (quantity_harvested_qtl > 0),

    PRIMARY KEY (harvest_id),
    CONSTRAINT fk_harvests_farm
        FOREIGN KEY (farm_id) REFERENCES Farms (farm_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_harvests_crop
        FOREIGN KEY (crop_id) REFERENCES Crops (crop_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    INDEX idx_harvests_farm    (farm_id),
    INDEX idx_harvests_crop    (crop_id),
    INDEX idx_harvests_date    (harvest_date)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 6. Listings
--    A farmer publishes a harvest (or part of it) for sale.
--    price_per_qtl and available_qty_qtl drive the marketplace.
-- ============================================================
CREATE TABLE Listings (
    listing_id        INT             NOT NULL AUTO_INCREMENT,
    harvest_id        INT             NOT NULL,
    farmer_id         INT             NOT NULL,
    title             VARCHAR(200)    NOT NULL,
    variety           VARCHAR(100)    DEFAULT NULL,          -- e.g. "HD-2967 (Wheat)"
    price_per_qtl     DECIMAL(10, 2)  NOT NULL CHECK (price_per_qtl > 0),
    available_qty_qtl DECIMAL(10, 2)  NOT NULL DEFAULT 0.00 CHECK (available_qty_qtl >= 0),
    status            ENUM('active','sold_out','inactive') NOT NULL DEFAULT 'active',
    image_path        VARCHAR(255)    DEFAULT NULL,          -- relative path; NULL if no image
    created_at        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (listing_id),
    CONSTRAINT fk_listings_harvest
        FOREIGN KEY (harvest_id) REFERENCES Harvests (harvest_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_listings_farmer
        FOREIGN KEY (farmer_id) REFERENCES Users (user_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    INDEX idx_listings_status      (status),
    INDEX idx_listings_price       (price_per_qtl),
    INDEX idx_listings_farmer      (farmer_id),
    INDEX idx_listings_status_price (status, price_per_qtl)   -- composite for the browse page
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 7. Grain_Quality
--    Optional quality report attached to a listing, submitted
--    by the farmer and reviewed by an admin.
-- ============================================================
CREATE TABLE Grain_Quality (
    quality_id         INT             NOT NULL AUTO_INCREMENT,
    listing_id         INT             NOT NULL,
    moisture_percent   DECIMAL(5, 2)   DEFAULT NULL,   -- e.g. 12.50
    grade              VARCHAR(20)     DEFAULT NULL,   -- e.g. "FAQ", "Grade A"
    purity_percent     DECIMAL(5, 2)   DEFAULT NULL,
    inspection_status  ENUM('pending','submitted','reviewed') NOT NULL DEFAULT 'pending',
    inspection_date    DATE            DEFAULT NULL,
    notes              TEXT            DEFAULT NULL,

    PRIMARY KEY (quality_id),
    CONSTRAINT fk_quality_listing
        FOREIGN KEY (listing_id) REFERENCES Listings (listing_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    INDEX idx_quality_listing (listing_id),
    INDEX idx_quality_status  (inspection_status)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 8. Orders
--    A buyer's purchase session. May contain multiple
--    listings (line items stored in Order_Items).
-- ============================================================
CREATE TABLE Orders (
    order_id      INT             NOT NULL AUTO_INCREMENT,
    buyer_id      INT             NOT NULL,
    order_date    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount  DECIMAL(12, 2)  NOT NULL DEFAULT 0.00,
    order_status  ENUM('pending','confirmed','dispatched','delivered','cancelled')
                                  NOT NULL DEFAULT 'pending',

    PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_buyer
        FOREIGN KEY (buyer_id) REFERENCES Users (user_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    INDEX idx_orders_buyer  (buyer_id),
    INDEX idx_orders_status (order_status),
    INDEX idx_orders_date   (order_date)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 9. Order_Items
--    Each row is one listing's line within an order.
--    unit_price is a snapshot of the agreed price at order
--    time — it must not change if the listing price changes later.
-- ============================================================
CREATE TABLE Order_Items (
    order_item_id  INT             NOT NULL AUTO_INCREMENT,
    order_id       INT             NOT NULL,
    listing_id     INT             NOT NULL,
    quantity_qtl   DECIMAL(10, 2)  NOT NULL CHECK (quantity_qtl > 0),
    unit_price     DECIMAL(10, 2)  NOT NULL,   -- price snapshot at order time

    PRIMARY KEY (order_item_id),
    CONSTRAINT fk_items_order
        FOREIGN KEY (order_id) REFERENCES Orders (order_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_items_listing
        FOREIGN KEY (listing_id) REFERENCES Listings (listing_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    INDEX idx_items_order   (order_id),
    INDEX idx_items_listing (listing_id)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 10. Payments
--     Simulated payment record tied to an order.
--     No real payment gateway — status is updated manually
--     or by admin to reflect the agreed transaction outcome.
-- ============================================================
CREATE TABLE Payments (
    payment_id      INT             NOT NULL AUTO_INCREMENT,
    order_id        INT             NOT NULL,
    amount          DECIMAL(12, 2)  NOT NULL,
    method          ENUM('cash','upi_simulated','bank_transfer_simulated')
                                    NOT NULL DEFAULT 'cash',
    payment_status  ENUM('pending','paid','failed','refunded')
                                    NOT NULL DEFAULT 'pending',
    payment_date    DATETIME        DEFAULT NULL,   -- NULL until payment is recorded

    PRIMARY KEY (payment_id),
    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id) REFERENCES Orders (order_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    INDEX idx_payments_order  (order_id),
    INDEX idx_payments_status (payment_status)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 11. Deliveries
--     Tracks the physical dispatch and receipt of grain for
--     an order. Quantities received may differ from dispatched
--     due to transit loss — both are recorded for audit.
-- ============================================================
CREATE TABLE Deliveries (
    delivery_id              INT             NOT NULL AUTO_INCREMENT,
    order_id                 INT             NOT NULL,
    dispatch_date            DATE            DEFAULT NULL,
    receipt_date             DATE            DEFAULT NULL,
    quantity_dispatched_qtl  DECIMAL(10, 2)  DEFAULT NULL,
    quantity_received_qtl    DECIMAL(10, 2)  DEFAULT NULL,
    delivery_status          ENUM('not_dispatched','in_transit','received')
                                             NOT NULL DEFAULT 'not_dispatched',

    PRIMARY KEY (delivery_id),
    CONSTRAINT fk_deliveries_order
        FOREIGN KEY (order_id) REFERENCES Orders (order_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    INDEX idx_deliveries_order  (order_id),
    INDEX idx_deliveries_status (delivery_status)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
