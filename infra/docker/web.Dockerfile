# DOCTOR YA - referencia de produccion del panel web (build Vite -> CloudFront)
# TODO(fase-1): alinear con apps/web-secretary/Dockerfile
FROM node:20-alpine AS build
WORKDIR /app

FROM nginx:alpine AS runtime
