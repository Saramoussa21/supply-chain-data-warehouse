#!/bin/bash

# This script sets up the supply chain data warehouse by executing the necessary SQL scripts.

# Define database connection parameters
DB_HOST="localhost"
DB_PORT="5432"
DB_NAME="supply_chain_warehouse"
DB_USER="postgres"
DB_PASSWORD="123456"

# Export the password for psql
export PGPASSWORD=$DB_PASSWORD

# Function to execute SQL scripts
execute_sql() {
    local sql_file=$1
    echo "Executing $sql_file..."
    psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -f $sql_file
}

# Create the database if it doesn't exist
echo "Creating database if it doesn't exist..."
psql -h $DB_HOST -p $DB_PORT -U $DB_USER -c "CREATE DATABASE $DB_NAME;"


# Create tables
execute_sql "../database/schema/01_create_tables.sql"

# Create indexes
execute_sql "../database/schema/02_create_indexes.sql"

# Create views
execute_sql "../database/schema/03_create_views.sql"

# Create stored procedures
execute_sql "../database/schema/04_create_stored_procedures.sql"

# Create triggers
execute_sql "../database/schema/05_create_triggers.sql"

# Load sample data
execute_sql "../database/data/sample_data.sql"


echo "Database setup completed successfully."