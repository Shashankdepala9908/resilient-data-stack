#!/bin/sh
set -e

SNAPDIR=/snapshots
KEY_FILE="${BACKUP_KEY_FILE:-/run/secrets/backup_key}"

backup_now() {
  TS=$(date +%Y%m%d-%H%M%S)
  TAR="${SNAPDIR}/dump-${TS}.tar.gz"
  ENC="${TAR}.gpg"
  HASH="${ENC}.sha512"

  echo "[archiver] Backup at $TS"
  tar -C / -czf "${TAR}" src/

  gpg --batch --yes --passphrase-file "${KEY_FILE}" --cipher-algo AES256 --symmetric "${TAR}"
  rm -f "${TAR}"

  sha512sum "${ENC}" | awk '{print $1}' > "${HASH}"

  ls -t ${SNAPDIR}/dump-*.gpg | tail -n +6 | xargs -r rm -f
  ls -t ${SNAPDIR}/dump-*.sha512 | tail -n +6 | xargs -r rm -f

  echo "[archiver] Snapshot ready: ${ENC}"
}

if [ "$1" = "once" ]; then
  backup_now
  exit 0
fi

while true; do
  backup_now
  sleep 3600
done
