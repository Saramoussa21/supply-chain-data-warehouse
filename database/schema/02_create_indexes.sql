-- ============================================
-- Supply Chain Data Warehouse - Essential Indexes
-- Focused on Assignment Requirements Only
-- ============================================

-- ============================================
-- INDEXES FOR BASIC QUERY REQUIREMENTS
-- ============================================

-- === Dimension tables ===
-- Already have PKs; add only if you frequently filter by these attributes:
CREATE INDEX IF NOT EXISTS ix_products_category      ON Products(category);
CREATE INDEX IF NOT EXISTS ix_suppliers_name         ON Suppliers(supplier_name);
CREATE INDEX IF NOT EXISTS ix_warehouses_location    ON Warehouses(location);

-- Time dim already has UNIQUE(date_value). Good.

-- === Orders (FKs and common filters) ===
CREATE INDEX IF NOT EXISTS ix_orders_product         ON Orders(product_id);
CREATE INDEX IF NOT EXISTS ix_orders_supplier        ON Orders(supplier_id);
CREATE INDEX IF NOT EXISTS ix_orders_date            ON Orders(order_date);
CREATE INDEX IF NOT EXISTS ix_orders_status          ON Orders(status);

-- === Shipments (fact) ===
-- FK/Join helpers:
CREATE INDEX IF NOT EXISTS ix_shipments_order        ON Shipments(order_id);
CREATE INDEX IF NOT EXISTS ix_shipments_product      ON Shipments(product_id);
CREATE INDEX IF NOT EXISTS ix_shipments_warehouse    ON Shipments(warehouse_id);

-- Date access (range filters, recency):
CREATE INDEX IF NOT EXISTS ix_shipments_ship_date    ON Shipments(shipment_date);
CREATE INDEX IF NOT EXISTS ix_shipments_deliv_date   ON Shipments(delivery_date);
