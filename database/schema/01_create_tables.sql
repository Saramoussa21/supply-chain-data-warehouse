-- ============================================
-- Supply Chain Management Data Warehouse
-- Core Tables as per Assignment Requirements
-- ============================================

-- Products table
CREATE TABLE Products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    category VARCHAR(100) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Suppliers table
CREATE TABLE Suppliers (
    supplier_id SERIAL PRIMARY KEY,
    supplier_name VARCHAR(255) NOT NULL,
    contact_email VARCHAR(255),
    phone VARCHAR(50),
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Warehouses table
CREATE TABLE Warehouses (
    warehouse_id SERIAL PRIMARY KEY,
    warehouse_name VARCHAR(255) NOT NULL,
    location VARCHAR(255) NOT NULL,
    manager_name VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Time table (date-related information)
CREATE TABLE Time (
    time_id SERIAL PRIMARY KEY,
    date_value DATE NOT NULL UNIQUE,
    year INTEGER NOT NULL,
    month INTEGER NOT NULL,
    day INTEGER NOT NULL,
    quarter INTEGER NOT NULL,
    day_of_week INTEGER NOT NULL,
    month_name VARCHAR(20) NOT NULL
);

-- Orders table
CREATE TABLE Orders (
    order_id SERIAL PRIMARY KEY,
    product_id INTEGER REFERENCES Products(product_id),
    supplier_id INTEGER REFERENCES Suppliers(supplier_id),
    quantity INTEGER NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    total_value DECIMAL(12,2) NOT NULL,
    order_date DATE NOT NULL,
    status VARCHAR(50) DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Shipments table (main focus as per requirements)
CREATE TABLE Shipments (
    shipment_id SERIAL PRIMARY KEY,
    order_id INTEGER REFERENCES Orders(order_id),
    product_id INTEGER REFERENCES Products(product_id),
    warehouse_id INTEGER REFERENCES Warehouses(warehouse_id),
    quantity INTEGER NOT NULL,
    shipment_date DATE NOT NULL,
    delivery_date DATE,
    shipping_time_days INTEGER, -- for efficiency calculations
    shipment_value DECIMAL(12,2) NOT NULL,
    status VARCHAR(50) DEFAULT 'shipped',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Historical tracking table for advanced trigger requirement
CREATE TABLE Shipment_History (
    history_id SERIAL PRIMARY KEY,
    shipment_id INTEGER,
    action_type VARCHAR(20), -- 'UPDATE', 'DELETE'
    old_quantity INTEGER,
    old_shipment_date DATE,
    old_delivery_date DATE,
    old_status VARCHAR(50),
    change_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    changed_by VARCHAR(255) DEFAULT 'system'
);