# Resilient Data Stack

This project demonstrates a secure and resilient persistence layer for a photo-sharing application.  
It includes:

- **Object storage** using MinIO with bucket versioning and lifecycle cleanup.
- **Relational database** PostgreSQL 16 with persistent volumes.
- **Automated encrypted backups** (AES-256, GPG) stored in `snapshots/` with SHA512 integrity hashes.
- **Disaster recovery test** with measured Recovery Time Objective (RTO) and defined Recovery Point Objective (RPO).
- **Secrets management** with files under `env/secrets/` (excluded from Git).

---

## Quick Start

```bash
bash env/secrets/gen.sh
docker compose up -d
docker compose ps
```

Open http://localhost:9001 for MinIO Console (credentials in `env/secrets/`).  
Postgres runs as `dbnode` (database: `appdb`).

---

## Backups

Backups run hourly with rotation (only 5 most recent kept).  
Encrypted archives appear in `snapshots/*.gpg` with `*.sha512` checksum.

Manual backup:
```bash
docker compose run --rm archiver sh -c "sh /run-backup.sh once"
```

---

## Recovery

```bash
bash jobs/recover-test.sh
```
Stops services, restores from latest encrypted snapshot, restarts containers, prints RTO, and verifies integrity.  
RPO is ~1 hour (based on backup frequency).

---

## Security Notes

- All secrets live in `env/secrets/`, mounted into containers via Docker secrets.
- Backups are AES-256 encrypted and validated with SHA512 hashes.
- Buckets are versioned and apply a lifecycle policy that prunes after 14 days.

---
