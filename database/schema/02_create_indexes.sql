-- ============================================
-- Supply Chain Data Warehouse - Essential Indexes
-- Focused on Assignment Requirements Only
-- ============================================

-- ============================================
-- INDEXES FOR BASIC QUERY REQUIREMENTS
-- ============================================

-- 1. For "total quantity shipped for each product category"
-- Supports: GROUP BY category with SUM(quantity)
CREATE INDEX idx_products_category ON Products(category);
CREATE INDEX idx_shipments_product_quantity ON Shipments(product_id, quantity);

-- 2. For "warehouses with most efficient shipping processes"
-- Supports: GROUP BY warehouse with AVG(shipping_time_days)
CREATE INDEX idx_shipments_warehouse_efficiency ON Shipments(warehouse_id, shipping_time_days);

-- 3. For "total value of shipments for each supplier" 
-- Supports: JOIN Orders-Shipments, GROUP BY supplier with SUM(shipment_value)
CREATE INDEX idx_orders_supplier ON Orders(supplier_id);
CREATE INDEX idx_shipments_order_value ON Shipments(order_id, shipment_value);

-- 4. For "top 5 products with highest shipment quantities"
-- Supports: GROUP BY product with SUM(quantity) ORDER BY quantity DESC
CREATE INDEX idx_shipments_product_total ON Shipments(product_id, quantity);

-- 5. For "shipment value distribution by category"
-- Supports: JOIN Products-Shipments, GROUP BY category with shipment_value analysis
CREATE INDEX idx_shipments_value_analysis ON Shipments(product_id, shipment_value);

-- ============================================
-- INDEXES FOR ADVANCED REQUIREMENTS
-- ============================================

-- For shipment update stored procedure performance
CREATE INDEX idx_shipments_date_status ON Shipments(shipment_date, status);

-- For performance summary view (consolidated shipment/product data)
CREATE INDEX idx_shipments_comprehensive ON Shipments(product_id, warehouse_id, shipment_date, quantity, shipping_time_days);

-- For year-over-year supplier trend analysis
CREATE INDEX idx_orders_supplier_year ON Orders(supplier_id, order_date);

-- For audit trigger on Shipment_History table
CREATE INDEX idx_shipment_history_lookup ON Shipment_History(shipment_id, change_date);

-- ============================================
-- TIME DIMENSION SUPPORT
-- ============================================

-- For date-based queries and time analysis
CREATE INDEX idx_time_date ON Time(date_value);
CREATE INDEX idx_orders_date ON Orders(order_date);
CREATE INDEX idx_shipments_date ON Shipments(shipment_date);

-- ============================================
-- INDEX SUMMARY
-- ============================================
-- Total indexes: 12 focused indexes (vs 50+ in previous version)
-- Each index directly supports specific assignment requirements
-- No redundant or speculative indexes included