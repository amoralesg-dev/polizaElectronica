# Sprint 04 — OpenAI y procesamiento documental
Lee 00_Reglas_permanentes.md y Master Proveedores.pdf. Revisa el estado actual, reutiliza código válido y ejecuta solo este sprint.

**Objetivo verificable:** Carga asíncrona, JSON original y normalizado; regresión con nueve resultados v1.5 y prueba real autorizada.
**Dependencia:** S03 | **Esfuerzo humano estimado:** 65 h (no duración de AGY).

## Tareas
- Carga segura, almacenamiento y hash (10 h; Backend).
- Cliente OpenAI Responses API; prompt y esquema originales (12 h; Backend).
- Cola MySQL, workers, recuperación y reintentos (13 h; Backend).
- Validación del JSON y normalización (12 h; Backend).
- Pantallas de carga, estado y revisión (12 h; Frontend).
- Regresión, métricas y manejo de errores (6 h; QA).

## Instrucciones y validación específica
Usar los archivos originales v1.5 del paquete, sin alterarlos. Carga PDF segura, hash, conservación, cola persistente, worker y polling; modelo configurable, secretos solo backend, tiempos, tokens y costo estimado. Guardar JSON original y datos normalizados, manejar respuestas incompletas, errores y reintentos. Utilizar los nueve casos de regresión del informe y localizar resultados originales en workspace; si faltan, no fingir que se ejecutaron. Prueba real solo autorizada. Revisar también cobertura del contrato existente; no inventar campos.

## Cierre
Entregar cambios, contratos y migraciones pertinentes, pruebas positivas/negativas, resultados reales de compilación y pruebas, matriz de trazabilidad actualizada y bloqueos. Registrar en docs/ESTADO_IMPLEMENTACION.md los ID del backlog, evidencia, horas reales y bloqueos; verificar compilación y pruebas ejecutadas. No avanzar automáticamente al siguiente sprint.
