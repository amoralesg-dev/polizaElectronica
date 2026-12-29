# S03-08 — Contratos de Integración: Portal CxP e Integrity

**Proyecto:** Póliza Electrónica — Rassini  
**Sprint:** 03 (Desarrollador 1)  
**Fecha:** 2026-12-21  
**Estado:** Especificación de contratos confirmados y dependencias (sin integraciones reales externas sin autorización)

---

## 1. Integración con Portal CxP (`ms-pagos`)

### Responsabilidades
- **Póliza Electrónica (`ms-poliza-electronica`):** genera y aprueba la evaluación de proveedores, orden de compra y expediente documental (`TR-03`), y notifica/consulta estado de facturas y pagos asociados.
- **Portal CxP (`ms-pagos`):** administra la recepción de CFDI, validaciones fiscales/contables de cuentas por pagar y programación de pagos a proveedores.

### Identificadores de negocio y correlación
- `applicationCode`: `POLIZA_ELECTRONICA`
- `folioRequisicion` / `businessKey`: `EVAL-YYYY-NNNN`
- `numeroOrdenCompra`: `OC-YYYY-NNNN` (producido por D2)
- `uuidCfdi`: UUID fiscal SAT (36 caracteres)
- `supplierCodeRef` / `erpIdQadRef`: referencia de proveedor (`suppliers` / QAD)

### DTO preliminar (`CxpFacturaReferenciaDTO`)
```json
{
  "uuidCfdi": "string (36)",
  "rfcEmisor": "string (13)",
  "rfcReceptor": "string (13)",
  "numeroOrdenCompra": "string",
  "folioRequisicion": "string",
  "moneda": "MXN | USD",
  "subtotal": 0.00,
  "iva": 0.00,
  "total": 0.00,
  "estatusCxp": "RECIBIDA | VALIDADA_SAT | EN_APROBACION | PROGRAMADA_PAGO | PAGADA | RECHAZADA",
  "fechaActualizacion": "ISO-8601"
}
```

### Autenticación y manejo de errores
- **Autenticación:** OAuth2 `client_credentials` S2S vía IAM corporativo (`employee-portal`), JWT RS256 con scope de lectura/escritura dedicado (`cxp.invoices.read` por confirmar).
- **Errores:** `400` (payload inválido), `401/403` (token/scope), `404` (UUID/OC no encontrado), `409` (duplicado), `503/504` (retry con backoff + Outbox).

---

## 2. Integración con Integrity (Validación Fiscal / Proveedores)

### Responsabilidades
- **Póliza Electrónica:** solicita validación fiscal/documental (CFDI / estatus proveedor) y conserva evidencia auditable en `TR-03`.
- **Integrity / CloudCore (dependencia externa por confirmar con Arquitectura):** servicio de validación de comprobantes fiscales y cumplimiento.

### DTO preliminar (`IntegrityValidacionFiscalDTO`)
```json
{
  "correlationId": "string (UUID)",
  "uuidCfdi": "string (36)",
  "rfcEmisor": "string (13)",
  "estatusSat": "VIGENTE | CANCELADO | NO_ENCONTRADO",
  "esListaNegra69B": false,
  "codigoRespuesta": "string",
  "mensaje": "string",
  "consultadoEn": "ISO-8601"
}
```

### Dependencias y bloqueos para Sprint 4+
1. Confirmar contrato OpenAPI definitivo y credenciales de `ms-pagos` (DEV/QA).
2. Confirmar con Arquitectura/Finanzas si la validación SAT/69-B se consumirá vía **CloudCore** (reutilizando `CloudCoreApiClient` auditado en Sprint 2) o mediante **Integrity** directamente.
3. No construir clientes HTTP hacia ambientes externos hasta contar con contrato aprobado y credenciales en vault/variables de entorno.
