# Cumplimiento - Argentina (Leyes 25.326 y 26.529)

## Ley 25.326 - Proteccion de Datos Personales
Los datos de salud son datos sensibles. Requisitos que la plataforma debe cumplir:
- Cifrado de historias clinicas y adjuntos (envelope KMS + S3 SSE-KMS) - modulo medical-records.
- Trazabilidad inmutable de accesos (quien, cuando, con que proposito) - modulo audit + bucket con Object Lock.
- Derechos del titular: acceso, rectificacion y eliminacion donde corresponda - modulos users/patients.

## Ley 26.529 - Derechos del Paciente
- Historia clinica unica e integrada, disponible para el paciente - modulo medical-records.
- Consentimiento informado valido: escrito, fechado y revocable - modulo consent (versionado + revocacion).
- Accesibilidad del paciente a su informacion - modo accesible y perfil de dependiente.

## Mapa requisito -> componente
| Requisito legal | Componente tecnico |
| --- | --- |
| Consentimiento explicito y revocable | apps/backend/src/modules/consent + feature consent (mobile) |
| Auditoria de accesos a historia clinica | src/common/interceptors/audit.interceptor.ts + modules/audit |
| Cifrado de datos de salud | modules/medical-records + infra/terraform/modules/kms + s3-kms |
| RBAC (paciente/medico/secretaria/admin) | src/common/guards/roles.guard.ts + modules/users |
