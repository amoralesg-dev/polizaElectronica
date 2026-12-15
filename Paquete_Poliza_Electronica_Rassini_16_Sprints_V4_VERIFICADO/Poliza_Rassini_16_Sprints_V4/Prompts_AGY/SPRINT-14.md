# Sprint 14 — Continuidad de pagos y cierre de flujos
Lee 00_Reglas_permanentes.md y Master Proveedores.pdf. Revisa el estado actual, reutiliza código válido y ejecuta solo este sprint.

**Objetivo verificable:** Carga y selección de pago, exportación, clasificación CxP y envío a Integrity validados con responsables.
**Dependencia:** S13 | **Esfuerzo humano estimado:** 62 h (no duración de AGY).

## Tareas
- Confirmar contratos del Portal CxP e Integrity (12 h; Integración).
- Integración autorizada de registros y selección (16 h; Integración).
- Exportación y trazabilidad hasta Integrity (14 h; Backend).
- Seguimiento end-to-end y métricas (10 h; Frontend / DevOps).
- Pruebas de continuidad y conciliación (10 h; QA).

## Instrucciones y validación específica
Cubrir último tramo F4: carga de registros para pago, selección de pago, exportación de selección, clasificación en Portal CxP y envío a Integrity. Reutilizar ms-pagos y sus interfaces existentes sin modificar proyectos de referencia. Confirmar responsables, formato, identificadores, estados y mecanismo de transferencia. Enlazar evidencias de cada paso, detectar duplicados y reconciliar resultados. No realizar pago real. Cierre F4 en QA sujeto a interfaces autorizadas.

## Cierre
Entregar cambios, contratos y migraciones pertinentes, pruebas positivas/negativas, resultados reales de compilación y pruebas, matriz de trazabilidad actualizada y bloqueos. Registrar en docs/ESTADO_IMPLEMENTACION.md los ID del backlog, evidencia, horas reales y bloqueos; verificar compilación y pruebas ejecutadas. No avanzar automáticamente al siguiente sprint.
