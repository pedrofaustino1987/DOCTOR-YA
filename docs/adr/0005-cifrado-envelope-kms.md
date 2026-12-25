# ADR 0005 - Cifrado envelope con AWS KMS para historias clinicas

Fecha: 2026-12 - Estado: aceptado

## Contexto
Las historias clinicas y sus adjuntos son datos de salud sensibles (Ley 25.326). Se exige cifrado AES-256 y trazabilidad de accesos.

## Decision
Envelope encryption: cada historia clinica tiene una data key propia cifrada con una clave KMS (alias por ambiente). Adjuntos en S3 con SSE-KMS y URLs firmadas de vida corta. Los accesos quedan en la tabla append-only de auditoria y en el bucket con Object Lock (WORM).

## Consecuencias
- Rotacion de claves sin re-cifrar todo (solo data keys).
- La cache local de la app se cifra tambien (lib/core/crypto).
- Un KMS por ambiente y coste por operacion de cifrado.
