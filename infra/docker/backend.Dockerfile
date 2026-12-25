# DOCTOR YA - referencia de produccion del backend (ECR + ECS Fargate, sa-east-1)
# TODO(fase-1): alinear con apps/backend/Dockerfile + logs a CloudWatch + healthchecks ALB
FROM node:20-alpine AS build
WORKDIR /app

FROM node:20-alpine AS runtime
WORKDIR /app
