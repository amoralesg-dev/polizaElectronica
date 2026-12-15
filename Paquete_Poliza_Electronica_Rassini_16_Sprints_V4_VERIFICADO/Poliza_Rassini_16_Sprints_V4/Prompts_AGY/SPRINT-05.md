# Sprint 05 — Comparativo y presupuesto
Lee 00_Reglas_permanentes.md y Master Proveedores.pdf. Revisa el estado actual, reutiliza código válido y ejecuta solo este sprint.

**Objetivo verificable:** Matriz por escenario y distribución de pagos por año, con alertas, excepciones y selección justificada.
**Dependencia:** S04 | **Esfuerzo humano estimado:** 65 h (no duración de AGY).

## Tareas
- Conciliación BigDecimal e impuestos (12 h; Backend).
- Comparativo de proveedores y escenarios (16 h; Frontend / Backend).
- Distribución anual y pagos pendientes de asignación (14 h; Backend).
- Excepciones, renovaciones y propuestas superpuestas (8 h; Backend).
- Selección justificada y verificación presupuestal (10 h; Frontend / Backend).
- Pruebas financieras (5 h; QA).

## Instrucciones y validación específica
Construir comparativo por proveedor y escenario, evidencia/página, revisión auditada y selección justificada. BigDecimal: identificar diferencias, alternativas, importes referenciales, impuestos declarados, calendarios y excepciones; no sumar doble ni inferir un desembolso de NET30. Comparar monedas solo con tasa y fecha verificadas. Complementar calidad técnica, experiencia, capacidad, cumplimiento fiscal/legal con revisión humana. Presupuesto y partida: fuente confirmada; no crear conector Board. Probar casos del informe v1.5.

## Cierre
Entregar cambios, contratos y migraciones pertinentes, pruebas positivas/negativas, resultados reales de compilación y pruebas, matriz de trazabilidad actualizada y bloqueos. Registrar en docs/ESTADO_IMPLEMENTACION.md los ID del backlog, evidencia, horas reales y bloqueos; verificar compilación y pruebas ejecutadas. No avanzar automáticamente al siguiente sprint.
