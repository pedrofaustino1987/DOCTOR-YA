# ADR 0001 - Monorepo con pnpm workspaces

Fecha: 2026-12 - Estado: aceptado

## Contexto
DOCTOR YA tiene tres aplicaciones (backend NestJS, panel web React, app Flutter) y contratos de eventos compartidos. Versionar por repos separados duplicaria configuracion y atrasaria los cambios transversales (por ejemplo, un nuevo evento de escalado).

## Decision
Un unico repositorio. pnpm workspaces para TypeScript (apps/backend, apps/web-secretary, packages/*). La app Flutter vive en apps/mobile con toolchain propia y no entra en el workspace de Node. El CI filtra pipelines por rutas.

## Consecuencias
- Positivas: cambios atomicos backend-web-contratos; una sola configuracion de lint/format; CI filtrado por rutas evita builds innecesarios.
- Negativas: el repo crece rapido; requiere disciplina de CODEOWNERS y de carpetas.
