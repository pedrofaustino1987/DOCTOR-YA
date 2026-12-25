# DOCTOR YA — Estructura del Monorepo (Fase 0 / Fase 1)

> Documento de arquitectura. Roles: Arquitectura de Soluciones Móviles. Versión 1.0 · Diciembre 2026.
> Base: DOCTOR YA — Propuesta de Arquitectura de Software y Requisitos v1.2.

## Decisiones estructurales (resumen)

1. **Monorepo con pnpm workspaces** para todo lo TypeScript (`apps/backend`, `apps/web-secretary`, `packages/*`). La app Flutter vive en el mismo repo pero con su propia toolchain (no entra en el workspace de Node); el CI filtra pipelines por rutas (`apps/mobile/**`, `apps/backend/**`, `apps/web-secretary/**`).
2. **Flutter feature-first con Clean Architecture por feature**: `domain/` (entidades + usecases), `data/` (datasources + repos), `presentation/` (screens + controllers). El motor de urgencias es la feature más expandida.
3. **NestJS modular por dominio** + un gateway de tiempo real separado (`src/realtime/`) que no se mezcla con los módulos REST. Reglas R1–R6 como handlers individuales, testeables en aislamiento.
4. **Motor de urgencias sin estado en memoria**: cola de incidentes en Redis, temporizadores persistidos en BullMQ (sobreviven reinicios) y lock `SETNX` para la primera aceptación (R4).
5. **Cifrado envelope con AWS KMS**: cada historia clínica tiene su data key; adjuntos en S3 con SSE-KMS (AES-256) y URLs firmadas de vida corta.
6. **Auditoría inmutable** (Ley 25.326): interceptor + tabla append-only + bucket S3 con Object Lock (WORM).
7. **Contratos WS compartidos** (`packages/contracts`): backend y panel web nunca divergen en nombres de eventos.
8. **Entorno local completo con docker-compose**: PostgreSQL, Redis, MinIO (S3 local), LiveKit — se prueba videollamada, adjuntos y urgencias sin AWS.

---

## 1. Árbol raíz

```text
doctor-ya/
├── .github/
│   └── workflows/
│       ├── ci.yml                          # lint + test + build, filtrado por rutas (backend / web / mobile)
│       ├── deploy-dev.yml                  # terraform plan/apply + push de imágenes a ECR (sa-east-1)
│       └── mobile-build.yml                # build Flutter por flavor (dev|staging|prod) + distribución interna
├── apps/
│   ├── backend/                            # API NestJS 20 + gateway de tiempo real  (detalle en §2)
│   ├── mobile/                             # App Flutter 3.x paciente/médico          (detalle en §3)
│   └── web-secretary/                      # Panel React + TS consola secretaria/admin (detalle en §4)
├── packages/
│   ├── contracts/                          # Contratos compartidos de eventos WS y enums (detalle en §5)
│   └── config/                             # tsconfig / eslint / prettier base compartidos
├── infra/                                  # Infraestructura como código AWS sa-east-1 (detalle en §6)
├── docs/                                   # Documentación viva del proyecto (detalle en §7)
├── scripts/
│   ├── bootstrap.sh                        # Instala toolchains (node 20, pnpm, flutter) y levanta el stack local
│   ├── check-env.sh                        # Valida que .env local tenga todas las claves antes de arrancar
│   └── seed-demo.ts                        # Datos de demostración: consultorio, médicos, guardias, obras sociales
├── .env.example                            # Variables mínimas: DB, Redis, KMS alias, APNs/FCM, LiveKit
├── docker-compose.yml                      # Stack local: postgres, redis, minio (S3), livekit, backend, web
├── Makefile                                # make up | down | migrate | seed | test | lint
├── pnpm-workspace.yaml                     # Workspaces TS: apps/backend, apps/web-secretary, packages/*
├── package.json                            # Scripts raíz del monorepo TypeScript
├── tsconfig.base.json                      # TS strict compartido + paths a packages/contracts
└── README.md                               # Onboarding: levantar todo el entorno en menos de 15 minutos
```

## 2. Backend — NestJS 20 (API + tiempo real)

```text
apps/backend/
├── Dockerfile                              # Multi-stage: node:20-alpine → build → dist mínima
├── nest-cli.json
├── package.json
├── tsconfig.json
├── .env.example
├── prisma/
│   ├── schema.prisma                       # Modelo: users, consultorios, professionals, incidents,
│   │                                       #   appointments, medical_records, consents, audit_log, coverages
│   └── migrations/                         # Migraciones versionadas de PostgreSQL
├── src/
│   ├── main.ts                             # Bootstrap: Helmet, CORS, global pipes, shutdown hooks
│   ├── app.module.ts                       # Módulo raíz: importa los 16 módulos de dominio + realtime
│   ├── config/
│   │   ├── env.validation.ts               # Validación con joi: falla el arranque si falta KMS/Redis/APNs
│   │   └── aws.config.ts                   # Región sa-east-1 + endpoints locales (MinIO) para dev
│   ├── common/
│   │   ├── guards/
│   │   │   ├── jwt-auth.guard.ts           # Autenticación por token en toda la superficie REST/WS
│   │   │   └── roles.guard.ts              # RBAC: paciente | médico | secretaria | admin
│   │   ├── interceptors/
│   │   │   └── audit.interceptor.ts        # Registra quién abre qué historia clínica y con qué propósito
│   │   ├── filters/
│   │   │   └── all-exceptions.filter.ts    # Nunca filtra datos de salud en los mensajes de error
│   │   └── decorators/
│   │       └── roles.decorator.ts          # @Roles('secretaria'), @AuditPurpose('consulta_turnos')
│   ├── realtime/
│   │   ├── realtime.module.ts
│   │   ├── realtime.gateway.ts             # Gateway Socket.IO: salas por rol/consultorio/incidente; JWT en handshake
│   │   ├── presence.service.ts             # Conexiones vivas: secretarias en turno y médicos de guardia (entrada de R1/R3)
│   │   └── redis-io.adapter.ts             # Adapter Redis Pub/Sub para escalar el gateway horizontalmente
│   └── modules/
│       ├── auth/                           # OAuth 2.0 (Google/Apple), JWT access+refresh, revocación de sesión
│       ├── users/                          # Identidad y RBAC: altas, estados, relaciones paciente↔dependiente
│       ├── consent/                        # Consentimiento informado versionado y revocable (Ley 26.529)
│       ├── audit/                          # Log inmutable de accesos a historias clínicas (Ley 25.326)
│       ├── coverage/                       # Catálogo de obras sociales / prepagas / PAMI: coberturas y topes
│       ├── patients/                       # Perfil del paciente, cobertura declarada, modo accesible, perfil de dependiente
│       ├── professionals/                  # Médicos: verificación de matrícula previa al alta, credenciales, coberturas aceptadas
│       ├── consultorios/                   # Consultorio: secretarias vinculadas, horarios de guardia, ocupación en vivo
│       ├── search/                         # Buscador avanzado: especialidad + cobertura + GPS + arancel + disponibilidad real
│       ├── appointments/                   # Turnos: reserva/cancelación/reprogramación + lista de espera automática
│       ├── medical-records/                # Historia clínica cifrada (envelope KMS), adjuntos S3 SSE-KMS, compartido con autorización
│       ├── emergency/                      # ★ Motor de urgencias — detalle inmediatamente abajo
│       ├── chat/                           # Mensajería 1:1 y grupal; estados enviado|entregado|leído; adjuntos con URLs firmadas
│       ├── videocall/                      # Salas LiveKit: emisión de tokens por sala, webhook de eventos de sala
│       ├── notifications/                  # APNs Critical Alerts (iOS), FCM Full-Screen Intent (Android), SMS de respaldo (R2/R3)
│       └── admin/                          # Backoffice: métricas, altas de consultorios, parámetros de reglas R1–R6
├── test/
│   └── emergency.e2e-spec.ts               # E2E del flujo SOS completo contra Redis/Postgres de prueba
└── .dockerignore
```

### 2.1 Motor de urgencias (core del producto)

```text
apps/backend/src/modules/emergency/
├── emergency.module.ts                     # Cablea controller + servicios + BullMQ + Redis
├── emergency.controller.ts                 # REST: POST /incidents (SOS), POST /triage, POST /accept, POST /cancel
├── domain/
│   ├── incident.entity.ts                  # Incidente: motivo, GPS, ficha, estado, timeline de escalado
│   ├── triage-answer.entity.ts             # Respuestas del triage de 2 toques
│   └── red-flag.ts                         # Catálogo tipado de banderas rojas
├── triage/
│   ├── triage-catalog.ts                   # Motivos predefinidos: dolor torácico, fiebre alta, traumatismo, bloqueo muscular…
│   ├── triage.service.ts                   # Preguntas de dos toques (movilidad, sensibilidad, esfínteres) y scoring
│   └── red-flags.service.ts                # ★ Bandera roja → derivación 107/SAME inmediata, sin esperar R5
├── queue/
│   ├── incident-queue.service.ts           # Cola de incidentes en Redis (Sorted Set por prioridad y antigüedad)
│   └── claim-lock.service.ts               # Lock SETNX de Redis: mecanismo de la regla R4
├── escalation/
│   ├── escalation-scheduler.service.ts     # Temporizadores persistidos (BullMQ delayed jobs) — sobreviven reinicios
│   └── rules/
│       ├── r1-alerta-simultanea.ts         # 0 s   → alerta crítica a secretaria + doctor titular (rompe el silencio)
│       ├── r2-escalamiento.ts              # 30 s  → segunda instancia con indicación visual "Segunda instancia" + SMS
│       ├── r3-broadcast-guardias.ts        # 90 s  → broadcast a médicos de guardia por especialidad y distancia GPS
│       ├── r4-bloqueo-aceptacion.ts        # Primera aceptación gana: lock + "caso tomado" al resto + confirmación al paciente
│       ├── r5-derivacion-emergencia.ts     # 150 s → derivación automática al 107/SAME, registro e instrucciones al paciente
│       └── r6-cierre-registro.ts           # Cierre: resumen clínico, encuesta, seguimiento post-atención
├── derivation/
│   └── derivation-107.service.ts           # Derivación al 107/SAME (por R5 o por bandera roja) + registro del incidente
├── incidents.repository.ts                 # Persistencia + timeline de escalado (insumo de la auditoría)
└── events/
    └── incident.events.ts                  # Emisión vía gateway: incident:new|escalated|accepted|derived|closed
```

## 3. App móvil — Flutter 3.x (feature-first + Clean Architecture)

```text
apps/mobile/
├── pubspec.yaml
├── analysis_options.yaml
├── l10n.yaml                               # Localización es-AR
├── android/app/src/main/
│   ├── AndroidManifest.xml                 # USE_FULL_SCREEN_INTENT + canal MAX_IMPORTANCE con sonido propio de urgencias
│   └── res/                                # Íconos y sonido de alerta crítica
├── ios/Runner/
│   ├── Runner.entitlements                 # aps-environment + critical-alerts (⚠️ requiere aprobación especial de Apple)
│   └── Info.plist                          # Permisos: ubicación "siempre" (R3), cámara/micrófono, notificaciones
├── assets/                                 # Íconos, ilustraciones, sonido SOS
└── lib/
    ├── main.dart                           # Entrada por flavor (dev|staging|prod)
    ├── bootstrap.dart                      # Init: DI, Crashlytics, notificaciones, socket, feature flags
    ├── app/
    │   ├── router/                         # go_router: árbol de rutas por rol (paciente | médico | dependiente)
    │   ├── theme/                          # Design tokens + modo accesible (texto grande, contraste alto)
    │   └── di/                             # get_it + injectable: registro de usecases y datasources
    ├── core/
    │   ├── api/                            # Dio: interceptores de auth, retry y timeouts agresivos para SOS
    │   ├── notifications/
    │   │   ├── critical_alerts_service.dart      # iOS: Critical Alert audible aunque el teléfono esté en silencio
    │   │   └── full_screen_intent_service.dart   # Android: Full-Screen Intent que enciende la pantalla ante un incidente
    │   ├── realtime/
    │   │   └── socket.service.ts           # socket_io_client con reconexión exponencial y resuscripción a incidentes
    │   ├── auth/                           # Sesión + tokens en flutter_secure_storage + biometría local
    │   ├── geo/                            # GPS de alta precisión para el broadcast por cercanía (R3)
    │   ├── crypto/                         # Cifrado local de la caché de historia clínica
    │   ├── accessibility/                  # Escalado tipográfico, targets de toque grandes, navegación simple
    │   └── config/                         # Flavors y feature flags
    └── features/                           # Patrón por feature: domain/ · data/ · presentation/
        ├── auth/
        ├── consent/                        # Firma electrónica fechada y revocación del consentimiento
        ├── patient_search/                 # Filtros: especialidad, obra social/PAMI, cercanía GPS, arancel
        ├── appointments/                   # Agenda del paciente + lista de espera que ocupa cancelaciones
        ├── medical_history/                # Historial cifrado, adjuntos, compartir con autorización
        ├── emergency/                      # ★ Flujo SOS completo — detalle inmediatamente abajo
        ├── dependent_profile/              # Cuenta familiar: cuidador opera en nombre del adulto mayor (PAMI, §3.3)
        ├── chat/                           # Mensajería con estados de entrega
        ├── videocall/                      # Sala LiveKit con pre-warm de conexión (<5 s)
        ├── doctor_dashboard/               # Vista médico: guardias, panel en vivo, aceptar incidente
        └── settings/
```

### 3.1 Feature de urgencias (expandida)

```text
apps/mobile/lib/features/emergency/
├── domain/
│   ├── entities/                           # Incident, TriageQuestion, RedFlag, EscalationStep
│   └── usecases/                           # trigger_sos, answer_triage, watch_incident, derive_to_107
├── data/
│   ├── incident_api.dart                   # POST /incidents: motivo + GPS + ficha básica (payload mínimo)
│   └── incident_socket.dart                # Suscripción a incident:escalated|accepted|derived
└── presentation/
    ├── sos_screen.dart                     # Botón siempre visible; motivo por lista rápida (<10 s en completar)
    ├── triage_screen.dart                  # 2 toques: ¿mueve piernas/brazos? ¿sensibilidad? ¿esfínteres?
    ├── red_flag_screen.dart                # Bandera roja: derivación al 107/SAME en un toque + llamada directa
    ├── safety_instructions_screen.dart     # "No mover a la persona, no dar alimentos ni medicamentos" (caso real §6.2)
    └── incident_status_screen.dart         # Timeline en vivo R1→R6 con countdown y nombre del aceptante
```

## 4. Panel web — React + TypeScript (consola secretaria / admin)

```text
apps/web-secretary/
├── package.json
├── vite.config.ts
├── tsconfig.json
├── Dockerfile                              # Build Vite → estáticos servidos tras CloudFront
├── index.html
├── e2e/                                    # Playwright: bandeja de incidentes en vivo y aceptación de caso
└── src/
    ├── main.tsx
    ├── App.tsx
    ├── api/                                # Cliente HTTP + react-query (agenda, fichas, incidentes)
    ├── realtime/
    │   ├── socket.ts                       # socket_io_client autenticado con rol secretaria|admin
    │   └── useIncidentFeed.ts              # Bandeja en vivo: incident:new | escalated | accepted | derived
    ├── auth/                               # OAuth 2.0 + guardas de ruta por rol
    ├── stores/                             # Zustand: incidentes activos y ocupación del consultorio
    ├── components/ui/                      # Design system mínimo: tablas, badges, countdowns, sonidos de alerta
    ├── features/
    │   ├── incident_inbox/                 # ★ Bandeja de urgencias en vivo: aceptar / derivar / ficha del paciente
    │   ├── incident_timers/                # Countdown visual R1–R6 + alerta sonora al cruzar 90 s (R3)
    │   ├── agenda/                         # Ocupación real del doctor, turnos del día, lista de espera
    │   ├── authorizations/                 # Autorizaciones obra social/PAMI como tareas con estado y vencimiento (§3.3)
    │   ├── patients/                       # Ficha e historia clínica (cada apertura queda auditada)
    │   ├── professionals/                  # Alta de médicos con verificación de matrícula previa
    │   ├── chat/                           # Chat con paciente y consultorio, estados de entrega
    │   └── settings/                       # Horarios de guardia y preferencias de contacto telefónico
    ├── theme/
    └── utils/
```

## 5. Paquetes compartidos TypeScript

```text
packages/
├── contracts/                              # Única fuente de verdad de los eventos de tiempo real
│   ├── package.json
│   └── src/
│       ├── realtime.envelope.ts            # Envoltura común: { type, incidentId, ts, payload }
│       ├── emergency.events.ts             # incident:new|escalated|accepted|derived|closed
│       ├── chat.events.ts                  # message:sent|delivered|read, typing
│       ├── delivery-status.ts              # Enum enviado|entregado|leído
│       └── index.ts
└── config/
    ├── eslint-config/                      # Reglas compartidas (strict, imports ordenados)
    └── tsconfig/                           # Base TS strict para backend y web
```

## 6. Infraestructura — Docker local + AWS sa-east-1

```text
infra/
├── docker/
│   ├── backend.Dockerfile                  # Referencia del build de producción del backend
│   └── web.Dockerfile                      # Referencia del build del panel web
├── livekit/
│   └── livekit.yaml                        # Config del SFU: puertos UDP/TCP, TURN, límites por sala
├── terraform/
│   ├── envs/
│   │   ├── dev/                            # Fase 0/1: ambiente de desarrollo y pruebas con el consultorio piloto
│   │   └── prod/                           # Producción sa-east-1
│   └── modules/
│       ├── network/                        # VPC, subnets multi-AZ, security groups mínimos
│       ├── rds-postgres/                   # PostgreSQL Multi-AZ cifrado en reposo con KMS
│       ├── elasticache-redis/              # Redis: cola de incidentes, Pub/Sub del gateway, locks R4
│       ├── ecs-fargate/                    # API + gateway de tiempo real, autoscaling por conexiones activas
│       ├── s3-kms/                         # Adjuntos (SSE-KMS AES-256) + bucket de auditoría con Object Lock (WORM)
│       ├── kms/                            # Claves y alias por ambiente (data keys de historias clínicas)
│       ├── alb-cloudfront/                 # Entrada TLS, WAF básico, upgrade de WebSocket en ALB
│       └── observability/                  # CloudWatch: latencia SOS p95, conexiones vivas, colas con reintentos
└── ci/                                     # Scripts auxiliares de pipelines (plan-summary, drift-check)
```

## 7. Documentación viva

```text
docs/
├── adr/                                    # Decisiones de arquitectura (formato ADR)
│   ├── 0001-monorepo-pnpm.md               # Por qué monorepo y cómo convive Flutter con pnpm
│   ├── 0002-flutter-features-clean.md      # Feature-first + Clean Architecture en la app
│   ├── 0003-motor-urgencias-redis-bullmq.md# Timers persistidos vs setTimeout en memoria
│   ├── 0004-livekit-sfu.md                 # Elección de LiveKit y topología SFU
│   └── 0005-cifrado-envelope-kms.md        # Envelope encryption para historias clínicas y adjuntos
├── emergency/
│   └── rules-r1-r6.md                      # Spec operativa de R1–R6 + banderas rojas del triage (fuente de verdad clínica)
├── compliance/
│   └── argentina.md                        # Mapa Ley 25.326 y Ley 26.529 → requisitos técnicos verificables
├── api/
│   └── openapi.yaml                        # Contrato REST generado desde los controllers (Swagger)
├── roadmap/
│   ├── fase-0-discovery.md                 # Validación clínica de reglas y banderas rojas con referentes
│   ├── fase-1-mvp.md                       # MVP de consultas
│   ├── fase-2-urgencias.md                 # Endurecimiento del motor de urgencias
│   └── fase-3-escala.md                    # Escala nacional
└── onboarding.md                           # Cómo montar el entorno local de punta a punta
```

---

## Notas de verificación

- Cada carpeta `domain/ data/ presentation/` de Flutter y cada módulo NestJS queda listo para asignarse a un owner en la Fase 1.
- Los tiempos de las reglas (0 s / 30 s / 90 s / 150 s) y la derivación por bandera roja quedan centralizados en `escalation/rules/` + `red-flags.service.ts`, para que el equipo clínico los valide sin tocar código de plataforma.
- La auditoría (interceptor + append-only + Object Lock) y el consentimiento revocable son requisitos de bloqueo del MVP según el capítulo 7 del documento base.
