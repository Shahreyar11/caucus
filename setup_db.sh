#!/bin/bash
set -e

echo "=== Caucus DB Setup Script ==="
echo ""

# Step 1: Create user 'aditya' with password '12345' (ignore error if already exists)
echo "[1/4] Creating PostgreSQL user 'aditya'..."
sudo -u postgres psql -c "DO \$\$ BEGIN IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'aditya') THEN CREATE USER aditya WITH PASSWORD '12345'; END IF; END \$\$;" || \
sudo -u postgres psql -c "CREATE USER aditya WITH PASSWORD '12345';" 2>/dev/null || echo "  → User 'aditya' may already exist, continuing..."

# Step 2: Update password in case it was wrong
echo "[2/4] Setting password for 'aditya'..."
sudo -u postgres psql -c "ALTER USER aditya WITH PASSWORD '12345';"

# Step 3: Create database (ignore if already exists)
echo "[3/4] Creating database 'caucus_db'..."
sudo -u postgres psql -c "CREATE DATABASE caucus_db OWNER aditya;" 2>/dev/null || echo "  → Database 'caucus_db' may already exist, continuing..."
sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE caucus_db TO aditya;"
sudo -u postgres psql -d caucus_db -c "GRANT ALL ON SCHEMA public TO aditya;"

# Step 4: Restore the dump
echo "[4/4] Restoring database dump..."
DUMP_FILE="$(dirname "$0")/dump/caucus_db"
if [ -f "$DUMP_FILE" ]; then
  sudo -u postgres pg_restore -d caucus_db --no-owner --role=aditya -F c "$DUMP_FILE" 2>&1 | tail -5 || true
  echo "  → Dump restored!"
else
  echo "  → Dump file not found at $DUMP_FILE, skipping restore."
fi

echo ""
echo "=== Done! ==="
echo "Database URL: postgresql://aditya:12345@localhost:5432/caucus_db"
echo ""
echo "Now start the server with: cd server && npm run dev"
