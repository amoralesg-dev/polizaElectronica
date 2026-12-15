# Sprint 10 — Carga de factura: complementos y pre-registro
Lee 00_Reglas_permanentes.md y Master Proveedores.pdf. Revisa el estado actual, reutiliza código válido y ejecuta solo este sprint.

**Objetivo verificable:** Flujo de complementos y validación con pre-registro auditable; reglas fiscales confirmadas.
**Dependencia:** S09 | **Esfuerzo humano estimado:** 62 h (no duración de AGY).

## Tareas
- Confirmar reglas de complementos y validez (12 h; Funcional).
- BPMN de recepción, corrección y validación (14 h; Workflow).
- Registro, complementos y pre-registro (16 h; Backend).
- UI de seguimiento y notificaciones (12 h; Frontend).
- Pruebas de rutas y documentos (8 h; QA).

## Instrucciones y validación específica
Completar BPMN F3: recibir OC, generar/cargar factura, decisión de complementos completos, carga de complementos faltantes, registro, validación XML, extracción, decisión factura válida y prerregistro. Confirmar las obligaciones de complementos y criterios oficiales con responsable fiscal; no inventar exigencia universal. Implementar corrección, notificaciones, evidencias, estados y retorno. Entregar F3 y pruebas de factura inválida, complementos faltantes y prerregistro válido.

## Cierre
Entregar cambios, contratos y migraciones pertinentes, pruebas positivas/negativas, resultados reales de compilación y pruebas, matriz de trazabilidad actualizada y bloqueos. Registrar en docs/ESTADO_IMPLEMENTACION.md los ID del backlog, evidencia, horas reales y bloqueos; verificar compilación y pruebas ejecutadas. No avanzar automáticamente al siguiente sprint.
