#!/usr/bin/env bash
# DOCTOR YA - bootstrap del entorno local: valida toolchains y levanta el stack base
set -euo pipefail

command -v node >/dev/null || { echo "Falta Node 20 (instalar: https://nodejs.org)"; exit 1; }
command -v docker >/dev/null || { echo "Falta Docker (instalar: https://docs.docker.com)"; exit 1; }
command -v pnpm >/dev/null || npm install -g pnpm@9
command -v flutter >/dev/null || echo "Aviso: Flutter no detectado (ver docs/onboarding.md)"

echo "[1/3] Instalando dependencias de los workspaces TypeScript..."
pnpm install

echo "[2/3] Levantando stack local: postgres, redis, minio (S3), livekit (SFU)..."
docker compose up -d postgres redis minio livekit

echo "[3/3] Listo. Siguiente paso: cp .env.example .env && ./scripts/check-env.sh && make migrate && make seed"
