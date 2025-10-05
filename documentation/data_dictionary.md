# Data Dictionary for Supply Chain Data Warehouse

## Overview
This data dictionary provides detailed descriptions of all tables, columns, and relationships within the Supply Chain Data Warehouse. The schema follows a star design pattern optimized for analytical queries.

## 📊 Fact Tables

### fact_shipments
**Description**: Core transactional table containing shipment records and delivery tracking.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `shipment_id` | SERIAL | PRIMARY KEY | Unique identifier for each shipment |
| `order_id` | INTEGER | FOREIGN KEY | References fact_orders.order_id |
| `product_id` | INTEGER | FOREIGN KEY | References dim_products.product_id |
| `warehouse_id` | INTEGER | FOREIGN KEY | References dim_warehouses.warehouse_id |
| `quantity` | INTEGER | NOT NULL, CHECK > 0 | Number of units shipped |
| `shipment_date` | DATE | NOT NULL | Date shipment was dispatched |
| `delivery_date` | DATE | | Actual delivery date (NULL if pending) |
| `shipping_cost` | DECIMAL(10,2) | CHECK >= 0 | Cost of shipping this order |
| `status` | VARCHAR(20) | DEFAULT 'pending' | Current shipment status |
| `notes` | TEXT | | Additional shipment notes |

### fact_orders
**Description**: Purchase orders linking customers, products, and suppliers.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `order_id` | SERIAL | PRIMARY KEY | Unique identifier for each order |
| `customer_id` | INTEGER | FOREIGN KEY | References dim_customers.customer_id |
| `product_id` | INTEGER | FOREIGN KEY | References dim_products.product_id |
| `supplier_id` | INTEGER | FOREIGN KEY | References dim_suppliers.supplier_id |
| `order_date` | DATE | NOT NULL | Date order was placed |
| `quantity` | INTEGER | NOT NULL, CHECK > 0 | Quantity ordered |
| `unit_price` | DECIMAL(10,2) | NOT NULL, CHECK > 0 | Price per unit at time of order |
| `total_amount` | DECIMAL(12,2) | GENERATED | Calculated as quantity * unit_price |

## 🗂️ Dimension Tables

### dim_products
**Description**: Product catalog with categories and pricing information.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `product_id` | SERIAL | PRIMARY KEY | Unique product identifier |
| `product_name` | VARCHAR(100) | NOT NULL | Product name |
| `category_id` | INTEGER | FOREIGN KEY | References product_categories.category_id |
| `supplier_id` | INTEGER | FOREIGN KEY | Primary supplier for this product |
| `price` | DECIMAL(10,2) | NOT NULL, CHECK > 0 | Current product price |
| `description` | TEXT | | Product description |
| `weight_kg` | DECIMAL(5,2) | CHECK > 0 | Product weight in kilograms |

### dim_suppliers
**Description**: Supplier directory with contact and location information.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `supplier_id` | SERIAL | PRIMARY KEY | Unique supplier identifier |
| `supplier_name` | VARCHAR(100) | NOT NULL, UNIQUE | Supplier company name |
| `contact_person` | VARCHAR(100) | | Primary contact person |
| `email` | VARCHAR(100) | UNIQUE | Contact email address |
| `phone` | VARCHAR(20) | | Contact phone number |
| `address` | TEXT | | Full supplier address |
| `country` | VARCHAR(50) | NOT NULL | Supplier country |

### dim_warehouses
**Description**: Distribution centers and fulfillment locations.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `warehouse_id` | SERIAL | PRIMARY KEY | Unique warehouse identifier |
| `warehouse_name` | VARCHAR(100) | NOT NULL | Warehouse name |
| `city` | VARCHAR(50) | NOT NULL | City location |
| `state` | VARCHAR(50) | | State/province |
| `country` | VARCHAR(50) | NOT NULL | Country |
| `capacity` | INTEGER | CHECK > 0 | Maximum storage capacity |
| `manager` | VARCHAR(100) | | Warehouse manager name |

### dim_customers
**Description**: Customer information and contact details.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `customer_id` | SERIAL | PRIMARY KEY | Unique customer identifier |
| `customer_name` | VARCHAR(100) | NOT NULL | Customer name |
| `email` | VARCHAR(100) | UNIQUE | Customer email |
| `phone` | VARCHAR(20) | | Contact phone |
| `address` | TEXT | | Customer address |
| `registration_date` | DATE | DEFAULT CURRENT_DATE | Account creation date |

### product_categories
**Description**: Product category classification system.

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `category_id` | SERIAL | PRIMARY KEY | Unique category identifier |
| `category_name` | VARCHAR(50) | NOT NULL, UNIQUE | Category name |
| `description` | TEXT | | Category description |

## 📋 Audit Tables

### shipment_history
**Description**: Historical tracking table for shipment modifications (populated by triggers).

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `history_id` | SERIAL | PRIMARY KEY | Unique history record identifier |
| `shipment_id` | INTEGER | NOT NULL | Original shipment ID |
| `operation` | VARCHAR(10) | NOT NULL | Operation type: INSERT, UPDATE, DELETE |
| `old_values` | JSONB | | Previous field values (for UPDATE/DELETE) |
| `new_values` | JSONB | | New field values (for INSERT/UPDATE) |
| `changed_by` | VARCHAR(100) | DEFAULT USER | User who made the change |
| `changed_at` | TIMESTAMP | DEFAULT NOW() | When the change occurred |

## 🔗 Relationships

### Primary Relationships
- `fact_orders.customer_id` → `dim_customers.customer_id`
- `fact_orders.product_id` → `dim_products.product_id`
- `fact_orders.supplier_id` → `dim_suppliers.supplier_id`
- `fact_shipments.order_id` → `fact_orders.order_id`
- `fact_shipments.product_id` → `dim_products.product_id`
- `fact_shipments.warehouse_id` → `dim_warehouses.warehouse_id`
- `dim_products.category_id` → `product_categories.category_id`
- `dim_products.supplier_id` → `dim_suppliers.supplier_id`

### Indexes for Performance
- Primary keys (automatic unique indexes)
- Foreign key indexes for join optimization
- Composite indexes on date ranges for time-based queries
- Category and supplier indexes for filtering operations

## 📈 Sample Data Volumes
- **Products**: 20 items across Electronics and Furniture
- **Suppliers**: 6 suppliers with global presence  
- **Warehouses**: 5 distribution centers across US
- **Customers**: 50 registered customers
- **Orders**: 1,000+ orders (2023-2024)
- **Shipments**: 800+ completed and pending shipments

---
*This schema supports both operational queries and analytical reporting for supply chain insights.*
- **Columns**:
  - `date_id` (INT, Primary Key): Unique identifier for each date.
  - `date` (DATE): The actual date.
  - `month` (INT): Month of the year.
  - `quarter` (INT): Quarter of the year.
  - `year` (INT): Year.

## Relationships
- **Shipments** references **Products**, **Suppliers**, **Warehouses**, and **Orders** through foreign keys.
- **Time** table can be used for date-related analysis in conjunction with other tables.

## Constraints
- Foreign keys in the **Shipments** table ensure referential integrity with the **Products**, **Suppliers**, **Warehouses**, and **Orders** tables.
- Primary keys ensure uniqueness for each record in their respective tables.

## Usage
This data dictionary serves as a reference for developers, data analysts, and stakeholders to understand the structure and relationships within the Supply Chain Data Warehouse, facilitating better data management and analysis.