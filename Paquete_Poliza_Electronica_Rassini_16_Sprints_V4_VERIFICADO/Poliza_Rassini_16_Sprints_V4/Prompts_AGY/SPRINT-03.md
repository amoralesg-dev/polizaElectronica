# Sprint 03 — Gestión de requisiciones
Lee 00_Reglas_permanentes.md y Master Proveedores.pdf. Revisa el estado actual, reutiliza código válido y ejecuta solo este sprint.

**Objetivo verificable:** Requisición creada, consultada y asociada a una instancia; permisos y centro de costos validados o bloqueados por falta de contrato.
**Dependencia:** S02 | **Esfuerzo humano estimado:** 60 h (no duración de AGY).

## Tareas
- Modelo de datos y migraciones (10 h; Backend).
- API de requisiciones y proveedores (12 h; Backend).
- Pantallas Angular y formularios (16 h; Frontend).
- Centro de costos y verificación de contrato existente (8 h; Backend / Funcional).
- Integración REST confiable con ms-workflow (9 h; Backend / Workflow).
- Pruebas de permisos y documentación (5 h; QA).

## Instrucciones y validación específica
Crear pantallas de necesidad, alcance, expediente y requisición; asignar CC desde contexto seguro, identificar contrato existente/proveedor y adjuntos. Preparar registro correlacionado con workflows mediante REST autenticado e idempotencia/outbox. Sin reglas inventadas de centro de costos; si falta fuente, bloquear producción y etiquetar simulación DEV. Demostrar alta, edición, filtros, usuario sin permiso, reinicio y correlación única.

## Cierre
Entregar cambios, contratos y migraciones pertinentes, pruebas positivas/negativas, resultados reales de compilación y pruebas, matriz de trazabilidad actualizada y bloqueos. Registrar en docs/ESTADO_IMPLEMENTACION.md los ID del backlog, evidencia, horas reales y bloqueos; verificar compilación y pruebas ejecutadas. No avanzar automáticamente al siguiente sprint.
