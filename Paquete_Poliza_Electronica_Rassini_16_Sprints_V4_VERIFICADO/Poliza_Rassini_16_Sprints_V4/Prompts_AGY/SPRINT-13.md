# Sprint 13 — Registro QAD y exportación
Lee 00_Reglas_permanentes.md y Master Proveedores.pdf. Revisa el estado actual, reutiliza código válido y ejecuta solo este sprint.

**Objetivo verificable:** Registro QAD vía mecanismo autorizado, conciliación de respuesta y exportación para pagos en QA.
**Dependencia:** S12 | **Esfuerzo humano estimado:** 62 h (no duración de AGY).

## Tareas
- Confirmar contrato Qxtend/QAD y ambiente (12 h; Integración).
- Adaptador de registro y mapeo (18 h; Backend).
- Idempotencia, reintentos y reconciliación (12 h; Backend).
- Exportación y evidencia de registro (12 h; Backend / UI).
- Pruebas de contrato y fallas (8 h; QA).

## Instrucciones y validación específica
Implementar registro QAD mediante Qxtend u otro mecanismo corporativo confirmado, exclusivamente conforme al contrato autorizado y ambientes de prueba. Mapear campos y referencias; persistir request/resultado mínimo auditado, idempotencia y reconciliación ante timeout. Exportar registros de pagos según formato autorizado. Estado registrado solo tras confirmación real; mock identificado, sin escrituras productivas. Entregar pruebas de contrato, error y exportación.

## Cierre
Entregar cambios, contratos y migraciones pertinentes, pruebas positivas/negativas, resultados reales de compilación y pruebas, matriz de trazabilidad actualizada y bloqueos. Registrar en docs/ESTADO_IMPLEMENTACION.md los ID del backlog, evidencia, horas reales y bloqueos; verificar compilación y pruebas ejecutadas. No avanzar automáticamente al siguiente sprint.
