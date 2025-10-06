#!/usr/bin/env bash
set -euo pipefail

DB_USER=$(cat env/secrets/db_user.txt)
docker exec -i dbnode psql -U "$DB_USER" -d appdb -c "INSERT INTO users (email) VALUES ('init@stack.local') ON CONFLICT DO NOTHING; SELECT * FROM users;"
echo "Now login to MinIO console and upload a file to bucket 'gallery' for testing."
