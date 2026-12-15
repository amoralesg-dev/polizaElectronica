# Propuesta de Reutilización de Validación CFDI y CloudCore en `ms-poliza-electronica`

## 1. Principio Arquitectónico
- Toda validación XML/CFDI y consumo de CloudCore pertenece al **dominio de `ms-poliza-electronica`**, **nunca** a `ms-workflow`.
- `ms-workflow` únicamente recibe el resultado booleano explícito (`facturaValida`) y el motivo/errores en `ms-poliza-electronica` para enrutar `gw_factura_valida` en `CARGA_FACTURA.bpmn20.xml`.

---

## 2. Estrategia de Reutilización (Sin Copiar Código Ciegamente)

1. **Adaptar el parser seguro XXE** de `FacturaXmlServiceImpl` en un componente de dominio `CfdiXmlParserService` dentro de `ms-poliza-electronica` (conservando remoción de BOM y `disallow-doctype-decl`).
2. **Envolver `CloudCoreApiClient`** detrás de una interfaz de dominio `CfdiExternalValidatorPort` (con timeouts explícitos, `RestClient`/`WebClient`, manejo tipado de respuesta en lugar de `JsonNode` genérico y credenciales inyectadas exclusivamente por variables de entorno/Vault — nunca hardcodeadas).
3. **Agregar capa de validaciones locales obligatorias** en `CfdiDomainValidationService` (`ms-poliza-electronica`):
   - `Version == "4.0"` y presencia de `TimbreFiscalDigital` (`UUID` no vacío).
   - Unicidad de `UUID` (rechazar facturas duplicadas).
   - `receptorRfc` perteneciente al catálogo oficial de empresas de Rassini.
   - Coherencia `MetodoPago` / `FormaPago` (`PPD` → `FormaPago = 99`).
   - Validación explícita del contrato de respuesta de CloudCore (confirmar con proveedor/TI qué valida exactamente CloudCore: XSD, sello, SAT Vigente/Cancelado, EFOS 69-B).

---

## 3. Impacto en `CARGA_FACTURA.bpmn20.xml`
- Dado que `${workflowAutoStepDelegate}` en `ms-workflow` es un stub de auditoría (no ejecuta lógica fiscal), el flujo real será:
  1. `ms-poliza-electronica` recibe el XML (desde Portal CxP o captura autorizada), ejecuta `CfdiXmlParserService` + `CfdiDomainValidationService` + `CfdiExternalValidatorPort` (CloudCore).
  2. `ms-poliza-electronica` persiste el resultado y los errores detallados, y envía `facturaValida = true|false` (más `motivoRechazo` si aplica) al completar/iniciar la transición hacia `gw_factura_valida` en `ms-workflow`.
- **Ninguna regla fiscal se codifica dentro de `ms-workflow`.**
