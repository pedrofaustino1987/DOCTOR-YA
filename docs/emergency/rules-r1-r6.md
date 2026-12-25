# Motor de urgencias - Reglas R1-R6 y banderas rojas

Fuente de verdad clinica del motor. Cualquier cambio de tiempos o criterios se valida con referentes clinicos en la Fase 0 antes de tocar codigo (los tiempos son parametros del modulo admin).

## Reglas de escalado

| Regla | Momento | Accion |
| --- | --- | --- |
| R1 | 0 s | Alerta critica simultanea a secretaria y doctor titular (notificacion que rompe el silencio). |
| R2 | 30 s | Segunda instancia: re-notificacion con indicacion visual "Segunda instancia" + SMS de respaldo. |
| R3 | 90 s | Broadcast a medicos de guardia por especialidad y distancia GPS medida desde el paciente. |
| R4 | Al primer acto | Primera aceptacion gana: lock en Redis (SETNX); el resto recibe "caso tomado" y el paciente ve quien acepto. |
| R5 | 150 s | Derivacion automatica al 107/SAME con registro del incidente e instrucciones al paciente. |
| R6 | Al cierre | Registro completo, resumen clinico, encuesta y seguimiento post-atencion. |

## Banderas rojas del triage (derivacion inmediata)
Si el triage de 2 toques detecta alguna de estas condiciones, se deriva al 107/SAME sin esperar R5:
- Perdida de movilidad (no mueve piernas/brazos)
- Perdida de sensibilidad
- Perdida de control de esfinteres
- Motivos criticos del catalogo: dolor toracico, fiebre alta, traumatismo, bloqueo muscular agudo

## Invariantes
1. La urgencia nunca consulta la cobertura (obra social/prepaga/PAMI): la verificacion ocurre despues de la atencion.
2. Todo cambio de estado se escribe en el timeline del incidente (auditoria).
3. Ventana objetivo total: primera respuesta en menos de 60 s (R1 -> aceptacion) en el 95 % de los casos.
