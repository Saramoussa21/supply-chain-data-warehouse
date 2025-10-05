# ============================================
# Supply Chain Data Warehouse Setup Script
# Supports both local PostgreSQL and Docker
# ============================================

param(
    [string]$DatabaseName = "supply_chain_dw",
    [string]$Username = "postgres",
    [string]$Host = "localhost",
    [string]$Port = "5432",
    [switch]$UseDocker,
    [string]$ContainerName = "postgres"
)

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Supply Chain Data Warehouse Setup" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Auto-detect if PostgreSQL is running in Docker
if (-not $UseDocker) {
    Write-Host "Detecting PostgreSQL installation..." -ForegroundColor Yellow
    
    # First check for local psql
    try {
        $pgVersion = psql --version 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✓ Local PostgreSQL found: $pgVersion" -ForegroundColor Green
            $UseLocalPostgres = $true
        }
    } catch {
        $UseLocalPostgres = $false
    }
    
    # Check for Docker PostgreSQL if local not found
    if (-not $UseLocalPostgres) {
        try {
            $dockerContainers = docker ps --filter "ancestor=postgres" --format "{{.Names}}" 2>$null
            if ($dockerContainers -and $LASTEXITCODE -eq 0) {
                Write-Host "✓ Docker PostgreSQL container(s) found: $dockerContainers" -ForegroundColor Green
                Write-Host "💡 Consider using .\scripts\setup_docker.ps1 for Docker setup" -ForegroundColor Cyan
                $UseDocker = $true
                $ContainerName = $dockerContainers.Split("`n")[0]  # Use first container
            }
        } catch {
            # Docker not available
        }
    }
    
    # If neither found, provide guidance
    if (-not $UseLocalPostgres -and -not $UseDocker) {
        Write-Host "✗ PostgreSQL not found!" -ForegroundColor Red
        Write-Host ""
        Write-Host "Options:" -ForegroundColor Yellow
        Write-Host "1. Install PostgreSQL locally: https://www.postgresql.org/download/" -ForegroundColor White
        Write-Host "2. Use Docker: docker run --name postgres -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d postgres:15" -ForegroundColor White
        Write-Host "3. Use existing Docker container: .\scripts\setup_docker.ps1 -ContainerName 'your-container'" -ForegroundColor White
        exit 1
    }
}

if ($UseDocker) {
    Write-Host "🐳 Using Docker PostgreSQL setup..." -ForegroundColor Cyan
    Write-Host "Redirecting to Docker setup script..." -ForegroundColor Yellow
    & ".\scripts\setup_docker.ps1" -ContainerName $ContainerName -DatabaseName $DatabaseName -Username $Username
    exit $LASTEXITCODE
}

Write-Host ""

# Database setup
Write-Host "Database Configuration:" -ForegroundColor Cyan
Write-Host "  Host: $Host" -ForegroundColor White
Write-Host "  Port: $Port" -ForegroundColor White
Write-Host "  Database: $DatabaseName" -ForegroundColor White
Write-Host "  User: $Username" -ForegroundColor White
Write-Host ""

# Create database
Write-Host "Step 1: Creating database '$DatabaseName'..." -ForegroundColor Yellow
$createDbResult = psql -U $Username -h $Host -p $Port -c "CREATE DATABASE $DatabaseName;" 2>&1
if ($LASTEXITCODE -eq 0 -or $createDbResult -like "*already exists*") {
    Write-Host "✓ Database ready" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to create database" -ForegroundColor Red
    Write-Host $createDbResult -ForegroundColor Red
    exit 1
}

# Create tables
Write-Host "Step 2: Creating tables and schema..." -ForegroundColor Yellow
$schemaResult = psql -U $Username -h $Host -p $Port -d $DatabaseName -f "database\schema\01_create_tables.sql" 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Tables created successfully" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to create tables" -ForegroundColor Red
    Write-Host $schemaResult -ForegroundColor Red
    exit 1
}

# Create indexes
Write-Host "Step 3: Creating indexes for performance..." -ForegroundColor Yellow
$indexResult = psql -U $Username -h $Host -p $Port -d $DatabaseName -f "database\schema\02_create_indexes.sql" 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Indexes created successfully" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to create indexes" -ForegroundColor Red
    Write-Host $indexResult -ForegroundColor Red
    exit 1
}

# Load sample data
Write-Host "Step 4: Loading sample data (this may take a few minutes)..." -ForegroundColor Yellow
$dataResult = psql -U $Username -h $Host -p $Port -d $DatabaseName -f "database\data\sample_data.sql" 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Sample data loaded successfully" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to load sample data" -ForegroundColor Red
    Write-Host $dataResult -ForegroundColor Red
    exit 1
}

# Verify data
Write-Host "Step 5: Verifying data integrity..." -ForegroundColor Yellow
$verifyResult = psql -U $Username -h $Host -p $Port -d $DatabaseName -c "
SELECT 
    'Products' as table_name, COUNT(*) as record_count FROM dim_products
UNION ALL
SELECT 'Suppliers', COUNT(*) FROM dim_suppliers
UNION ALL  
SELECT 'Warehouses', COUNT(*) FROM dim_warehouses
UNION ALL
SELECT 'Customers', COUNT(*) FROM dim_customers
UNION ALL
SELECT 'Orders', COUNT(*) FROM fact_orders
UNION ALL
SELECT 'Shipments', COUNT(*) FROM fact_shipments;" 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Data verification completed" -ForegroundColor Green
    Write-Host ""
    Write-Host "Data Summary:" -ForegroundColor Cyan
    Write-Host $verifyResult -ForegroundColor White
} else {
    Write-Host "⚠ Data verification failed" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "✅ Setup completed successfully!" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Cyan
Write-Host "1. Connect to database: psql -U $Username -h $Host -p $Port -d $DatabaseName" -ForegroundColor White
Write-Host "2. Run sample queries from the queries/ folder" -ForegroundColor White
Write-Host "3. Execute tests: .\scripts\run_tests.ps1" -ForegroundColor White
Write-Host ""
Write-Host "Database Connection Info:" -ForegroundColor Cyan
Write-Host "  Host: $Host" -ForegroundColor White
Write-Host "  Port: $Port" -ForegroundColor White
Write-Host "  Database: $DatabaseName" -ForegroundColor White
Write-Host "  User: $Username" -ForegroundColor White
Write-Host ""