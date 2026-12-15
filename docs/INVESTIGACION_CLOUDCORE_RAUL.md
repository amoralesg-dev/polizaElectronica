# Investigación Técnica de CloudCore — Desarrollo Original de Raúl

- **Fecha:** 2026-12-07
- **Modalidad:** Análisis estrictamente de **solo lectura** (sin modificar código, sin llamadas externas y sin exponer credenciales).

---

## 1. Identidad del Servicio
- **¿Qué es CloudCore?** Es un **servicio API externo de tercero** hospedado en el dominio `corerdapi.ccoreapps.mx` (no es un microservicio interno de Rassini). El archivo `archivos/cloudcore (1).txt` contiene un fragmento legacy en VB.NET (`ValidaFacturaAPI` de un portal anterior ASP.NET/Telerik), lo que confirma que Rassini ya lo consumía previamente con `requestingApp = RASSI`.
- **¿Quién lo administra?** **NO CONFIRMADO** desde el código fuente. En `application.yml` únicamente aparece `cloudcore.api.error-mail` (`harredondo@rassini.com`) como contacto interno de alertas, pero no existe contrato, SLA ni documentación del proveedor externo en el repositorio.

---

## 2. Arquitectura, Endpoints y Autenticación
- **Endpoints configurados (`application.yml` L25-32, `CloudCoreApiProperties.java`):**
  1. `POST https://corerdapi.ccoreapps.mx/auth/token` — Autenticación con JSON `{ username, password, requestingApp }` → devuelve token Bearer.
  2. `POST https://corerdapi.ccoreapps.mx/invoices/validate` — Header `Authorization: Bearer <token>`, payload JSON `{ "data": "<xmlBase64>" }` → devuelve `JsonNode` genérico.
- **Timeouts configurados:** `connectTimeoutMs = 10000` (10 s), `readTimeoutMs = 30000` (30 s), `tlsProtocols = TLSv1.2,TLSv1.3`.
- **Documentación / OpenAPI / Swagger de CloudCore en la entrega:** **NO ENCONTRADA** (solo el snippet VB.NET `archivos/cloudcore (1).txt`).

---

## 3. Análisis Crítico del Procesamiento de Respuesta (`erroresValidacion`)
En `FacturaXmlServiceImpl.java` (L124-138, L244-298):
1. **Riesgo alto de FALSO POSITIVO:** `obtenerErroresValidacion(JsonNode)` busca recursivamente el campo `"erroresValidacion"`. Si `resultado == null`, o si el campo no existe, viene `null`, vacío (`""`, `[]`, `{}`), **retorna `null` y el backend da la factura por válida**. Si CloudCore cambiara el nombre del campo o devolviera un error en otro nodo JSON con HTTP 200, la factura pasaría como válida.
2. **Estatus SAT hardcodeado:** `guardarRegistro` (L293) guarda literalmente `entidad.setEstadoSat("PENDIENTE")` — **no extrae ni persiste el estatus real del SAT** desde la respuesta de CloudCore.
3. **Manejo de errores y resiliencia:** `CloudCoreApiClient` lanza `CloudCoreApiException`, pero `FacturaXmlController` solo tiene `@ExceptionHandler(IllegalArgumentException.class)`. No existen reintentos, caché de token ni circuit breaker.
