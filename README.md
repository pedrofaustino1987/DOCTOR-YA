# DOCTOR YA - Monorepo

Atencion medica y urgencias en tiempo real para Argentina (respuesta objetivo: menos de 60 segundos). Infraestructura objetivo: AWS sa-east-1.

## Stack
- **App movil (paciente y medico):** Flutter 3.x + Dart - un unico codigo base para iOS y Android, con notificaciones criticas nativas (APNs Critical Alerts y Android Full-Screen Intent).
- **Panel web (consola de secretaria y administracion):** React + TypeScript.
- **Backend y API:** Node.js 20 + NestJS + TypeScript; tiempo real con Socket.IO + Redis Pub/Sub; videollamadas con WebRTC (LiveKit SFU).
- **Datos:** PostgreSQL (Prisma), Redis, S3 con SSE-KMS (AES-256).
- **Infra:** Docker Compose para entorno local; ECS Fargate / RDS / ElastiCache en AWS.

## Estructura (resumen)
- `apps/backend/` - API NestJS + gateway de tiempo real + motor de urgencias (reglas R1-R6).
- `apps/mobile/` - Flutter feature-first (domain / data / presentation por feature).
- `apps/web-secretary/` - bandeja de incidentes en vivo, agenda, autorizaciones obra social/PAMI.
- `packages/contracts/` - contratos compartidos de eventos WebSocket.
- `infra/` - Dockerfiles de referencia, LiveKit y Terraform (sa-east-1).
- `docs/` - ADRs, reglas R1-R6, cumplimiento legal, roadmap, onboarding.

## Quickstart (Fase 0)
1. `./scripts/bootstrap.sh` - valida toolchains y levanta postgres/redis/minio/livekit.
2. `cp .env.example .env` y completar claves; luego `./scripts/check-env.sh`.
3. `make migrate && make seed` (datos demo: consultorio, medicos, guardias, obras sociales/PAMI).
4. Backend y panel web: implementacion pendiente en este esqueleto - ver `docs/onboarding.md`.

## Documentacion clave
- `docs/estructura-monorepo.md` - arbol completo y responsabilidad de cada carpeta.
- `docs/emergency/rules-r1-r6.md` - reglas del motor de urgencias y banderas rojas.
- `docs/compliance/argentina.md` - Leyes 25.326 y 26.529 mapeadas a componentes.
- `docs/adr/` - decisiones de arquitectura. `docs/roadmap/` - fases 0-3.

## Estado
Esqueleto de Fase 0: estructura, configuracion base y documentacion; sin implementacion de producto.
