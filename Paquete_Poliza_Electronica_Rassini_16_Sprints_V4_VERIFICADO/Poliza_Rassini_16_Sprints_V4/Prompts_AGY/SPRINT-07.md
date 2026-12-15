# Sprint 07 — Generación de OC: proveedor y alta
Lee 00_Reglas_permanentes.md y Master Proveedores.pdf. Revisa el estado actual, reutiliza código válido y ejecuta solo este sprint.

**Objetivo verificable:** Consulta de proveedor, expediente de alta y ruta aprobada/rechazada verificadas en DEV.
**Dependencia:** S06 | **Esfuerzo humano estimado:** 60 h (no duración de AGY).

## Tareas
- Validar contrato Graphite y responsable de OC (12 h; Integración).
- Recepción de justificación y consulta proveedor (12 h; Backend).
- Solicitud de alta, adjuntos y seguimiento (14 h; Backend / UI).
- BPMN alta, rechazo y retorno a evaluación (12 h; Workflow).
- Pruebas de permisos y contrato (10 h; QA).

## Instrucciones y validación específica
Implementar inicio del BPMN F2 a partir de la justificación de proveedor. Consultar si proveedor existe en Graphite por contrato autorizado. Si no existe: aviso, solicitud de alta con formato adjunto, seguimiento y decisión; si se rechaza, reiniciar evaluación según maestro sin perder vínculo histórico. Si se aprueba, preparar sincronización y continuidad hacia OC. No crear nuevo flujo interno de Graphite sin contrato. Validar permisos y estado pendiente/falla.

## Cierre
Entregar cambios, contratos y migraciones pertinentes, pruebas positivas/negativas, resultados reales de compilación y pruebas, matriz de trazabilidad actualizada y bloqueos. Registrar en docs/ESTADO_IMPLEMENTACION.md los ID del backlog, evidencia, horas reales y bloqueos; verificar compilación y pruebas ejecutadas. No avanzar automáticamente al siguiente sprint.
