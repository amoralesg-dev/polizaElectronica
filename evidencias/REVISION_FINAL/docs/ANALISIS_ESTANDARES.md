# Análisis de Estándares Corporativos y Decisiones de Arquitectura — Rassini

**Proyecto:** Póliza Electrónica (Fase 1: Evaluación de Proveedores) y Plataforma Corporativa de Workflows (`ms-workflow`)  
**Fecha de elaboración:** 17 de noviembre de 2026  
**Estado:** Aprobado para Implementación Fase 1  

---

## 1. Resumen Ejecutivo

Previo al inicio de la construcción de `ms-workflow`, `ms-poliza-electronica` y `poliza-electronica`, se realizó una inspección exhaustiva (en modo de solo lectura) de los proyectos de referencia existentes en el workspace corporativo de Rassini:

1. **`ms-pagos`** (`C:\workspace\ms-pagos`): Microservicio productivo de referencia para el estándar Spring Boot, empaquetado Maven, configuración de ambientes, Actuator/Prometheus, logging y pipelines de despliegue en Windows Server.
2. **`ROC_PortalCxP`** (`C:\workspace\ROC_PortalCxP\front`): Frontend Angular de referencia para el Portal de Pagos, configuraciones por ambiente (`local`, `dev`, `qa`, `prod`), resolución dinámica de `APP_BASE_HREF`, despliegue en IIS con `web.config` y pruebas con Vitest.
3. **`employee-portal` / `employee-portal-ui` / `SDK_DEMO` / `sakai-ng`** (`C:\workspace\employee-portal`, `C:\workspace\SDK_DEMO`, `C:\workspace\sakai-ng\projects\rassini-ui`): Implementación del Authorization Server OAuth2/OIDC corporativo, emisión de JWT (RS256 y HMAC), endpoint `/api/v1/auth/me` y librería corporativa `@rassini/rassini-ui` (`v0.0.13`).
4. **`EntregaRaul`** (`C:\workspace\EntregaRaul\ms_flowNew\ms-flow`, `POLIZA-ELECTRONICA-BACKEND`, `POLIZA-ELECTRONICA`, `app-flow`): Entregas previas de referencia con Flowable BPMN 7.2.0 y catálogos iniciales de Póliza Electrónica.

Este documento establece los hallazgos técnicos, las convenciones obligatorias que se reutilizan sin alterar los proyectos de referencia, las decisiones arquitectónicas para la Fase 1 y el registro explícito de integraciones externas o dependencias pendientes.

---

## 2. Matriz de Versiones y Stack Tecnológico Identificado

| Componente | Versión Estándar Identificada | Proyecto de Referencia | Decisión para Nuevos Proyectos (`ms-workflow`, `ms-poliza-electronica`, `poliza-electronica`) |
|---|---|---|---|
| **Java** | **Java 21 LTS** (`<release>21</release>`) | `ms-pagos`, `employee-portal`, `ms_flowNew` | **Java 21** obligatorio en `ms-workflow` y `ms-poliza-electronica`. |
| **Spring Boot** | **3.5.13** (`ms-pagos`) / **3.4.3** (`employee-portal`, `ms_flowNew`) | `ms-pagos`, `ms_flowNew` | **Spring Boot 3.4.3** en `ms-workflow` (por compatibilidad certificada con `flowable-spring-boot-starter-process:7.2.0`) y **Spring Boot 3.5.13** en `ms-poliza-electronica` (idéntico a `ms-pagos`). |
| **Flowable BPMN** | **7.2.0** (`flowable-spring-boot-starter-process`) | `EntregaRaul/ms_flowNew/ms-flow` | **Flowable 7.2.0** exclusivamente en `ms-workflow`, con persistencia en MySQL y `DefaultProcessDiagramGenerator` para diagramas PNG/XML. |
| **Base de Datos** | **MySQL 8.x** (`com.mysql:mysql-connector-j`) + **H2** (`scope: test`, `MODE=MySQL`) | `ms-pagos`, `employee-portal`, `ms_flowNew` | **MySQL** para ejecución en ambientes (`local`, `dev`, `qa`, `prod`) y **H2 en modo MySQL** para ejecución autónoma de pruebas unitarias y de integración (`mvn test`). |
| **Migraciones BD** | **Flyway** (`flyway-core` + `flyway-mysql`) / Scripts SQL versionados | `ms_flowNew`, `graphite_client_ms` | **Flyway** (`src/main/resources/db/migration/V1__*.sql`) en ambos microservicios para garantizar trazabilidad y creación reproducible de tablas. |
| **Seguridad Backend** | **Spring Security 6** + `spring-boot-starter-oauth2-resource-server` + `jjwt 0.12.5` | `employee-portal`, `ms_flowNew` | Validación JWT stateless híbrida (soporta tokens RS256 emitidos por el Authorization Server OAuth2/OIDC y tokens HMAC `HS256`/`HS384` emitidos por `/auth/login` o comunicación interna entre servicios). |
| **OpenAPI / Swagger** | **SpringDoc OpenAPI** (`springdoc-openapi-starter-webmvc-ui:2.8.5`) | `employee-portal`, `ms_flowNew` | Habilitado en `/swagger-ui.html` y `/v3/api-docs` en ambos microservicios con esquema Bearer JWT. |
| **Observabilidad** | **Spring Boot Actuator** + **Micrometer Prometheus** (`micrometer-registry-prometheus`) | `ms-pagos`, `employee-portal` | Exposición de `/actuator/health`, `/actuator/info` y `/actuator/prometheus` con etiqueta `application`. |
| **Cobertura y Tests** | **JUnit 5** + **Mockito** + **MockMvc** + **JaCoCo `0.8.12`** | `ms-pagos`, `employee-portal` | Pruebas unitarias y de integración en ambos microservicios con reporte JaCoCo `0.8.12`. |
| **Angular** | **Angular `^21.2.0`** (Standalone Components, Signals, Reactive Forms) | `ROC_PortalCxP/front`, `SDK_DEMO` | **Angular `^21.2.0`** con arquitectura 100% Standalone Components, Signals y Formularios Reactivos. |
| **TypeScript** | **`~5.9.2`** | `ROC_PortalCxP/front` | **TypeScript `~5.9.2`** en modo estricto. |
| **PrimeNG & Temas** | **PrimeNG `^21.1.9`**, `@primeuix/themes: ^2.0.3`, `primeicons: ^7.0.0` | `ROC_PortalCxP/front`, `app-flow` | **PrimeNG `^21.1.9`** con `provideRassiniTheme()` de la librería corporativa. |
| **Librería Corporativa** | **`@rassini/rassini-ui: 0.0.13`** (`rassini-rassini-ui-0.0.13.tgz`) | `employee-portal-ui`, `SDK_DEMO`, `sakai-ng` | Se utiliza **`@rassini/rassini-ui` (`0.0.13`)**, que incluye `<rui-shell>`, `<app-page-header>`, `<app-page-toolbar>`, `<app-page-content>`, `<app-data-table>`, `<app-app-toast>`, `<app-app-confirm-dialog>`, `<app-app-loader>`, `<rui-session-closed>`, `provideRassiniCorporate`, `AuthenticationService`, `ContextService`, `NavigationService` y guards/interceptors corporativos. |
| **Pruebas Frontend** | **Vitest `^4.0.8`** + `jsdom ^28.0.0` + `@angular/build:unit-test` | `ROC_PortalCxP/front` | **Vitest** ejecutado mediante `ng test --watch=false`. |

---

## 3. Estándares Corporativos de Backend Identificados

### 3.1 Convenciones de Nombres y Organización de Paquetes
Siguiendo el estándar de `ms-pagos` y `employee-portal`:
- **GroupId y Paquete Base**:
  - `ms-workflow`: `com.rassini.workflow`
  - `ms-poliza-electronica`: `com.rassini.poliza`
- **Estructura de subpaquetes**:
  ```text
  com.rassini.<servicio>
  ├── <Servicio>Application.java
  ├── client/          # Clientes REST hacia otros microservicios o APIs externas (OpenAI, ms-workflow)
  ├── config/          # SecurityConfig, CorsConfig, OpenApiConfig, RestClientConfig, *Properties
  ├── controller/      # Controladores REST (@RestController)
  ├── dto/             # Objetos de transferencia (request/, response/) con Bean Validation
  ├── entity/          # Entidades JPA (@Entity, @Table) y enumeradores (enums/)
  ├── exception/       # GlobalExceptionHandler, BusinessException, ResourceNotFoundException, ApiErrorResponse
  ├── mapper/          # Mappers de conversión Entidad <-> DTO
  ├── repository/      # Interfaces Spring Data JPA (@Repository)
  ├── scheduler/       # Jobs programados (ej. procesador de Transactional Outbox)
  ├── security/        # JwtAuthenticationConverter, ServiceAuthenticationFilter, SecurityContextUtils
  └── service/         # Interfaces de servicio
      └── impl/        # Implementaciones de negocio (@Service, @Transactional)
  ```

### 3.2 Arquitectura de Controladores REST, DTOs, Entidades y Mappers
- **Controladores**:
  - Anotados con `@RestController`, `@RequestMapping("/api/v1/...")` y `@RequiredArgsConstructor`.
  - Documentados con anotaciones OpenAPI (`@Tag`, `@Operation`).
  - Validación de entrada mediante `@Valid @RequestBody`.
  - Nunca reciben ni exponen entidades JPA directamente; operan exclusivamente con DTOs.
  - El usuario que ejecuta una operación se extrae del contexto de seguridad (`Authentication` / `JwtAuthenticationToken`), **nunca** de un campo manipulable en el body.
- **Entidades JPA**:
  - Nombres de tablas y columnas en `snake_case` explícito (`@Table(name = "...")`, `@Column(name = "...")`).
  - Uso de `@Id @GeneratedValue(strategy = GenerationType.IDENTITY)`.
  - Auditoría de fechas (`created_at`, `updated_at`) y control de concurrencia optimista (`@Version`) en entidades críticas para prevenir aprobaciones o modificaciones duplicadas.

### 3.3 Manejo de Excepciones y Respuestas HTTP
Se unifica el formato de error corporativo (`GlobalExceptionHandler` con `@RestControllerAdvice`) compatible con `ms-pagos`, `employee-portal` y `ms_flowNew`:
```json
{
  "timestamp": "2026-11-17T09:30:00",
  "status": 400,
  "error": "Bad Request",
  "message": "Descripción clara del error de negocio o validación",
  "path": "/api/v1/...",
  "correlationId": "550e8400-e29b-41d4-a716-446655440000",
  "details": []
}
```
Códigos HTTP estándar:
- `200 OK`: Consultas, transiciones, completado de tareas, reclamo de tareas.
- `201 Created`: Creación de requisiciones, cotizaciones, inicio de instancias de proceso.
- `400 Bad Request`: `BusinessException`, `MethodArgumentNotValidException`, transiciones o acciones no permitidas por el estado del proceso.
- `401 Unauthorized`: Token ausente, expirado o firma inválida.
- `403 Forbidden`: `AccessDeniedException` — el usuario o la aplicación origen no tiene el rol, permiso o centro de costos requerido para ejecutar la acción.
- `404 Not Found`: `ResourceNotFoundException` — recurso, instancia o tarea inexistente.
- `409 Conflict`: `OptimisticLockingFailureException` / duplicidad de idempotencia o tarea ya reclamada/completada por otro usuario.
- `500 Internal Server Error`: Error no controlado (registrado en log con `correlationId`, sin exponer trazas internas al cliente).

### 3.4 Configuración de Seguridad, Autenticación y Autorización
1. **Validación de Tokens de Usuario (JWT)**:
   - Ambos microservicios actúan como **OAuth2 Resource Servers** stateless (`SessionCreationPolicy.STATELESS`).
   - Soportan decodificación JWT mediante clave simétrica (`app.security.jwt.secret`, compatible con `employee-portal` y `ms_flowNew`) y/o clave pública JWK (`spring.security.oauth2.resourceserver.jwt.jwk-set-uri` del Authorization Server corporativo en `/employee-portal/oauth2/jwks`).
   - `CustomJwtAuthenticationConverter` extrae `sub` (username), `userId`, `employeeId`, `email`, `roles`, `permissions` y `businessUnits` / `costCenters`, normalizando roles con prefijo `ROLE_` (`ROLE_SOLICITANTE`, `ROLE_JEFE_CC`, `ROLE_CONTRALORIA`, `ROLE_DIRECCION`, `ROLE_COMPRADOR`, `ROLE_ADMIN`, `ROLE_ESPECIAL`).
2. **Autenticación Entre Microservicios (`ms-poliza-electronica` -> `ms-workflow`)**:
   - Propagación del token Bearer del usuario autenticado (cuando la acción se origina en una petición de usuario) **más** una cabecera firmada/autenticada de aplicación origen (`X-Application-Code: POLIZA_ELECTRONICA` y `X-Service-Api-Key` o token de servicio HMAC para tareas de fondo como el scheduler del Transactional Outbox).
   - Propagación obligatoria del encabezado `X-Correlation-Id` en cada petición HTTP entre microservicios y en el MDC de logging.

### 3.5 Configuración por Ambientes (`local`, `dev`, `qa`, `prod`, `test`), Logging y Monitoreo
Siguiendo el estándar de `ms-pagos`:
- Archivos en `src/main/resources/`:
  - `application.yml` (configuración común, Actuator, Prometheus, rotación de logs Logback 20MB / 5 archivos / 500MB cap).
  - `application-local.yml`, `application-dev.yml`, `application-qa.yml`, `application-prod.yml`, `application-test.yml`.
- Context-paths y puertos por defecto:
  - `ms-workflow`: puerto `${APP_PORT:8085}`, context-path `/ms-workflow` (y soporte en raíz `/api/v1/workflows/...`).
  - `ms-poliza-electronica`: puerto `${APP_PORT:8084}`, context-path `/ms-poliza-electronica` (y soporte en `/api/v1/...`).
- Métricas Prometheus:
  - `/actuator/health`, `/actuator/info`, `/actuator/prometheus` expuestos y etiquetados con `application: ms-workflow` y `application: ms-poliza-electronica`.

### 3.6 Despliegue en Windows Server y Pipelines GitHub Actions
Siguiendo el estándar de `C:\workspace\ms-pagos\.github\workflows\ci-dev.yml`:
- Compilación en `ubuntu-latest` con Java 21 (`actions/setup-java@v4`, `temurin`), ejecución de `mvn clean verify -Dspring.profiles.active=test -e`.
- Despliegue en runner `self-hosted` Windows (`C:\apps\ms-workflow` y `C:\apps\ms-poliza-electronica`), detención del servicio Windows (`net stop`), respaldo rotativo de los últimos 6 JARs en `backup\`, copia del nuevo JAR, arranque del servicio (`sc start`) y verificación de salud contra `/actuator/health`.

---

## 4. Estándares Corporativos de Frontend Identificados (`poliza-electronica`)

### 4.1 Consumo de `@rassini/rassini-ui` y Layout Corporativo
- Se instala localmente el paquete oficial más reciente del workspace: `rassini-rassini-ui-0.0.13.tgz` (bajo `@rassini/rassini-ui`).
- Estructura visual estándar:
  - Shell principal `<rui-shell [menu]="menuItems()" (logout)="onLogout()">` con barra superior corporativa, selector de contexto/BU, perfil de usuario y navegación lateral.
  - En cada vista interna: `<app-page-header [title]="..." [subtitle]="..." icon="pi pi-...">`, `<app-page-toolbar>` (cuando aplica) y `<app-page-content>`.
  - Componentes globales en raíz: `<app-app-loader>`, `<app-app-toast>`, `<app-app-confirm-dialog>`.

### 4.2 Manejo de Sesión, Expiración, Cierre de Sesión, Guards e Interceptores
Se implementan de forma integrada los estándares de `@rassini/rassini-ui` (`SDK_DEMO` y `app-flow`):
1. **Autenticación OIDC / Token Bridge**:
   - Soporta el flujo corporativo OIDC + PKCE (`/callback` con `AuthenticationService.handleCallback`) **y** la recepción de token desde el Portal de Empleados (`?token=...`) o sesión activa, además de un selector rápido de perfil/rol en modo `local`/`dev` para facilitar las pruebas de extremo a extremo de todos los carriles del proceso BPMN (`Solicitante`, `Jefe CC`, `Contraloría`, `Dirección`, `Autorización Especial`).
2. **Verificación de Expiración y Cierre de Sesión**:
   - Validación de claim `exp` del JWT con tolerancia de seguridad.
   - Si el token expira o el backend responde `401 Unauthorized`, se limpia el almacenamiento de sesión (`sessionStorage`/`localStorage`) y se redirige a la vista `<rui-session-closed>` (`/logout`), desde donde el usuario puede volver al Portal de Empleados.
3. **Guards e Interceptores**:
   - `authGuard` / `rassiniAuthGuard`: protege todas las rutas autenticadas.
   - `roleGuard`: valida permisos por rol en rutas específicas.
   - `authTokenInterceptor`: adjunta `Authorization: Bearer <token>`, `X-Application-Code: POLIZA_ELECTRONICA` y `X-Correlation-Id` a todas las peticiones hacia `ms-poliza-electronica` y `ms-workflow`.

### 4.3 Ambientes, IIS (`web.config`) y GitHub Actions
- Archivos de ambiente en `src/environments/`:
  - `environment.ts` (`local`), `environment.dev.ts` (`dev`), `environment.qa.ts` (`qa`), `environment.prod.ts` (`prod`).
- Configuraciones de compilación en `angular.json`: `local`, `dev`, `qa`, `prod` y `production`.
- `public/web.config` incluido en el build y generado en el pipeline `.github/workflows/ci-dev.yml` con la regla `Angular Routes` de URL Rewrite hacia `/index.html` para IIS.

---

## 5. Decisiones de Diseño para la Fase 1 y Registro de Dependencias Externas

1. **Separación Estricta de Dominios (`ms-workflow` vs `ms-poliza-electronica`)**:
   - `ms-workflow` **no contiene ninguna tabla ni clase** referente a requisiciones, cotizaciones, proveedores, partidas presupuestales o facturas. Solo conoce definiciones BPMN (` EVALUACION_PROVEEDORES`, etc.), aplicaciones autorizadas (`workflow_app_registry`), instancias correlacionadas (`workflow_instance_link`), tareas humanas/automáticas de Flowable, bitácora de auditoría (`workflow_audit_log`) y notificaciones de workflow (`workflow_notification`).
   - `ms-poliza-electronica` gestiona las entidades de negocio de Póliza Electrónica (Requisiciones, Contratos, Proveedores Potenciales, Cotizaciones, Extracciones IA, Evaluaciones Técnicas, Matrices Comparativas, Partidas Presupuestales, Justificaciones de Excepción/Selección en PDF) y se comunica con `ms-workflow` vía REST.
2. **Consistencia Eventual y Patrón Transactional Outbox**:
   - `ms-poliza-electronica` incluye la tabla `outbox_events` (`id`, `aggregate_type`, `aggregate_id`, `event_type`, `idempotency_key`, `payload`, `status`, `attempts`, `max_attempts`, `next_attempt_at`, `last_error`, `correlation_id`, `created_at`, `processed_at`).
   - Cuando una operación de negocio requiere iniciar o avanzar el workflow y `ms-workflow` no está disponible temporalmente, el evento queda persistido transaccionalmente en `outbox_events` (estado `PENDING`/`RETRY`) y la requisición queda marcada con `workflow_sync_status = PENDING_SYNC`, evitando pérdida de información. Un procesador programado (`OutboxProcessorScheduler`) y un endpoint de reintento sincronizan los eventos pendientes con clave de idempotencia (`idempotencyKey`), y `ms-workflow` garantiza que no se dupliquen instancias para la misma combinación `(applicationCode, processDefinitionKey, businessEntityType, businessEntityId)` activa.
3. **Extracción de Cotizaciones y Contratos mediante OpenAI**:
   - En los proyectos de referencia no existía cliente de OpenAI implementado. Se diseña en `ms-poliza-electronica` el servicio `OpenAiDocumentExtractionService` que:
     - Extrae el texto de los archivos PDF cargados (usando Apache PDFBox, p. ej. las cotizaciones reales en `polizaElectronica/ejemplos cotizaciones/`).
     - Si se configura `OPENAI_API_KEY` (`app.openai.api-key`), invoca la API de OpenAI (`POST https://api.openai.com/v1/chat/completions` con `response_format: { type: "json_object" }`) para extraer estructuradamente:
       - **Contrato**: `precio`, `condicionesComerciales`, `diasCredito`, `montoIva`, `moneda`, `proveedorNombre`, `rfc`, `vigencia`.
       - **Cotización**: `rfc`, `precio`, `tiempoEntrega`, `condicionesComerciales`, `diasCredito`, `montoIva`, `cumplimientoFiscalLegal`, `moneda`, `proveedorNombre`.
     - Si `OPENAI_API_KEY` no está configurada en el entorno local o de pruebas aisladas (sandbox sin salida a internet), utiliza un analizador heurístico determinista sobre el texto extraído del PDF (capaz de extraer montos, IVA, RFC, tiempos de entrega y condiciones de las cotizaciones reales de prueba de Rassini como Solcomp/CATO, Eclipse/Cisco, etc.) e informa claramente el modo de extracción (`OPENAI_API` vs `LOCAL_PDF_PARSER`), evitando cualquier bloqueo operativo.
4. **Catálogo de Presupuestos y Centros de Costos**:
   - Se reutiliza el esquema y datos semilla reales de centros de costos y presupuestos de Rassini identificados en `POLIZA-ELECTRONICA-BACKEND` (`9079 - Gcia TI y Telecom`, `9010 - Gastos Especiales`, `8045 - RRHH`, etc.), permitiendo seleccionar o crear partidas presupuestales y validar automáticamente si el monto seleccionado excede o no existe presupuesto disponible.
5. **Generación de Formato de Justificación de Proveedor (PDF)**:
   - La última actividad del flujo de Evaluación de Proveedores (`Genera Formato Justificación de Proveedor PDF`) genera un documento PDF formal descargable con toda la trazabilidad de la requisición, matriz comparativa, evaluación técnica/comercial, partida presupuestal y firmas/sellos de autorización (Especial, Jefe CC, Contraloría, Dirección) registradas en el workflow.
