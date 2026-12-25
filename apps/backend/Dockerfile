# DOCTOR YA - backend NestJS 20 (esqueleto Fase 0)
# Multi-stage: node:20-alpine -> build -> dist minima
FROM node:20-alpine AS build
WORKDIR /app
# TODO(fase-1): pasos de build reales
# COPY pnpm-workspace.yaml package.json pnpm-lock.yaml ./
# RUN corepack enable && pnpm install --frozen-lockfile
# COPY apps/backend ./apps/backend
# COPY packages ./packages
# RUN pnpm --filter @doctor-ya/backend build

FROM node:20-alpine AS runtime
WORKDIR /app
# COPY --from=build /app/apps/backend/dist ./dist
# CMD ["node", "dist/main.js"]
