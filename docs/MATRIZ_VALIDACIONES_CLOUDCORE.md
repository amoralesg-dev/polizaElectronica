# Matriz de Validaciones Fiscales — CloudCore vs Código Local de Raúl

| Validación Fiscal / Técnica | Componente Responsable | Evidencia en Código | Estado de Cobertura | Dependencia Pendiente |
|---|---|---|---|---|
| Extensión `.xml` y archivo no vacío | `FacturaXmlServiceImpl` (L64-70) | Implementado | **Implementado localmente por Raúl** | Agregar pruebas unitarias |
| Parseo XML seguro (anti-XXE + BOM UTF-8) | `FacturaXmlServiceImpl` (L183-211) | Implementado | **Implementado localmente por Raúl** | Adaptar en `ms-poliza-electronica` |
| Extracción de nodos CFDI (`Comprobante`, `Emisor`, `Receptor`, `Conceptos`, `Impuestos`, `TimbreFiscalDigital`) | `FacturaXmlServiceImpl` (L75-122) | Implementado | **Implementado localmente por Raúl** | Ninguna |
| Validación CFDI 4.0 / XSD | CloudCore (supuesto) | `CloudCoreApiClient.validateInvoice` | **No verificable sin consultar al responsable de CloudCore** | Contrato oficial CloudCore |
| Verificación de UUID y unicidad | Ninguno (no consulta BD antes de guardar) | `guardarRegistro` L286-298 | **No encontrado** | Implementar validación local en `ms-poliza-electronica` |
| Consulta de estado Vigente / Cancelado ante SAT | CloudCore (supuesto) | `entidad.setEstadoSat("PENDIENTE")` L293 | **No verificable sin consultar al responsable de CloudCore** | Confirmar si CloudCore consulta `ConsultaCFDIService` del SAT y en qué campo lo devuelve |
| Validación de sello digital | CloudCore (supuesto) | Sin evidencia local | **No verificable sin consultar al responsable de CloudCore** | Contrato oficial CloudCore |
| Validación RFC Emisor / Receptor (empresa Rassini) | Ninguno (solo extrae atributo) | L94, L101 | **No encontrado** | Validar contra catálogo oficial de empresas (`CAT-01`) |
| Validación de importes e impuestos | Ninguno (solo extrae atributos) | L82-86, L110-114 | **No encontrado** | Implementar validación matemática + 3-way match (`NEG-01`) |
| Lista negra EFOS (Art. 69-B CFF) | Ninguno | Sin evidencia | **No verificable sin consultar al responsable de CloudCore** | Confirmar cobertura en CloudCore |
| Complementos de Pago previos | Ninguno | Sin evidencia | **No encontrado** | Política interna en `NEG-02` + integración |
| Coherencia Método y Forma de Pago (`PUE`/`PPD` vs `99`) | Ninguno | Solo extrae atributos L80, L89 | **No encontrado** | Implementar validación local CFDI 4.0 |
