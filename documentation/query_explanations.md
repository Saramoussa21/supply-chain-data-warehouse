# Query Explanations

This document provides detailed explanations for each SQL query implemented in the Supply Chain Management Data Warehouse project. Each query serves a specific purpose in analyzing and managing shipment data effectively.

## Basic Tasks

### 1. Total Quantity Shipped by Category
**File:** `queries/basic_tasks/01_total_quantity_by_category.sql`

**Purpose:** This query calculates the total quantity of products shipped for each product category. It aggregates shipment data based on product categories to provide insights into which categories are performing well.

**How it Works:** 
- It joins the `Shipments` table with the `Products` table on the product ID.
- It groups the results by product category and sums the quantities shipped.

### 2. Efficient Warehouses
**File:** `queries/basic_tasks/02_efficient_warehouses.sql`

**Purpose:** This query identifies warehouses that have the most efficient shipping processes by calculating the average shipping times.

**How it Works:**
- It joins the `Shipments` table with the `Warehouses` table.
- It calculates the average shipping time for each warehouse and orders the results to highlight the most efficient ones.

### 3. Supplier Shipment Values
**File:** `queries/basic_tasks/03_supplier_shipment_values.sql`

**Purpose:** This query calculates the total value of shipments for each supplier, providing insights into supplier performance.

**How it Works:**
- It joins the `Shipments` table with the `Suppliers` table.
- It sums the shipment values grouped by supplier ID.

### 4. Top Products
**File:** `queries/basic_tasks/04_top_products.sql`

**Purpose:** This query retrieves the top 5 products with the highest total shipment quantities, helping to identify best-selling products.

**How it Works:**
- It aggregates shipment quantities by product ID and orders the results in descending order, limiting the output to the top 5 products.

### 5. Shipment Value Distribution
**File:** `queries/basic_tasks/05_shipment_value_distribution.sql`

**Purpose:** This query shows the distribution of shipment values for each product category, allowing for analysis of value distribution across categories.

**How it Works:**
- It groups shipment values by product category and provides a summary of the total shipment values for each category.

## Advanced Tasks

### 6. Update Shipment Procedure
**File:** `queries/advanced_tasks/06_update_shipment_procedure.sql`

**Purpose:** This stored procedure allows for updating shipment records based on various factors, such as shipping delays.

**How it Works:**
- It accepts parameters for shipment ID and updated values, and modifies the corresponding record in the `Shipments` table.

### 7. Performance Summary View
**File:** `queries/advanced_tasks/07_performance_summary_view.sql`

**Purpose:** This view provides a consolidated summary of shipment and product performance, including total quantities, average shipping times, and shipment patterns.

**How it Works:**
- It combines data from multiple tables to present a comprehensive overview of performance metrics.

### 8. Supplier Trend Analysis
**File:** `queries/advanced_tasks/08_supplier_trend_analysis.sql`

**Purpose:** This query identifies suppliers with significant increases or decreases in shipment values compared to the previous year.

**How it Works:**
- It compares current year shipment values against previous year values for each supplier and highlights significant changes.

### 9. Audit Trigger
**File:** `queries/advanced_tasks/09_audit_trigger.sql`

**Purpose:** This trigger automatically updates a historical tracking table whenever a shipment record is modified or deleted, ensuring data integrity and traceability.

**How it Works:**
- It captures changes to the `Shipments` table and logs them into a historical table for auditing purposes.

---

This document serves as a guide to understanding the purpose and functionality of each query within the Supply Chain Management Data Warehouse project. Each query is designed to facilitate data analysis and improve decision-making processes related to supply chain operations.