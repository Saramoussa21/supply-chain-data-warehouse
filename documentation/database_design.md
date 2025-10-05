# Database Design Documentation for Supply Chain Data Warehouse

## Overview

This document outlines the database schema for the Supply Chain Data Warehouse. It includes detailed descriptions of the tables, their relationships, and the purpose of each table within the context of the supply chain management system.

## Tables

### 1. Shipments

- **Description**: This table stores information about each shipment, including the product shipped, quantity, shipment date, and associated supplier and warehouse.
- **Columns**:
  - `shipment_id` (INT, Primary Key): Unique identifier for each shipment.
  - `product_id` (INT, Foreign Key): References the Products table.
  - `supplier_id` (INT, Foreign Key): References the Suppliers table.
  - `warehouse_id` (INT, Foreign Key): References the Warehouses table.
  - `quantity` (INT): Number of units shipped.
  - `shipment_date` (DATE): Date the shipment was made.

### 2. Products

- **Description**: This table contains information about the products available for shipment.
- **Columns**:
  - `product_id` (INT, Primary Key): Unique identifier for each product.
  - `product_name` (VARCHAR): Name of the product.
  - `category` (VARCHAR): Category to which the product belongs.
  - `price` (DECIMAL): Price of the product.

### 3. Suppliers

- **Description**: This table holds details about suppliers providing products.
- **Columns**:
  - `supplier_id` (INT, Primary Key): Unique identifier for each supplier.
  - `supplier_name` (VARCHAR): Name of the supplier.
  - `contact_info` (VARCHAR): Contact information for the supplier.

### 4. Warehouses

- **Description**: This table contains information about warehouses where products are stored.
- **Columns**:
  - `warehouse_id` (INT, Primary Key): Unique identifier for each warehouse.
  - `warehouse_name` (VARCHAR): Name of the warehouse.
  - `location` (VARCHAR): Physical location of the warehouse.

### 5. Orders

- **Description**: This table tracks orders placed for products.
- **Columns**:
  - `order_id` (INT, Primary Key): Unique identifier for each order.
  - `product_id` (INT, Foreign Key): References the Products table.
  - `quantity` (INT): Quantity ordered.
  - `order_date` (DATE): Date the order was placed.

### 6. Time

- **Description**: This table provides date-related information for analysis.
- **Columns**:
  - `date_id` (INT, Primary Key): Unique identifier for each date.
  - `date` (DATE): The actual date.
  - `month` (INT): Month of the year.
  - `quarter` (INT): Quarter of the year.
  - `year` (INT): Year.

## Relationships

- **Shipments**:
  - Many-to-One relationship with **Products** (each shipment references one product).
  - Many-to-One relationship with **Suppliers** (each shipment references one supplier).
  - Many-to-One relationship with **Warehouses** (each shipment references one warehouse).

- **Orders**:
  - Many-to-One relationship with **Products** (each order references one product).

## Indexes

Indexes will be created on key columns such as `product_id`, `supplier_id`, and `warehouse_id` in the Shipments table to enhance query performance.

## Views

Views will be defined to provide simplified access to complex queries, such as consolidated shipment data and performance summaries.

## Stored Procedures and Triggers

Stored procedures will be implemented to allow for updates to shipment records based on various factors, and triggers will be created to maintain historical tracking of shipment records.

## Conclusion

This database design provides a robust framework for managing supply chain data, facilitating efficient queries and reporting. The relationships between tables ensure data integrity and support comprehensive analysis of shipment activities.