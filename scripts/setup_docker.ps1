# ============================================
# Supply Chain Data Warehouse - Docker Setup
# For PostgreSQL running in Docker containers
# ============================================

param(
    [string]$ContainerName = "postgres",
    [string]$DatabaseName = "supply_chain_dw",
    [string]$Username = "postgres",
    [string]$Password = "postgres"
)

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Supply Chain DW - Docker PostgreSQL Setup" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Check if Docker is available
Write-Host "Checking Docker installation..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Docker found: $dockerVersion" -ForegroundColor Green
    } else {
        throw "Docker not found"
    }
} catch {
    Write-Host "✗ Docker not found!" -ForegroundColor Red
    Write-Host "Please install Docker Desktop from: https://www.docker.com/products/docker-desktop" -ForegroundColor Yellow
    exit 1
}

# Check if container exists and is running
Write-Host "Checking PostgreSQL container '$ContainerName'..." -ForegroundColor Yellow
$containerStatus = docker ps -a --filter "name=$ContainerName" --format "{{.Status}}" 2>$null

if (-not $containerStatus) {
    Write-Host "✗ Container '$ContainerName' not found!" -ForegroundColor Red
    Write-Host "Available containers:" -ForegroundColor Yellow
    docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"
    Write-Host ""
    Write-Host "To create a new PostgreSQL container, run:" -ForegroundColor Cyan
    Write-Host "docker run --name $ContainerName -e POSTGRES_PASSWORD=$Password -p 5432:5432 -d postgres:15" -ForegroundColor White
    exit 1
}

if ($containerStatus -notlike "*Up*") {
    Write-Host "Starting container '$ContainerName'..." -ForegroundColor Yellow
    docker start $ContainerName
    Start-Sleep -Seconds 3
    Write-Host "✓ Container started" -ForegroundColor Green
} else {
    Write-Host "✓ Container '$ContainerName' is running" -ForegroundColor Green
}

Write-Host ""
Write-Host "Database Configuration:" -ForegroundColor Cyan
Write-Host "  Container: $ContainerName" -ForegroundColor White
Write-Host "  Database: $DatabaseName" -ForegroundColor White
Write-Host "  User: $Username" -ForegroundColor White
Write-Host ""

# Wait for PostgreSQL to be ready
Write-Host "Waiting for PostgreSQL to be ready..." -ForegroundColor Yellow
$maxRetries = 10
$retryCount = 0

do {
    $retryCount++
    try {
        $testResult = docker exec $ContainerName pg_isready -U $Username 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✓ PostgreSQL is ready" -ForegroundColor Green
            break
        }
    } catch {}
    
    if ($retryCount -ge $maxRetries) {
        Write-Host "✗ PostgreSQL failed to start after $maxRetries attempts" -ForegroundColor Red
        exit 1
    }
    
    Write-Host "  Waiting... (attempt $retryCount/$maxRetries)" -ForegroundColor Gray
    Start-Sleep -Seconds 2
} while ($retryCount -lt $maxRetries)

# Create database
Write-Host "Step 1: Creating database '$DatabaseName'..." -ForegroundColor Yellow
$createDbResult = docker exec $ContainerName psql -U $Username -c "CREATE DATABASE $DatabaseName;" 2>&1
if ($LASTEXITCODE -eq 0 -or $createDbResult -like "*already exists*") {
    Write-Host "✓ Database ready" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to create database" -ForegroundColor Red
    Write-Host $createDbResult -ForegroundColor Red
    exit 1
}

# Function to execute SQL file in Docker container
function Execute-SQLFile {
    param($SqlFile, $Description)
    
    Write-Host "Step $($args[2]): $Description..." -ForegroundColor Yellow
    
    # Copy SQL file to container
    docker cp $SqlFile "$($ContainerName):/tmp/$(Split-Path $SqlFile -Leaf)"
    
    # Execute SQL file
    $result = docker exec $ContainerName psql -U $Username -d $DatabaseName -f "/tmp/$(Split-Path $SqlFile -Leaf)" 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ $Description completed" -ForegroundColor Green
    } else {
        Write-Host "✗ Failed: $Description" -ForegroundColor Red
        Write-Host $result -ForegroundColor Red
        exit 1
    }
}

# Execute setup files
Execute-SQLFile "database\schema\01_create_tables.sql" "Creating tables and schema" 2
Execute-SQLFile "database\schema\02_create_indexes.sql" "Creating performance indexes" 3
Execute-SQLFile "database\schema\03_create_views.sql" "Creating analytical views" 4
Execute-SQLFile "database\schema\04_create_stored_procedures.sql" "Creating stored procedures" 5
Execute-SQLFile "database\schema\05_create_triggers.sql" "Creating audit triggers" 6

# Load sample data
Write-Host "Step 7: Loading sample data (this may take a few minutes)..." -ForegroundColor Yellow
docker cp "database\data\sample_data.sql" "$($ContainerName):/tmp/sample_data.sql"
$dataResult = docker exec $ContainerName psql -U $Username -d $DatabaseName -f "/tmp/sample_data.sql" 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Sample data loaded successfully" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to load sample data" -ForegroundColor Red
    Write-Host $dataResult -ForegroundColor Red
    exit 1
}

# Verify data
Write-Host "Step 8: Verifying data integrity..." -ForegroundColor Yellow
$verifyResult = docker exec $ContainerName psql -U $Username -d $DatabaseName -c "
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
Write-Host "✅ Docker setup completed successfully!" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Cyan
Write-Host "1. Connect via Docker: docker exec -it $ContainerName psql -U $Username -d $DatabaseName" -ForegroundColor White
Write-Host "2. Or connect externally: psql -h localhost -p 5432 -U $Username -d $DatabaseName" -ForegroundColor White
Write-Host "3. Run sample queries from the queries/ folder" -ForegroundColor White
Write-Host "4. Execute tests: .\scripts\run_tests.sql" -ForegroundColor White
Write-Host ""
Write-Host "Connection Info:" -ForegroundColor Cyan
Write-Host "  Container: $ContainerName" -ForegroundColor White
Write-Host "  Host: localhost" -ForegroundColor White
Write-Host "  Port: 5432" -ForegroundColor White
Write-Host "  Database: $DatabaseName" -ForegroundColor White
Write-Host "  User: $Username" -ForegroundColor White
Write-Host ""