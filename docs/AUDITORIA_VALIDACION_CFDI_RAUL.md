# Auditoría de Validación CFDI — Desarrollo Original de Raúl (`POLIZA-ELECTRONICA-BACKEND`)

- **Fecha:** 2026-12-07
- **Modalidad:** Inspección estrictamente de **solo lectura** sobre `C:\workspace\EntregaRaul\POLIZA-ELECTRONICA-BACKEND`.
- **Tests automatizados encontrados en `src/test`:** **0** (sin pruebas unitarias ni de integración).

---

## 1. Inventario de Componentes Inspeccionados

| Componente | Ruta | Función Real Verificada |
|---|---|---|
| `FacturaXmlController` | `controller/FacturaXmlController.java` | `POST /api/facturas-xml/procesar` (multipart XML) y `POST /api/facturas-xml/pdf` (multipart PDF). Maneja `IllegalArgumentException` → HTTP `400`. |
| `FacturaXmlServiceImpl` | `service/impl/FacturaXmlServiceImpl.java` | Parsea XML con protección XXE (quita BOM UTF-8, deshabilita DOCTYPE/XInclude), extrae atributos de `Comprobante`, `Emisor`, `Receptor`, `Conceptos`, `Impuestos` y `TimbreFiscalDigital`; codifica XML a Base64, llama a CloudCore y revisa únicamente si `erroresValidacion` tiene texto; persiste en `cfdi_validado`. |
| `CloudCoreApiClient` | `cliente/CloudCoreApiClient.java` | Cliente `RestTemplate`: `POST urlToken` (obtiene Bearer token) y `POST urlValidate` (envía `{ xmlBase64 }` y devuelve `JsonNode`). Envuelve errores en `CloudCoreApiException`. |
| `CfdiValidado` / `CfdiConcepto` / `CfdiSolicitud` | `entity/` y `repository/` | Persistencia JPA de los datos extraídos del CFDI. |

---

## 2. Qué Existe Realmente vs Qué Falta

### A. Validaciones técnicas ya implementadas en código de Raúl
1. Archivo obligatorio y extensión `.xml` / `.pdf` (`FacturaXmlServiceImpl.java` L64-70, L147-153).
2. Parseo DOM seguro contra XXE (`disallow-doctype-decl`, `FEATURE_SECURE_PROCESSING`, remoción de BOM UTF-8, L183-211).
3. Extracción estructurada de nodos CFDI (`Comprobante`, `Emisor`, `Receptor`, `Conceptos`, `Impuestos`, `TimbreFiscalDigital`, L75-122).
4. Invocación a API externa **CloudCore** con XML en Base64 y verificación de presencia de `erroresValidacion` en el `JsonNode` (L124-135).
5. Prevención de path traversal al guardar PDF (`normalize().startsWith(...)`, L162-167).

### B. Limitaciones críticas y validaciones NO verificables o faltantes
1. **CloudCore como caja negra (NO verificable desde el código):** `CloudCoreApiClient` no consulta directamente el Web Service del SAT; delega a `properties.getUrlValidate()`. No existe contrato tipado ni evidencia en código de si CloudCore valida estatus **Vigente/Cancelado** en SAT, **sello digital**, **XSD CFDI 4.0** o **lista negra EFOS (Art. 69-B CFF)**.
2. **Validaciones ausentes en `FacturaXmlServiceImpl`:**
   - No valida que `receptorRfc` corresponda a una razón social/empresa válida de Rassini.
   - No valida duplicidad de `UUID` en `cfdi_validado` antes de guardar.
   - No valida `Version == "4.0"` ni `TipoDeComprobante` permitido (`I` vs `E`/`P`).
   - No valida consistencia `MetodoPago` (`PUE`/`PPD`) vs `FormaPago` (`99` para `PPD`), ni `UsoCFDI`, ni `RegimenFiscalReceptor`.
   - No valida `TipoCambio` ni existencia de **Complementos de Pago** previos.
   - No existen pruebas automatizadas (`0` tests).
