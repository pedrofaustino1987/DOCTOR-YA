# DOCTOR YA - panel web consola de secretaria/administracion (esqueleto Fase 0)
# Build Vite -> estaticos servidos tras CloudFront
FROM node:20-alpine AS build
WORKDIR /app
# TODO(fase-1): build real
# COPY . .
# RUN npm ci && npm run build

FROM nginx:alpine AS runtime
# COPY --from=build /app/dist /usr/share/nginx/html
