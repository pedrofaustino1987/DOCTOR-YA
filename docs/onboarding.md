# Onboarding - entorno local de punta a punta

1. Requisitos: Node 20, pnpm 9, Flutter 3.x, Docker.
2. `./scripts/bootstrap.sh` - valida toolchains y levanta postgres, redis, minio (S3 local) y livekit.
3. `cp .env.example .env` y completar claves; `./scripts/check-env.sh` para validar.
4. `make migrate` (Prisma) y `make seed` (datos demo: consultorio, medicos, guardias, obras sociales/PAMI).
5. Backend y panel web: implementacion pendiente en este esqueleto (Fase 0). Al estar listos: `docker compose --profile app up`.
6. App movil: `cd apps/mobile && flutter pub get && flutter run --flavor dev` (flavors: dev | staging | prod).
7. Referencias: docs/estructura-monorepo.md (arbol), docs/adr/ (decisiones), docs/emergency/rules-r1-r6.md (reglas).
