# Sprint 08 — Generación de OC: emisión y notificación
Lee 00_Reglas_permanentes.md y Master Proveedores.pdf. Revisa el estado actual, reutiliza código válido y ejecuta solo este sprint.

**Objetivo verificable:** OC registrada con referencia externa; proveedor y solicitante notificados; sin duplicados.
**Dependencia:** S07 | **Esfuerzo humano estimado:** 62 h (no duración de AGY).

## Tareas
- Confirmar mecanismo de emisión y datos obligatorios (10 h; Funcional).
- Implementar emisión/reconciliación autorizada (18 h; Integración).
- Pantallas de OC y seguimiento (14 h; Frontend).
- Sincronización de proveedor y notificaciones (10 h; Backend).
- Pruebas de alta, existencia y errores (10 h; QA).

## Instrucciones y validación específica
Completar BPMN F2 con sincronización aprobada, emisión de OC por mecanismo corporativo confirmado, registro de referencia e identificación de proveedor y solicitante. Notificar ambos, vincular la justificación y mantener historial. Evitar emisión duplicada frente a timeout o reintento; comprobar respuesta antes de confirmar. Entregar pantallas, pruebas del proveedor existente/nuevo, rechazo, falla externa y notificaciones. No confundir mock con emisión real.

## Cierre
Entregar cambios, contratos y migraciones pertinentes, pruebas positivas/negativas, resultados reales de compilación y pruebas, matriz de trazabilidad actualizada y bloqueos. Registrar en docs/ESTADO_IMPLEMENTACION.md los ID del backlog, evidencia, horas reales y bloqueos; verificar compilación y pruebas ejecutadas. No avanzar automáticamente al siguiente sprint.
