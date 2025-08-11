#!/bin/bash
set -e
#set -x     # Optional: helpful for debugging

# Ensure /var/lib/odoo is writable by 'odoo' user if container starts as root (e.g., Swarm first-run)
if [ "$(id -u)" = "0" ]; then
    echo "🔧 Fixing ownership of /var/lib/odoo..."
    chown -R odoo:odoo /var/lib/odoo
fi

MAX_RETRIES=30
SLEEP_INTERVAL=2

# Set DB password from secret
if [ -f "$PASSWORD_FILE" ]; then
    echo "DB password file: $PASSWORD_FILE"
    DB_PASSWORD=$(cat "$PASSWORD_FILE")
fi

# Install Odoo Enterprise 
if [ ! -f /var/lib/odoo/.enterprise_installed ]; then
  echo "🔄 Running initial Enterprise module update..."
  odoo -d "$DB_NAME" -u web_enterprise --stop-after-init -w "$DB_PASSWORD"
  touch /var/lib/odoo/.enterprise_installed
fi

command -v getent >/dev/null || {
    echo "⚠️  Warning: 'getent' not found, skipping DNS check"
    SKIP_DNS_CHECK=true
}

command -v nc >/dev/null || {
    echo "⚠️  Warning: 'nc' (netcat) not found, skipping TCP port check"
    SKIP_TCP_CHECK=true
}

# Wait for DNS resolution
if [ -z "$SKIP_DNS_CHECK" ]; then
  echo "Waiting for Postgres to resolve..."
  retries=0
  until getent hosts db > /dev/null; do
    echo "Still waiting for Postgres DNS..."
    sleep "$SLEEP_INTERVAL"
    retries=$((retries + 1))
    if [ "$retries" -ge "$MAX_RETRIES" ]; then
      echo "❌ Timeout: Potgres DNS could not be resolved after $((MAX_RETRIES * SLEEP_INTERVAL)) seconds."
      exit 1
    fi
  done
fi

# Wait for TCP port 6432 (or 5432 if not using pgbouncer) to be open
if [ -z "$SKIP_TCP_CHECK" ]; then
  echo "Waiting for postgres TCP port 5432..."
  retries=0
  until nc -z db 5432; do
    echo "Still waiting for TCP 5432..."
    sleep "$SLEEP_INTERVAL"
    retries=$((retries + 1))
    if [ "$retries" -ge "$MAX_RETRIES" ]; then
      echo "❌ Timeout: postgres:5432 not reachable after $((MAX_RETRIES * SLEEP_INTERVAL)) seconds."
      exit 1
    fi
  done
fi

echo "✅ Postgres ready...."

echo "🚀 Launching Odoo...."
exec python3 -m odoo -w "$DB_PASSWORD" -c /etc/odoo/odoo.conf
