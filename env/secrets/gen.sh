#!/usr/bin/env bash
set -euo pipefail

mkdir -p env/secrets

echo "dbmaster" > env/secrets/db_user.txt
echo "minio_admin" > env/secrets/minio_user.txt

head -c 32 /dev/urandom | base64 > env/secrets/db_password.txt
head -c 32 /dev/urandom | base64 > env/secrets/minio_password.txt
head -c 48 /dev/urandom | base64 > env/secrets/backup_key.txt

chmod 600 env/secrets/* || true
echo "Secrets generated in env/secrets/"
