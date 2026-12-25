# DOCTOR YA - comandos del monorepo (Fase 0)
.PHONY: up down migrate seed test lint

up: ## Levanta el stack local completo (postgres, redis, minio, livekit)
	docker compose up -d

down: ## Detiene el stack local
	docker compose down

migrate: ## Aplica migraciones de PostgreSQL (Prisma)
	cd apps/backend && npx prisma migrate dev

seed: ## Carga datos de demostracion (consultorio, medicos, guardias, obras sociales/PAMI)
	TODO: node scripts/seed-demo.ts

test: ## Corre los tests del backend
	cd apps/backend && npm test

lint: ## Lint de los workspaces TypeScript
	pnpm -r lint
