# ADR 0002 - Flutter feature-first + Clean Architecture

Fecha: 2026-12 - Estado: aceptado

## Contexto
La app atiende dos roles (paciente, medico) mas el perfil de dependiente, con una feature critica (urgencias) y varias de soporte (agenda, chat, historia clinica).

## Decision
Organizacion feature-first en lib/features/<feature> con capas domain/ (entidades + usecases), data/ (datasources + repos) y presentation/ (screens + controladores). La infraestructura transversal vive en lib/core (api, realtime, notificaciones criticas, geo, accesibilidad).

## Consecuencias
- Las features se asignan a un owner por carpeta y se testean en aislamiento.
- El flujo SOS queda concentrado en una sola feature, facil de auditar clinicamente.
- Coste: mas carpetas y boilerplate de DI (get_it + injectable).
