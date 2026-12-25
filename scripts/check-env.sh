#!/usr/bin/env bash
# DOCTOR YA - valida que .env tenga todas las claves antes de arrancar
set -euo pipefail

[ -f .env ] || { echo "Falta .env (copiar desde .env.example)"; exit 1; }

MISSING=0
for key in DATABASE_URL REDIS_URL S3_ENDPOINT AWS_REGION KMS_KEY_ALIAS LIVEKIT_URL LIVEKIT_API_KEY LIVEKIT_API_SECRET JWT_SECRET; do
  grep -q "^${key}=" .env || { echo "Falta ${key} en .env"; MISSING=1; }
done

[ "${MISSING}" -eq 0 ] && echo "OK: .env completo" || exit 1
