-- seed.sql — Illustrative Sample Data for AgriTrade
-- All data is fictional, simulated, and for academic DBMS demonstration purposes.
-- Engine: InnoDB | Charset: utf8mb4

USE agritrade_db;

-- Disable foreign key checks during batch seed loading
SET FOREIGN_KEY_CHECKS = 0;

-- -----------------------------------------------------------------------------
-- 1. USERS (Seed password for all demo accounts: Demo@1234)
-- -----------------------------------------------------------------------------
TRUNCATE TABLE Users;
INSERT INTO Users (user_id, full_name, email, password_hash, phone, role, district, state, is_active) VALUES
(1,  'Ramesh Kumar',       'farmer1@example.com', 'scrypt:32768:8:1$FOQbkR6XMs5sAJW0$5cf25ae145690dbfc5c6804c2326983f5aead76116b8a729ec19e38298c7e703044820c73ba53b7dbeec4d73319a142907ac37afb72e6fe9acd07eb31260b6d3', '+91 98765 43210', 'farmer', 'Sehore',   'Madhya Pradesh', 1),
(2,  'Suresh Patel',       'farmer2@example.com', 'scrypt:32768:8:1$FOQbkR6XMs5sAJW0$5cf25ae145690dbfc5c6804c2326983f5aead76116b8a729ec19e38298c7e703044820c73ba53b7dbeec4d73319a142907ac37afb72e6fe9acd07eb31260b6d3', '+91 98765 43211', 'farmer', 'Indore',   'Madhya Pradesh', 1),
(3,  'Harpreet Singh',     'farmer3@example.com', 'scrypt:32768:8:1$FOQbkR6XMs5sAJW0$5cf25ae145690dbfc5c6804c2326983f5aead76116b8a729ec19e38298c7e703044820c73ba53b7dbeec4d73319a142907ac37afb72e6fe9acd07eb31260b6d3', '+91 98765 43212', 'farmer', 'Karnal',   'Haryana',        1),
(4,  'Rajesh Verma',       'farmer4@example.com', 'scrypt:32768:8:1$FOQbkR6XMs5sAJW0$5cf25ae145690dbfc5c6804c2326983f5aead76116b8a729ec19e38298c7e703044820c73ba53b7dbeec4d73319a142907ac37afb72e6fe9acd07eb31260b6d3', '+91 98765 43213', 'farmer', 'Ujjain',   'Madhya Pradesh', 1),
(5,  'Baldev Sharma',      'farmer5@example.com', 'scrypt:32768:8:1$FOQbkR6XMs5sAJW0$5cf25ae145690dbfc5c6804c2326983f5aead76116b8a729ec19e38298c7e703044820c73ba53b7dbeec4d73319a142907ac37afb72e6fe9acd07eb31260b6d3', '+91 98765 43214', 'farmer', 'Ludhiana', 'Punjab',         1),
(6,  'Anil Yadav',         'farmer6@example.com', 'scrypt:32768:8:1$FOQbkR6XMs5sAJW0$5cf25ae145690dbfc5c6804c2326983f5aead76116b8a729ec19e38298c7e703044820c73ba53b7dbeec4d73319a142907ac37afb72e6fe9acd07eb31260b6d3', '+91 98765 43215', 'farmer', 'Kota',     'Rajasthan',      1),
(7,  'Priya Sharma',       'buyer1@example.com',  'scrypt:32768:8:1$FOQbkR6XMs5sAJW0$5cf25ae145690dbfc5c6804c2326983f5aead76116b8a729ec19e38298c7e703044820c73ba53b7dbeec4d73319a142907ac37afb72e6fe9acd07eb31260b6d3', '+91 98765 43216', 'buyer',  'Indore',   'Madhya Pradesh', 1),
(8,  'Amit Agrawal',       'buyer2@example.com',  'scrypt:32768:8:1$FOQbkR6XMs5sAJW0$5cf25ae145690dbfc5c6804c2326983f5aead76116b8a729ec19e38298c7e703044820c73ba53b7dbeec4d73319a142907ac37afb72e6fe9acd07eb31260b6d3', '+91 98765 43217', 'buyer',  'Bhopal',   'Madhya Pradesh', 1),
(9,  'Kisan Grain Mills',  'buyer3@example.com',  'scrypt:32768:8:1$FOQbkR6XMs5sAJW0$5cf25ae145690dbfc5c6804c2326983f5aead76116b8a729ec19e38298c7e703044820c73ba53b7dbeec4d73319a142907ac37afb72e6fe9acd07eb31260b6d3', '+91 98765 43218', 'buyer',  'New Delhi','Delhi',          1),
(10, 'Sunil Flour Mills',  'buyer4@example.com',  'scrypt:32768:8:1$FOQbkR6XMs5sAJW0$5cf25ae145690dbfc5c6804c2326983f5aead76116b8a729ec19e38298c7e703044820c73ba53b7dbeec4d73319a142907ac37afb72e6fe9acd07eb31260b6d3', '+91 98765 43219', 'buyer',  'Jaipur',   'Rajasthan',      1),
(11, 'System Administrator','admin1@example.com', 'scrypt:32768:8:1$FOQbkR6XMs5sAJW0$5cf25ae145690dbfc5c6804c2326983f5aead76116b8a729ec19e38298c7e703044820c73ba53b7dbeec4d73319a142907ac37afb72e6fe9acd07eb31260b6d3', '+91 98765 43220', 'admin',  'Bhopal',   'Madhya Pradesh', 1);

-- -----------------------------------------------------------------------------
-- 2. CROPS
-- -----------------------------------------------------------------------------
TRUNCATE TABLE Crops;
INSERT INTO Crops (crop_id, crop_name, category) VALUES
(1, 'Wheat',             'Cereal'),
(2, 'Basmati Rice',      'Cereal'),
(3, 'Yellow Maize',      'Coarse Cereal'),
(4, 'Mustard',           'Oilseed'),
(5, 'Chickpea (Chana)',  'Pulse'),
(6, 'Soybean',           'Oilseed');

-- -----------------------------------------------------------------------------
-- 3. FARMS
-- -----------------------------------------------------------------------------
TRUNCATE TABLE Farms;
INSERT INTO Farms (farm_id, farmer_id, farm_name, district, state, area_acres) VALUES
(1, 1, 'Green Valley Holdings',   'Sehore',   'Madhya Pradesh', 25.50),
(2, 1, 'Narmada Organic Parcel',  'Sehore',   'Madhya Pradesh', 18.00),
(3, 2, 'Malwa Agro Fields',       'Indore',   'Madhya Pradesh', 32.00),
(4, 3, 'Karnal Pioneer Acres',    'Karnal',   'Haryana',        45.00),
(5, 4, 'Mahakal Organic Farms',   'Ujjain',   'Madhya Pradesh', 20.00),
(6, 5, 'Punjab Golden Silos',     'Ludhiana', 'Punjab',         50.00),
(7, 6, 'Chambal Harvest Fields',  'Kota',     'Rajasthan',      30.00);

-- -----------------------------------------------------------------------------
-- 4. HARVESTS
-- -----------------------------------------------------------------------------
TRUNCATE TABLE Harvests;
INSERT INTO Harvests (harvest_id, farm_id, crop_id, season, harvest_date, quantity) VALUES
(1, 1, 1, 'Rabi 2026',  '2026-03-20', 500.00),
(2, 2, 1, 'Rabi 2026',  '2026-03-22', 350.00),
(3, 3, 3, 'Kharif 2025','2025-10-15', 400.00),
(4, 4, 2, 'Kharif 2025','2025-11-05', 600.00),
(5, 5, 5, 'Rabi 2026',  '2026-03-10', 250.00),
(6, 6, 1, 'Rabi 2026',  '2026-03-28', 750.00),
(7, 7, 4, 'Rabi 2026',  '2026-02-18', 300.00),
(8, 1, 6, 'Kharif 2025','2025-10-02', 280.00),
(9, 4, 2, 'Kharif 2025','2025-11-12', 450.00);

-- -----------------------------------------------------------------------------
-- 5. LISTINGS
-- -----------------------------------------------------------------------------
TRUNCATE TABLE Listings;
INSERT INTO Listings (listing_id, farmer_id, farm_id, harvest_id, crop_id, title, variety, price_per_qtl, available_qty_qtl, status) VALUES
(1, 1, 1, 1, 1, 'Sharbati Gold Wheat (Grade A+)', 'HD-2967',      2450.00, 390.00, 'active'),
(2, 1, 2, 2, 1, 'MP Sharbati Organic Wheat',      'C-306',        2600.00, 350.00, 'active'),
(3, 2, 3, 3, 3, 'Yellow Dent Hybrid Maize',       'DeKalb 9108',  1680.00, 320.00, 'active'),
(4, 3, 4, 4, 2, 'Basmati Rice Premium Long Grain','Pusa 1121',    3180.00, 180.00, 'active'),
(5, 4, 5, 5, 5, 'Desi Chana (Chickpeas)',         'JG-11',        4950.00, 200.00, 'active'),
(6, 5, 6, 6, 1, 'Punjab Bhal Wheat Grain',        'PBW-550',      2350.00, 600.00, 'active'),
(7, 6, 7, 7, 4, 'Mustard Seed Bold Black',        'Pusa Bold',    5420.00, 240.00, 'active'),
(8, 1, 1, 8, 6, 'Yellow Organic Soybean',         'JS-9560',      4300.00, 280.00, 'active'),
(9, 3, 4, 9, 2, 'Traditional Basmati Paddy',      'Taraori',      3050.00, 450.00, 'active');

-- -----------------------------------------------------------------------------
-- 6. GRAIN_QUALITY
-- -----------------------------------------------------------------------------
TRUNCATE TABLE Grain_Quality;
INSERT INTO Grain_Quality (quality_id, listing_id, moisture_percent, grade, purity_percent, inspection_status, inspection_date, notes) VALUES
(1, 1, 11.20, 'Grade A+', 99.40, 'reviewed', '2026-03-25', 'Certified low moisture, export grade'),
(2, 2, 10.80, 'Grade A',  98.90, 'reviewed', '2026-03-26', 'Excellent uniform grain size'),
(3, 3, 12.50, 'Grade B',  97.50, 'reviewed', '2025-10-20', 'Suitable for animal feed / starch mill'),
(4, 4, 11.00, 'Grade A+', 99.80, 'reviewed', '2025-11-10', 'Aroma and elongation tested'),
(5, 5, 10.50, 'Grade A',  98.70, 'reviewed', '2026-03-15', 'Clean pulse batch'),
(6, 6, 11.80, 'Grade A',  98.20, 'reviewed', '2026-04-01', 'High gluten index'),
(7, 7,  8.20, 'Grade A',  99.10, 'reviewed', '2026-02-22', 'Oil content estimated > 41%'),
(8, 8,  9.50, 'Grade A',  98.40, 'reviewed', '2025-10-08', 'Free from foreign pods'),
(9, 9, 12.00, 'Grade B',  97.90, 'reviewed', '2025-11-18', 'Traditional long paddy');

-- -----------------------------------------------------------------------------
-- 7. ORDERS
-- -----------------------------------------------------------------------------
TRUNCATE TABLE Orders;
INSERT INTO Orders (order_id, buyer_id, order_date, total_amount, order_status) VALUES
(1, 7,  '2026-09-01 10:15:00', 196000.00, 'confirmed'),
(2, 7,  '2026-09-02 11:30:00', 134400.00, 'confirmed'),
(3, 8,  '2026-09-03 14:00:00', 318000.00, 'dispatched'),
(4, 9,  '2026-09-04 16:45:00', 495000.00, 'delivered'),
(5, 10, '2026-09-05 09:20:00', 235000.00, 'pending'),
(6, 7,  '2026-09-06 13:10:00', 216800.00, 'confirmed'),
(7, 8,  '2026-09-07 15:40:00', 129000.00, 'dispatched'),
(8, 9,  '2026-09-08 17:05:00', 184000.00, 'delivered'),
(9, 10, '2026-09-09 12:50:00', 152500.00, 'cancelled');

-- -----------------------------------------------------------------------------
-- 8. ORDER_ITEMS
-- -----------------------------------------------------------------------------
TRUNCATE TABLE Order_Items;
INSERT INTO Order_Items (order_item_id, order_id, listing_id, quantity_qtl, unit_price) VALUES
(1, 1, 1,  80.00, 2450.00),
(2, 2, 3,  80.00, 1680.00),
(3, 3, 4, 100.00, 3180.00),
(4, 4, 5, 100.00, 4950.00),
(5, 5, 6, 100.00, 2350.00),
(6, 6, 7,  40.00, 5420.00),
(7, 7, 8,  30.00, 4300.00),
(8, 8, 1,  80.00, 2300.00),
(9, 9, 9,  50.00, 3050.00);

-- -----------------------------------------------------------------------------
-- 9. PAYMENTS (Simulated Escrow)
-- -----------------------------------------------------------------------------
TRUNCATE TABLE Payments;
INSERT INTO Payments (payment_id, order_id, amount, method, payment_status, payment_date) VALUES
(1, 1, 196000.00, 'upi_simulated',           'paid',     '2026-09-01 10:16:00'),
(2, 2, 134400.00, 'bank_transfer_simulated', 'paid',     '2026-09-02 11:32:00'),
(3, 3, 318000.00, 'bank_transfer_simulated', 'paid',     '2026-09-03 14:05:00'),
(4, 4, 495000.00, 'bank_transfer_simulated', 'paid',     '2026-09-04 16:50:00'),
(5, 5, 235000.00, 'upi_simulated',           'pending',  '2026-09-05 09:22:00'),
(6, 6, 216800.00, 'upi_simulated',           'paid',     '2026-09-06 13:12:00'),
(7, 7, 129000.00, 'bank_transfer_simulated', 'paid',     '2026-09-07 15:42:00'),
(8, 8, 184000.00, 'bank_transfer_simulated', 'paid',     '2026-09-08 17:10:00'),
(9, 9, 152500.00, 'upi_simulated',           'refunded', '2026-09-09 13:00:00');

-- -----------------------------------------------------------------------------
-- 10. DELIVERIES (APMC Weighbridge Verification)
-- -----------------------------------------------------------------------------
TRUNCATE TABLE Deliveries;
INSERT INTO Deliveries (delivery_id, order_id, dispatch_date, receipt_date, quantity_dispatched_qtl, quantity_received_qtl, delivery_status) VALUES
(1, 3, '2026-09-04', NULL,         100.00,   NULL, 'in_transit'),
(2, 4, '2026-09-05', '2026-09-07', 100.00,  99.60, 'received'),
(3, 7, '2026-09-08', NULL,          30.00,   NULL, 'in_transit'),
(4, 8, '2026-09-09', '2026-09-11',  80.00,  79.60, 'received');

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;
