#!/usr/bin/env bash
set -euo pipefail

echo "=== Recovery Test ==="
start=$(date +%s.%N)

latest=$(ls -t snapshots/dump-*.gpg 2>/dev/null | head -1 || true)
if [[ -z "$latest" ]]; then
  echo "No backup found, making one..."
  docker compose run --rm archiver sh -c "sh /run-backup.sh once"
  latest=$(ls -t snapshots/dump-*.gpg | head -1)
fi
echo "Using: $latest"

docker compose down

tmpdir=$(mktemp -d)
gpg --decrypt --batch --yes --passphrase-file env/secrets/backup_key.txt "$latest" | tar xzf - -C "$tmpdir"

docker run --rm -v pg_vol:/restore -v "$tmpdir/src/db":/from alpine sh -c "rm -rf /restore/* && cp -a /from/* /restore/"
docker run --rm -v minio_vol:/restore -v "$tmpdir/src/minio":/from alpine sh -c "rm -rf /restore/* && cp -a /from/* /restore/"

rm -rf "$tmpdir"

docker compose up -d

sleep 5
for i in {1..60}; do
  if docker compose ps | grep -q "healthy"; then
    break
  fi
  sleep 2
done

end=$(date +%s.%N)
python3 - <<PY
start=${start}
end=${end}
print(f"RTO (seconds): {end-start:.2f}")
PY

echo "RPO: 1 hour (based on backup schedule)"

DB_USER=$(cat env/secrets/db_user.txt)
docker exec dbnode psql -U "$DB_USER" -d appdb -c "SELECT COUNT(*) FROM users;"
