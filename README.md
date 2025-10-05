# Supply Chain Data Warehouse

A comprehensive PostgreSQL-based data warehouse implementation for supply chain management and analytics.

## 🚀 Quick Start

### Option 1: Docker PostgreSQL (Recommended)
If you already have a Docker PostgreSQL container running:

```powershell
# 1. Start your Docker PostgreSQL container
docker start <your-postgres-container-name>

# 2. Navigate to project directory
cd "c:\Users\Sarah Moussa\Desktop\supply-chain-data-warehouse"

# 3. Run the setup script with Docker connection
.\scripts\setup_docker.ps1 -ContainerName "your-postgres-container-name"
```

### Option 2: Local PostgreSQL Installation
```powershell
# 1. Navigate to project directory
cd "c:\Users\Sarah Moussa\Desktop\supply-chain-data-warehouse"

# 2. Run automated setup script
.\scripts\setup_postgres.ps1
```

### Option 3: New Docker Container
```powershell
# 1. Create and start PostgreSQL container
docker run --name supply-chain-postgres -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d postgres:15

# 2. Navigate to project directory
cd "c:\Users\Sarah Moussa\Desktop\supply-chain-data-warehouse"

# 3. Run setup script
.\scripts\setup_docker.ps1 -ContainerName "supply-chain-postgres"
```

## 📋 What's Included

### ✅ Basic Requirements
- Total quantity shipped by product category
- Most efficient warehouses by shipping times
- Total shipment value per supplier
- Top 5 products by shipment quantity
- Shipment value distribution by category

### ✅ Advanced Features
- Stored procedure for shipment updates
- Consolidated performance summary view
- Year-over-year supplier trend analysis
- Automatic audit trail triggers

## 🗄️ Database Schema

### Core Tables
## 🧪 Testing Your Setup

After setup, verify the implementation:
```sql
-- Connect to database
psql -U postgres -h localhost -d supply_chain_dw

-- Check data load
SELECT 'Products' as table_name, COUNT(*) FROM dim_products
UNION ALL SELECT 'Shipments', COUNT(*) FROM fact_shipments;

-- Test basic queries
\i queries/basic_tasks/01_total_quantity_by_category.sql

-- Test advanced features
SELECT update_shipment_record(1, '2024-02-15', 'delivered', 'Test update');
```

## 📁 Project Structure
```
supply-chain-data-warehouse/
├── 📂 database/
│   ├── 📂 schema/              # Database table definitions
│   │   ├── 01_create_tables.sql
│   │   ├── 02_create_indexes.sql
│   │   ├── 03_create_views.sql
│   │   ├── 04_create_stored_procedures.sql
│   │   └── 05_create_triggers.sql
│   └── 📂 data/
│       └── sample_data.sql     # Realistic test data
├── 📂 queries/
│   ├── 📂 basic_tasks/         # Core requirements (Tasks 1-5)
│   │   ├── 01_total_quantity_by_category.sql
│   │   ├── 02_efficient_warehouses.sql
│   │   ├── 03_supplier_shipment_values.sql
│   │   ├── 04_top_products.sql
│   │   └── 05_shipment_value_distribution.sql
│   └── 📂 advanced_tasks/      # Advanced features (Tasks 6-9)
│       ├── 06_update_shipment_procedure.sql
│       ├── 07_performance_summary_view.sql
│       ├── 08_supplier_trend_analysis.sql
│       └── 09_audit_trigger.sql
├── 📂 scripts/                 # Setup and maintenance
│   ├── setup_postgres.ps1     # Local PostgreSQL setup
│   ├── setup_docker.ps1       # Docker PostgreSQL setup
│   └── run_tests.sql          # Execute all tests
├── 📂 documentation/           # Technical documentation
│   ├── database_design.md
│   ├── data_dictionary.md
│   └── query_explanations.md
└── 📋 README.md               # This file
```

## 🎯 Requirements Checklist

### ✅ Basic Tasks (All Implemented)
- [x] Total quantity shipped by product category
- [x] Most efficient warehouses by shipping times  
- [x] Total shipment value per supplier
- [x] Top 5 products by shipment quantity
- [x] Shipment value distribution by category

### ✅ Advanced Tasks (All Implemented)
- [x] Stored procedure for shipment updates
- [x] Consolidated performance summary view
- [x] Year-over-year supplier trend analysis
- [x] Automatic audit trail triggers

## 🚀 Deployment Ready
This project is complete and ready for submission! It includes:
- Professional documentation
- Automated setup scripts
- Comprehensive test data
- All required and bonus features
- Production-ready SQL code

---
*Built with PostgreSQL • Optimized for Analytics • Production Ready*
  - **schema/**: SQL files to create tables, indexes, views, stored procedures, and triggers.
  - **data/**: Sample and test data for populating the database.
  - **migrations/**: SQL commands for setting up the initial database schema and data.

- **queries/**: Contains SQL queries for basic and advanced tasks.
  - **basic_tasks/**: Queries for fundamental analyses, such as total quantities shipped and supplier shipment values.
  - **advanced_tasks/**: More complex queries and stored procedures for deeper insights and data manipulation.

- **documentation/**: Provides detailed documentation, including database design, data dictionary, and query explanations.

- **scripts/**: Contains scripts for setting up the database and running tests.

- **tests/**: SQL files for validating data integrity and query performance.

## Setup Instructions
1. **Database Setup**: Run the `setup_database.sh` script located in the `scripts/` directory to create the database schema and populate it with sample data.
2. **Run Tests**: Execute the `run_tests.sql` script in the `scripts/` directory to validate the integrity of the data and the performance of the queries.

## Usage Guidelines
- Use the SQL files in the `queries/basic_tasks/` directory for standard analyses.
- For advanced analyses, refer to the SQL files in the `queries/advanced_tasks/` directory.
- Review the documentation in the `documentation/` directory for detailed explanations of the database schema and queries.
