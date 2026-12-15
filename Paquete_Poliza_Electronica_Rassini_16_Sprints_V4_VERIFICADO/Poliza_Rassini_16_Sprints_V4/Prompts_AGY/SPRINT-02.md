# Sprint 02 — Motor corporativo de workflows
Lee 00_Reglas_permanentes.md y Master Proveedores.pdf. Revisa el estado actual, reutiliza código válido y ejecuta solo este sprint.

**Objetivo verificable:** ms-workflow independiente ejecuta un BPMN sintético, con roles, tareas, auditoría y pruebas de idempotencia.
**Dependencia:** S01 | **Esfuerzo humano estimado:** 65 h (no duración de AGY).

## Tareas
- Validar compatibilidad Flowable y configurar MySQL (10 h; Workflow).
- Definiciones versionadas e instancias BPMN (12 h; Workflow).
- API de tareas, acciones e historial (15 h; Workflow).
- Asignación, seguridad y aislamiento por aplicación (12 h; Seguridad / Workflow).
- Idempotencia, auditoría y recuperación (10 h; Workflow).
- Proceso sintético y pruebas (6 h; QA).

## Instrucciones y validación específica
Solo ms-workflow contiene Flowable. Implementar API REST genérica, aplicación y clave de negocio, despliegue controlado de definiciones BPMN, instancias, claim, acciones y consulta de historial. Resolver grupos por identidad verificada. Probar usuario ajeno, tarea duplicada, versiones, reinicio y aislamiento entre aplicaciones. Crear proceso sintético no relacionado con Póliza. Mantener definición de negocio fuera del código genérico.

## Cierre
Entregar cambios, contratos y migraciones pertinentes, pruebas positivas/negativas, resultados reales de compilación y pruebas, matriz de trazabilidad actualizada y bloqueos. Registrar en docs/ESTADO_IMPLEMENTACION.md los ID del backlog, evidencia, horas reales y bloqueos; verificar compilación y pruebas ejecutadas. No avanzar automáticamente al siguiente sprint.
