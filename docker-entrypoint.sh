#!/bin/sh
set -e

# Fly.io deployment entrypoint
# On first run (empty /app/data volume), copy seed data from /app/seed_data
# This preserves uploaded documents, SQLite DB, and review audit across restarts.

SEED_DIR="/app/seed_data"
DATA_DIR="/app/data"

echo "=== ClaimPilot Entrypoint ==="
echo "Seed dir: $SEED_DIR"
echo "Data dir: $DATA_DIR"

# Check if volume is empty (no insurance.sqlite3 means first run)
if [ ! -f "$DATA_DIR/insurance.sqlite3" ]; then
    echo "First run detected: initializing data volume from seed..."

    # Ensure data directory exists
    mkdir -p "$DATA_DIR"

    # Copy seed data (SQLite DBs, claim folders, curated policies, user folders)
    cp -r "$SEED_DIR/"* "$DATA_DIR/"

    # Ensure uploads directories exist for new member uploads
    find "$DATA_DIR/external/curated/users" -mindepth 1 -maxdepth 1 -type d | while read user_dir; do
        mkdir -p "$user_dir/uploads"
    done

    # Ensure claim upload directories exist
    find "$DATA_DIR/claims" -mindepth 1 -maxdepth 1 -type d | while read claim_dir; do
        mkdir -p "$claim_dir/uploads"
    done

    echo "Seed data copied successfully."
else
    echo "Existing data volume found. Skipping seed initialization."
    # Ensure upload directories exist even on existing volumes
    find "$DATA_DIR/external/curated/users" -mindepth 1 -maxdepth 1 -type d | while read user_dir; do
        mkdir -p "$user_dir/uploads"
    done
    find "$DATA_DIR/claims" -mindepth 1 -maxdepth 1 -type d | while read claim_dir; do
        mkdir -p "$claim_dir/uploads"
    done
fi

echo "=== Starting application ==="
exec "$@"