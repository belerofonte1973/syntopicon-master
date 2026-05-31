#!/bin/bash
# Run this with: sudo -u postgres bash setup_db.sh
set -e

psql -c "DROP DATABASE IF EXISTS syntopicon_dev;"
psql -c "DROP USER IF EXISTS syntopicon;"
psql -c "CREATE USER syntopicon WITH PASSWORD 'syntopicon_dev';"
psql -c "CREATE DATABASE syntopicon_dev OWNER syntopicon;"
psql -c "GRANT ALL PRIVILEGES ON DATABASE syntopicon_dev TO syntopicon;"
psql -d syntopicon_dev -c "CREATE EXTENSION IF NOT EXISTS \"uuid-ossp\";"

echo "Database syntopicon_dev created successfully."
