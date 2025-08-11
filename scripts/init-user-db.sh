#!/bin/bash
set -e

# Read password from Docker Swarm secret
ODOO_DB_PASS=$(cat /run/secrets/odoo_pg_password)

# Run SQL using psql (assumes POSTGRES_USER and POSTGRES_DB are set correctly)
psql -v ON_ERROR_STOP=1 --username "postgres" --dbname "postgres" <<-EOSQL
  DO \$\$
  BEGIN
    IF NOT EXISTS (
      SELECT FROM pg_roles WHERE rolname = 'odoo'
    ) THEN
      CREATE ROLE odoo WITH LOGIN PASSWORD '${ODOO_DB_PASS}' CREATEDB;
    ELSE
      ALTER ROLE odoo CREATEDB;
    END IF;
  END
  \$\$;
EOSQL

echo "✅ Checked/created user 'odoo' in PostgreSQL."
