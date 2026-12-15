# Dictamen Técnico de `NEG-02` — CloudCore y Validación CFDI

## 1. Veredicto
**`NEG-02` NO puede declararse cerrada.** Se divide en dos frentes claramente separados:

| Frente | Estado | Qué Falta | Responsable |
|---|---|---|---|
| **A. Cobertura técnica / SAT** | **Parcial (no verificable)** | Confirmar contrato real de CloudCore (`PREGUNTAS_RESPONSABLE_CLOUDCORE.md`) e implementar validaciones locales faltantes (`UUID` único, `receptorRfc`, `Version 4.0`, `PUE`/`PPD`, fail-closed sin falsos positivos) en `ms-poliza-electronica`. | TI / Raúl / Proveedor CloudCore |
| **B. Política fiscal interna de Rassini** | **Abierta (Negocio)** | Definir `UsoCFDI` aceptados, tolerancia de `TipoCambio`, bloqueo por `Complementos de Pago` previos faltantes y antigüedad máxima de factura. | Gerencia Fiscal / Contabilidad |

## 2. Impacto en `CARGA_FACTURA.bpmn20.xml`
- `st_valida_xml_factura` y `st_extrae_datos_xml` no deben depender de `${workflowAutoStepDelegate}` para producir `facturaValida`.
- `ms-poliza-electronica` ejecutará el parser + validaciones locales + CloudCore y enviará `facturaValida = true|false` (fail-closed) hacia `gw_factura_valida` en `ms-workflow`.
- **Impacto en cierre de Sprint 2:** ninguno; corresponde a Sprint 3 (F4).
