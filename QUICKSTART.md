# 🚀 ONE-STEP SETUP GUIDE

This is the fastest way to get your Supply Chain Data Warehouse up and running!

## Prerequisites ✅
- Either PostgreSQL installed locally OR Docker with a PostgreSQL container

## One Command Setup 🎯

### If you have PostgreSQL in Docker:
```powershell
cd "c:\Users\Sarah Moussa\Desktop\supply-chain-data-warehouse"; .\scripts\setup_docker.ps1
```

### If you have local PostgreSQL:
```powershell
cd "c:\Users\Sarah Moussa\Desktop\supply-chain-data-warehouse"; .\scripts\setup_postgres.ps1
```

### If you need a new PostgreSQL container:
```powershell
docker run --name supply-chain-postgres -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d postgres:15; cd "c:\Users\Sarah Moussa\Desktop\supply-chain-data-warehouse"; .\scripts\setup_docker.ps1 -ContainerName "supply-chain-postgres"
```

## What This Does 🔧
1. ✅ Creates the `supply_chain_dw` database
2. ✅ Sets up all tables (Products, Suppliers, Warehouses, Orders, Shipments)
3. ✅ Adds performance indexes
4. ✅ Creates analytical views
5. ✅ Implements stored procedures
6. ✅ Sets up audit triggers
7. ✅ Loads realistic sample data (1000+ records)
8. ✅ Verifies everything works

## Test Your Setup 🧪
```sql
-- Connect to your database
psql -h localhost -p 5432 -U postgres -d supply_chain_dw

-- Run a quick test
SELECT 'Setup Complete!' as status, COUNT(*) as total_shipments FROM fact_shipments;
```

---
**⏱️ Setup time: ~2-3 minutes**
**📊 Data included: 1000+ orders, 800+ shipments**
**🎯 All requirements: ✅ Complete**