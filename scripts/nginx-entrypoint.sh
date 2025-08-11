#!/bin/sh

MAX_RETRIES=30
SLEEP_INTERVAL=3
ODOO_HOST=odoo
ODOO_PORT=8069
ODOO_HEALTH_URL="http://$ODOO_HOST:$ODOO_PORT/web/login"


retries=0
until curl -sfL "$ODOO_HEALTH_URL" > /dev/null; do
  echo "⏳ Still waiting for Odoo ($retries/$MAX_RETRIES)..."
  sleep "$SLEEP_INTERVAL"
  retries=$((retries + 1))
  if [ "$retries" -ge "$MAX_RETRIES" ]; then
    echo "❌ Timeout: Odoo has not started after $((MAX_RETRIES * SLEEP_INTERVAL)) seconds."
    exit 1
  fi
done

echo "✅ Odoo is up. Launching NGINX..."
exec nginx -g 'daemon off;'                                    

