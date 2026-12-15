# Sprint 11 — Registro factura: conciliación con OC
Lee 00_Reglas_permanentes.md y Master Proveedores.pdf. Revisa el estado actual, reutiliza código válido y ejecuta solo este sprint.

**Objetivo verificable:** Comparación factura vs OC, revisión comprador, OC abierta y retorno A trazados.
**Dependencia:** S10 | **Esfuerzo humano estimado:** 62 h (no duración de AGY).

## Tareas
- Mapear reglas de coincidencia y tolerancias (10 h; Funcional).
- Conciliación BigDecimal, moneda e impuestos (16 h; Backend).
- Revisión comprador y validación OC abierta (12 h; Workflow / Backend).
- Pantallas de diferencias y registro (16 h; Frontend).
- Pruebas de discrepancias y retorno A (8 h; QA).

## Instrucciones y validación específica
Comenzar F4 con registro de solicitud, rol especial, comparación factura/OC, diferencias y revisión del comprador. Validar OC abierta, ruta de retorno identificada A y selección/creación de partida cuando corresponda. Confirmar tolerancias, recepciones parciales, impuestos, moneda y estados de OC; no inventar reglas. Usar BigDecimal; conservar datos declarados y discrepancias. Entregar evidencia de coincidencia, discrepancia, revisión, permisos y retorno.

## Cierre
Entregar cambios, contratos y migraciones pertinentes, pruebas positivas/negativas, resultados reales de compilación y pruebas, matriz de trazabilidad actualizada y bloqueos. Registrar en docs/ESTADO_IMPLEMENTACION.md los ID del backlog, evidencia, horas reales y bloqueos; verificar compilación y pruebas ejecutadas. No avanzar automáticamente al siguiente sprint.
