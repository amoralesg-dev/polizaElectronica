# Preguntas Concretas para el Responsable de CloudCore / TI / Raúl

1. **Propiedad y administración:** ¿Qué proveedor comercial o equipo administra `corerdapi.ccoreapps.mx`, cuál es el SLA vigente y quién es el contacto técnico para soporte y credenciales de DEV/QA/PROD?
2. **Contrato API (OpenAPI / JSON):** ¿Pueden proporcionar la documentación oficial y ejemplos reales de respuesta JSON de `POST /auth/token` y `POST /invoices/validate` (caso válido, caso con errores fiscales y caso de error interno)?
3. **Cobertura fiscal real ante SAT:** Confirmar explícitamente si `/invoices/validate` ejecuta en vivo:
   - Validación XSD CFDI 4.0 y sello digital.
   - Consulta en línea al SAT (`Vigente` / `Cancelado`) y en qué campo JSON lo retorna.
   - Consulta de listas negras **EFOS (Art. 69-B CFF)**.
4. **Falsos positivos y códigos de respuesta:** ¿Cuál es el campo booleano o código definitivo que garantiza que la validación se ejecutó por completo (para no depender únicamente de la ausencia de `erroresValidacion`)?
5. **Vigencia del token y límites:** ¿Cuánto tiempo dura el token emitido por `/auth/token` y existen límites de tasa (rate limits) o tamaño máximo de XML?
