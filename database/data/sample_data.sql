-- ============================================
-- Supply Chain Management Data Warehouse
-- Sample Data for Assignment Requirements
-- ============================================

-- Clear existing data
TRUNCATE TABLE Shipment_History, Shipments, Orders, Time, Warehouses, Suppliers, Products CASCADE;

-- Reset sequences
ALTER SEQUENCE products_product_id_seq RESTART WITH 1;
ALTER SEQUENCE suppliers_supplier_id_seq RESTART WITH 1;
ALTER SEQUENCE warehouses_warehouse_id_seq RESTART WITH 1;
ALTER SEQUENCE orders_order_id_seq RESTART WITH 1;
ALTER SEQUENCE shipments_shipment_id_seq RESTART WITH 1;

-- ============================================
-- Products table
-- ============================================
INSERT INTO Products (product_name, category, unit_price) VALUES
('Laptop Pro 15', 'Electronics', 1299.99),
('Wireless Mouse', 'Electronics', 29.99),
('Office Chair', 'Furniture', 249.99),
('Standing Desk', 'Furniture', 399.99),
('Smartphone X1', 'Electronics', 799.99),
('Tablet Air', 'Electronics', 499.99),
('Conference Table', 'Furniture', 899.99),
('LED Monitor 27"', 'Electronics', 329.99),
('Ergonomic Keyboard', 'Electronics', 89.99),
('Bookshelf Unit', 'Furniture', 199.99),
('Gaming Headset', 'Electronics', 149.99),
('Desk Lamp', 'Furniture', 79.99),
('Wireless Charger', 'Electronics', 39.99),
('File Cabinet', 'Furniture', 159.99),
('Printer All-in-One', 'Electronics', 199.99),
('Coffee Table', 'Furniture', 299.99),
('USB Hub', 'Electronics', 24.99),
('Lounge Chair', 'Furniture', 449.99),
('Smart Watch', 'Electronics', 299.99),
('Storage Cabinet', 'Furniture', 179.99);

-- ============================================
-- Suppliers table
-- ============================================
INSERT INTO Suppliers (supplier_name, contact_email, phone, address) VALUES
('TechSource Inc', 'orders@techsource.com', '555-0101', '123 Tech Ave, Silicon Valley, CA'),
('ElectroSupply Co', 'sales@electrosupply.com', '555-0102', '456 Electronics Blvd, Austin, TX'),
('FurniturePro Ltd', 'info@furniturepro.com', '555-0103', '789 Furniture St, Grand Rapids, MI'),
('GlobalTech Solutions', 'contact@globaltech.com', '555-0104', '321 Innovation Dr, Seattle, WA'),
('OfficeMax Supply', 'orders@officemax.com', '555-0105', '654 Business Pkwy, Atlanta, GA'),
('ModernDesign Co', 'sales@moderndesign.com', '555-0106', '987 Design Ave, Denver, CO');

-- ============================================
-- Warehouses table
-- ============================================
INSERT INTO Warehouses (warehouse_name, location, manager_name) VALUES
('East Coast Hub', 'New York, NY', 'John Smith'),
('West Coast Center', 'Los Angeles, CA', 'Sarah Johnson'),
('Central Distribution', 'Chicago, IL', 'Mike Davis'),
('Southern Depot', 'Atlanta, GA', 'Lisa Wilson'),
('Northwest Facility', 'Seattle, WA', 'Robert Brown');

-- ============================================
-- Time table (2 years of data: 2023-2024)
-- ============================================
INSERT INTO Time (date_value, year, month, day, quarter, day_of_week, month_name)
SELECT 
    date_value,
    EXTRACT(YEAR FROM date_value)::INTEGER,
    EXTRACT(MONTH FROM date_value)::INTEGER,
    EXTRACT(DAY FROM date_value)::INTEGER,
    EXTRACT(QUARTER FROM date_value)::INTEGER,
    EXTRACT(DOW FROM date_value)::INTEGER,
    TO_CHAR(date_value, 'Month')
FROM generate_series('2023-01-01'::date, '2024-12-31'::date, '1 day'::interval) as date_value;

-- ============================================
-- Orders table (1200 orders across 2 years)
-- ============================================
INSERT INTO Orders (product_id, supplier_id, quantity, unit_price, total_value, order_date, status)
SELECT 
    (RANDOM() * 19 + 1)::INTEGER as product_id,
    (RANDOM() * 5 + 1)::INTEGER as supplier_id,
    (RANDOM() * 100 + 1)::INTEGER as quantity,
    p.unit_price,
    ((RANDOM() * 100 + 1)::INTEGER * p.unit_price) as total_value,
    (t.date_value) as order_date,
    CASE (RANDOM() * 4)::INTEGER
        WHEN 0 THEN 'pending'
        WHEN 1 THEN 'confirmed'
        WHEN 2 THEN 'shipped'
        ELSE 'delivered'
    END as status
FROM Products p
CROSS JOIN (
    SELECT date_value 
    FROM Time 
    WHERE date_value BETWEEN '2023-01-01' AND '2024-12-31'
    ORDER BY RANDOM() 
    LIMIT 1200
) t
WHERE p.product_id = (RANDOM() * 19 + 1)::INTEGER
LIMIT 1200;

-- ============================================
-- Shipments table (80% of delivered orders)
-- ============================================
INSERT INTO Shipments (order_id, product_id, warehouse_id, quantity, shipment_date, delivery_date, shipping_time_days, shipment_value, status)
SELECT 
    o.order_id,
    o.product_id,
    (RANDOM() * 4 + 1)::INTEGER as warehouse_id,
    LEAST(o.quantity, (RANDOM() * o.quantity + 1)::INTEGER) as quantity,
    o.order_date + (RANDOM() * 5 + 1)::INTEGER * INTERVAL '1 day' as shipment_date,
    o.order_date + (RANDOM() * 15 + 5)::INTEGER * INTERVAL '1 day' as delivery_date,
    (RANDOM() * 12 + 2)::INTEGER as shipping_time_days,
    o.total_value * (0.7 + RANDOM() * 0.6) as shipment_value,
    CASE (RANDOM() * 4)::INTEGER
        WHEN 0 THEN 'shipped'
        WHEN 1 THEN 'in_transit'
        WHEN 2 THEN 'delivered'
        ELSE 'delivered'
    END as status
FROM Orders o
WHERE o.status IN ('shipped', 'delivered')
ORDER BY RANDOM()
LIMIT (SELECT COUNT(*) * 0.8 FROM Orders WHERE status IN ('shipped', 'delivered'))::INTEGER;

-- Update shipping_time_days based on actual dates
UPDATE Shipments 
SET shipping_time_days = GREATEST(1, EXTRACT(days FROM delivery_date - shipment_date)::INTEGER)
WHERE delivery_date IS NOT NULL;

-- ============================================
-- Add specific data for year-over-year analysis
-- ============================================

-- 2023 Supplier Orders
INSERT INTO Orders (product_id, supplier_id, quantity, unit_price, total_value, order_date, status)
SELECT 
    (s.supplier_id % 20) + 1 as product_id, -- Each supplier gets consistent products
    s.supplier_id,
    (RANDOM() * 50 + 25)::INTEGER as quantity,
    p.unit_price,
    ((RANDOM() * 50 + 25)::INTEGER * p.unit_price) as total_value,
    '2023-01-01'::date + (RANDOM() * 364)::INTEGER * INTERVAL '1 day' as order_date,
    'delivered'
FROM Suppliers s
CROSS JOIN (SELECT * FROM Products ORDER BY RANDOM() LIMIT 1) p,
generate_series(1, 20) -- 20 orders per supplier in 2023
ORDER BY s.supplier_id;

-- 2024 Supplier Orders (with different patterns)
INSERT INTO Orders (product_id, supplier_id, quantity, unit_price, total_value, order_date, status)
SELECT 
    (s.supplier_id % 20) + 1 as product_id,
    s.supplier_id,
    CASE 
        WHEN s.supplier_id IN (1, 3) THEN (RANDOM() * 80 + 40)::INTEGER -- Increased volume
        WHEN s.supplier_id = 2 THEN (RANDOM() * 20 + 5)::INTEGER        -- Decreased volume
        ELSE (RANDOM() * 50 + 25)::INTEGER                               -- Stable
    END as quantity,
    p.unit_price,
    CASE 
        WHEN s.supplier_id IN (1, 3) THEN ((RANDOM() * 80 + 40)::INTEGER * p.unit_price)
        WHEN s.supplier_id = 2 THEN ((RANDOM() * 20 + 5)::INTEGER * p.unit_price)
        ELSE ((RANDOM() * 50 + 25)::INTEGER * p.unit_price)
    END as total_value,
    '2024-01-01'::date + (RANDOM() * 364)::INTEGER * INTERVAL '1 day' as order_date,
    'delivered'
FROM Suppliers s
CROSS JOIN (SELECT * FROM Products ORDER BY RANDOM() LIMIT 1) p,
generate_series(1, 25) -- 25 orders per supplier in 2024
ORDER BY s.supplier_id;

-- Add shipments for the new supplier orders
INSERT INTO Shipments (order_id, product_id, warehouse_id, quantity, shipment_date, delivery_date, shipping_time_days, shipment_value, status)
SELECT 
    o.order_id,
    o.product_id,
    (RANDOM() * 4 + 1)::INTEGER as warehouse_id,
    o.quantity,
    o.order_date + (RANDOM() * 3 + 1)::INTEGER * INTERVAL '1 day' as shipment_date,
    o.order_date + (RANDOM() * 12 + 4)::INTEGER * INTERVAL '1 day' as delivery_date,
    (RANDOM() * 10 + 3)::INTEGER as shipping_time_days,
    o.total_value,
    'delivered'
FROM Orders o
WHERE o.order_id > (SELECT MAX(order_id) - 270 FROM Orders) -- Last 270 orders (supplier orders)
AND o.status = 'delivered';

-- Final update for shipping times based on actual dates
UPDATE Shipments 
SET shipping_time_days = GREATEST(1, EXTRACT(days FROM delivery_date - shipment_date)::INTEGER)
WHERE delivery_date IS NOT NULL AND shipment_date IS NOT NULL;

-- ============================================
-- Sample Shipment History for testing triggers
-- ============================================
INSERT INTO Shipment_History (shipment_id, action_type, old_quantity, old_shipment_date, old_delivery_date, old_status, change_date, changed_by)
SELECT 
    s.shipment_id,
    'UPDATE',
    s.quantity - 1,
    s.shipment_date - INTERVAL '1 day',
    s.delivery_date - INTERVAL '1 day',
    'shipped',
    s.created_at + INTERVAL '1 hour',
    'admin_user'
FROM Shipments s
WHERE s.shipment_id <= 10; -- Sample history for first 10 shipments

-- ============================================
-- Data Summary and Validation
-- ============================================
DO $$
DECLARE
    product_count INTEGER;
    supplier_count INTEGER;
    warehouse_count INTEGER;
    order_count INTEGER;
    shipment_count INTEGER;
    time_count INTEGER;
    electronics_products INTEGER;
    furniture_products INTEGER;
    year_2023_orders INTEGER;
    year_2024_orders INTEGER;
BEGIN
    SELECT COUNT(*) INTO product_count FROM Products;
    SELECT COUNT(*) INTO supplier_count FROM Suppliers;
    SELECT COUNT(*) INTO warehouse_count FROM Warehouses;
    SELECT COUNT(*) INTO order_count FROM Orders;
    SELECT COUNT(*) INTO shipment_count FROM Shipments;
    SELECT COUNT(*) INTO time_count FROM Time;
    
    SELECT COUNT(*) INTO electronics_products FROM Products WHERE category = 'Electronics';
    SELECT COUNT(*) INTO furniture_products FROM Products WHERE category = 'Furniture';
    
    SELECT COUNT(*) INTO year_2023_orders FROM Orders WHERE EXTRACT(YEAR FROM order_date) = 2023;
    SELECT COUNT(*) INTO year_2024_orders FROM Orders WHERE EXTRACT(YEAR FROM order_date) = 2024;
    
    RAISE NOTICE '=== SUPPLY CHAIN DATA WAREHOUSE LOADED ===';
    RAISE NOTICE 'Products: % (Electronics: %, Furniture: %)', product_count, electronics_products, furniture_products;
    RAISE NOTICE 'Suppliers: %', supplier_count;
    RAISE NOTICE 'Warehouses: %', warehouse_count;
    RAISE NOTICE 'Time Records: % (2 years)', time_count;
    RAISE NOTICE 'Orders: % (2023: %, 2024: %)', order_count, year_2023_orders, year_2024_orders;
    RAISE NOTICE 'Shipments: %', shipment_count;
    RAISE NOTICE '==========================================';
    RAISE NOTICE 'Ready for assignment queries!';
    RAISE NOTICE '==========================================';
END $$;

-- ============================================
-- Quick Data Validation Queries
-- ============================================

-- Verify product categories
SELECT category, COUNT(*) as product_count, AVG(unit_price) as avg_price
FROM Products 
GROUP BY category;

-- Verify date ranges
SELECT 
    MIN(order_date) as earliest_order,
    MAX(order_date) as latest_order,
    COUNT(*) as total_orders
FROM Orders;

-- Verify shipment data quality
SELECT 
    status,
    COUNT(*) as shipment_count,
    AVG(shipping_time_days) as avg_shipping_time,
    AVG(shipment_value) as avg_value
FROM Shipments 
GROUP BY status;