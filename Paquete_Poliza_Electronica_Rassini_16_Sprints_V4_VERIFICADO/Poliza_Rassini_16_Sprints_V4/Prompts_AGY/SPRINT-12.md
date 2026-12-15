# Sprint 12 — Registro factura: autorizaciones
Lee 00_Reglas_permanentes.md y Master Proveedores.pdf. Revisa el estado actual, reutiliza código válido y ejecuta solo este sprint.

**Objetivo verificable:** Ramas de rol especial, presupuesto, Jefe CC, Contraloría y Dirección verificadas.
**Dependencia:** S11 | **Esfuerzo humano estimado:** 64 h (no duración de AGY).

## Tareas
- Confirmar matriz de roles y decisiones (10 h; Funcional).
- BPMN de aprobaciones y excepciones (18 h; Workflow).
- Partida y suficiencia presupuestal (12 h; Backend).
- Bandeja y cambios de estatus (14 h; Frontend).
- Pruebas de rutas y segregación (10 h; QA).

## Instrucciones y validación específica
Completar decisiones F4 según PDF: aprobación Jefe CC, rol especial, exceso de presupuesto, autorización especial, VoBo Contraloría y Dirección, cambios de estatus y notificaciones conforme a cada rama. Validar segregación, candidato correcto y disponibilidad presupuestal verificada; no permitir que Angular determine transición. Probar todas las decisiones autorizadas, negativas y retorno. Reutilizar motor genérico y bandeja.

## Cierre
Entregar cambios, contratos y migraciones pertinentes, pruebas positivas/negativas, resultados reales de compilación y pruebas, matriz de trazabilidad actualizada y bloqueos. Registrar en docs/ESTADO_IMPLEMENTACION.md los ID del backlog, evidencia, horas reales y bloqueos; verificar compilación y pruebas ejecutadas. No avanzar automáticamente al siguiente sprint.
