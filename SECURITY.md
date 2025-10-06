# Security Guidelines

- Never commit secrets stored in `env/secrets/`.
- Generate strong credentials via `env/secrets/gen.sh`.
- Ensure backups are encrypted with AES-256 symmetric encryption using GPG.
- Validate backups with SHA512 hashes before use.
- Rotate secrets periodically and enforce least privilege for all access.
- Remember that data persistence without encryption can expose sensitive information.
