# ADR 0004 - Videollamadas con LiveKit (SFU)

Fecha: 2026-12 - Estado: aceptado

## Contexto
La primera respuesta en urgencias puede ser una videollamada; el objetivo de arranque es menos de 5 s desde la aceptacion. Un mesh P2P no escala con mas de 2 participantes (paciente + medico + familiar/cuidador).

## Decision
LiveKit como SFU: servidor self-hosted en ECS (config en infra/livekit/livekit.yaml) con opcion de LiveKit Cloud a futuro. Tokens por sala emitidos por el modulo videocall; pre-warm de conexion en la app.

## Consecuencias
- Escala a salas de 3+ participantes con latencia estable.
- Un servicio mas que operar (puertos UDP/TCP, TURN en produccion).
