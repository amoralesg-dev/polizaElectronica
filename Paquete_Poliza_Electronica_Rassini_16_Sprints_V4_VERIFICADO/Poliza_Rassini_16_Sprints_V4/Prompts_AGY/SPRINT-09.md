# Sprint 09 — Carga de factura: recepción y XML
Lee 00_Reglas_permanentes.md y Master Proveedores.pdf. Revisa el estado actual, reutiliza código válido y ejecuta solo este sprint.

**Objetivo verificable:** Recepción segura de XML/PDF asociado a OC; extracción determinista y validación de estructura.
**Dependencia:** S08 | **Esfuerzo humano estimado:** 62 h (no duración de AGY).

## Tareas
- Definir acceso de proveedor y expediente (12 h; Seguridad).
- Carga de XML/PDF y almacenamiento seguro (12 h; Backend).
- Parser XML seguro, UUID y campos fiscales (16 h; Backend).
- Pantallas de carga y errores (14 h; Frontend).
- Pruebas XML y duplicados (8 h; QA).

## Instrucciones y validación específica
Diseñar acceso y aislamiento del proveedor conforme al mecanismo corporativo autorizado; impedir acceso a OC ajena. Asociar XML/PDF al proveedor y OC. Procesar CFDI en Java de forma determinista con parser seguro sin DTD/entidades externas, UUID y campos definidos por las reglas verificadas. Validar tamaño/tipo y duplicados; no sustituir validez fiscal con IA. Probar XML malformado, intento de acceso cruzado, documentos repetidos y almacenamiento.

## Cierre
Entregar cambios, contratos y migraciones pertinentes, pruebas positivas/negativas, resultados reales de compilación y pruebas, matriz de trazabilidad actualizada y bloqueos. Registrar en docs/ESTADO_IMPLEMENTACION.md los ID del backlog, evidencia, horas reales y bloqueos; verificar compilación y pruebas ejecutadas. No avanzar automáticamente al siguiente sprint.
