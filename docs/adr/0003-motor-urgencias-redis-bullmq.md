# ADR 0003 - Motor de urgencias sobre Redis + BullMQ

Fecha: 2026-12 - Estado: aceptado

## Contexto
Las reglas R1-R6 disparan acciones con tiempos exactos (0 s, 30 s, 90 s, 150 s). Un setTimeout en memoria se pierde con un reinicio o despliegue, y una urgencia no puede perderse por un deploy.

## Decision
Cola de incidentes en Redis (Sorted Set por prioridad/antiguedad), temporizadores de escalado como delayed jobs de BullMQ (persistidos) y lock de primera aceptacion con SETNX (R4). Las reglas son handlers individuales en escalation/rules/, con tiempos configurables desde el modulo admin.

## Consecuencias
- El motor sobrevive reinicios y despliegues sin perder temporizadores.
- Los cambios de estado quedan en el timeline del incidente (auditoria).
- Requiere monitoreo de colas (CloudWatch, reintentos y DLQ).
