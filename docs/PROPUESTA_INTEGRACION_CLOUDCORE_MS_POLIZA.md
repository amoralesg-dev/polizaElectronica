# Propuesta de Integración de CloudCore en `ms-poliza-electronica`

## 1. Arquitectura Propuesta (Sin Lógica Fiscal en `ms-workflow`)
- **`ms-poliza-electronica`** asume 100% la responsabilidad de validación fiscal mediante tres capas:
  1. `CfdiXmlParserService`: reutiliza la lógica segura anti-XXE y remoción de BOM de Raúl.
  2. `CfdiLocalRulesValidator`: valida localmente `Version == "4.0"`, presencia y unicidad de `UUID`, `receptorRfc` perteneciente a Rassini, coherencia `MetodoPago`/`FormaPago` y cuadre básico de importes.
  3. `CloudCoreValidationAdapter` (puerto `CfdiExternalValidatorPort`): consume CloudCore con **DTO tipado** (nunca `JsonNode` sin validar esquema), **fail-closed** (si falta el campo de éxito explícito o hay timeout/5xx, la factura **NO** se marca válida), caché de token con expiración, timeouts explícitos y credenciales exclusivamente por variables de entorno/Vault.
- **`ms-workflow` (`CARGA_FACTURA.bpmn20.xml`):** solo recibe `facturaValida` (`boolean` explícito) y `motivoRechazo` para enrutar `gw_factura_valida` hacia `st_prerregistro_solicitud` o devolver a corrección.

## 2. Riesgos y Pruebas Necesarias
- **Riesgo principal:** falso positivo si CloudCore devuelve HTTP 200 sin `erroresValidacion` por cambio de contrato o error interno. Mitigación: exigir campo booleano explícito de validez (`isValid == true`) y `estadoSat == "Vigente"`.
- **Pruebas obligatorias (cuando se implemente en Sprint 3):** unitarias de parser XXE, mocks de CloudCore (200 válido, 200 con errores, 200 malformado, 401 token expirado, 500/timeout), unicidad de UUID y prueba de integración con `CARGA_FACTURA`.
