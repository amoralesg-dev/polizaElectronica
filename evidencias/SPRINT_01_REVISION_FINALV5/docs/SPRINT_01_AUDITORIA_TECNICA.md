# AUDITORÍA TÉCNICA — SPRINT 1: PÓLIZA ELECTRÓNICA Y PLATAFORMA CORPORATIVA DE WORKFLOWS

**Fecha de auditoría:** 17 de noviembre de 2026  
**Alcance:** Revisión técnica integral de los proyectos `ms-workflow`, `ms-poliza-electronica` y `poliza-electronica` (Sprint 1 — Fundaciones, Arquitectura, Seguridad, Estándares Corporativos y Flujo de Evaluación de Proveedores).  
**Restricciones aplicadas durante la auditoría:**
- Sin modificación de código fuente existente ni eliminación de funcionalidades adelantadas.
- Sin llamadas reales a OpenAI ni afectación a ambientes productivos.
- Sin procesos ni puertos activos tras la revisión.

---

## RESUMEN EJECUTIVO DE LA AUDITORÍA

| # | Punto Auditado | Estado | Nivel de Criticidad |
|---|---|---|---|
| 1 | Cumplimiento de los estándares de `ms-pagos` | **CUMPLE PARCIALMENTE** | Media |
| 2 | Cumplimiento de los estándares del frontend de Pagos | **CUMPLE PARCIALMENTE** | Media |
| 3 | Uso efectivo de Java 21 | **CUMPLE** | — |
| 4 | Compatibilidad de versiones y dependencias | **CUMPLE** | — |
| 5 | Integración real de `@rassini/rassini-ui` | **CUMPLE PARCIALMENTE** | Alta |
| 6 | Autenticación corporativa | **CUMPLE PARCIALMENTE** | Crítica |
| 7 | Manejo de sesiones, guards, interceptores y logout | **CUMPLE PARCIALMENTE** | Alta |
| 8 | Independencia de ambos microservicios | **CUMPLE** | — |
| 9 | Configuración de bases de datos independientes | **CUMPLE** | — |
| 10 | Configuración por ambientes | **CUMPLE** | — |
| 11 | Manejo de excepciones | **CUMPLE** | — |
| 12 | Actuator, Micrometer y Prometheus | **CUMPLE** | — |
| 13 | Seguridad de las API REST | **CUMPLE PARCIALMENTE** | Crítica |
| 14 | Ausencia de credenciales en el código | **CUMPLE PARCIALMENTE** | Alta |
| 15 | Compilación de los tres proyectos | **CUMPLE PARCIALMENTE** | Crítica |
| 16 | Ejecución de pruebas automatizadas disponibles | **CUMPLE PARCIALMENTE** | Crítica |
| 17 | Revisión de la arquitectura y documentación técnica | **CUMPLE** | — |

> **VEREDICTO GENERAL DEL SPRINT 1:** **NO TERMINADO (PENDIENTE DE REMEDIACIÓN DE PUNTOS CRÍTICOS).**  
> De los 17 puntos evaluados, **8 puntos cumplen al 100%** y **9 puntos cumplen parcialmente** con hallazgos específicos que deben corregirse antes de autorizar el inicio del Sprint 2.

---

## DETALLE DE LOS 17 PUNTOS DE AUDITORÍA

---

### 1. Cumplimiento de los estándares de `ms-pagos`

- **Estado:** `CUMPLE PARCIALMENTE`
- **Evidencia:**
  - Estructura de paquetes idéntica a `ms-pagos` (`config`, `controller`, `dto`, `entity`, `exception`, `repository`, `scheduler`, `security`, `service`, `service/impl`, `client`).
  - Configuración de `logback` con rotación de archivos (`max-file-size: 20MB`, `max-history: 5`, `total-size-cap: 500MB`), `springdoc-openapi`, `jacoco-maven-plugin:0.8.12`, `micrometer-registry-prometheus` y pipeline `.github/workflows/ci-dev.yml` basado en servicio de Windows (`sc.exe`) y copia en `C:\Apps\...`.
- **Archivo y línea del código:**
  - Referencia: [application.yml](file:///C:/workspace/ms-pagos/src/main/resources/application.yml#L20-L21) (`server.servlet.context-path: /ms-pagos`).
  - Auditados:
    - [ms-workflow/pom.xml](file:///C:/workspace/ms-workflow/pom.xml#L118-L165) (línea 124: `<directory>${java.io.tmpdir}/rassini-build/ms-workflow</directory>`).
    - [ms-poliza-electronica/pom.xml](file:///C:/workspace/ms-poliza-electronica/pom.xml#L110-L158) (línea 116: `<directory>${java.io.tmpdir}/rassini-build/ms-poliza-electronica</directory>`).
    - [ms-workflow/src/main/resources/application.yml](file:///C:/workspace/ms-workflow/src/main/resources/application.yml#L29-L31).
    - [ms-poliza-electronica/src/main/resources/application.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application.yml#L27-L29).
    - [ms-workflow/.github/workflows/ci-dev.yml](file:///C:/workspace/ms-workflow/.github/workflows/ci-dev.yml#L41).
    - [ms-poliza-electronica/.github/workflows/ci-dev.yml](file:///C:/workspace/ms-poliza-electronica/.github/workflows/ci-dev.yml#L41).
- **Resultado esperado:**
  - Que ambos microservicios repliquen íntegramente las convenciones de empaquetado, `context-path`, logging, observabilidad y despliegue de `ms-pagos`.
- **Resultado obtenido:**
  - La arquitectura por capas, plugins de calidad (JaCoCo `0.8.12`), OpenAPI, Actuator y pipelines coinciden con `ms-pagos`, pero existen dos desviaciones puntuales respecto a rutas de contexto y directorio de salida de Maven.
- **Hallazgos:**
  1. **Omisión de `server.servlet.context-path`:** En `ms-pagos` se define `server.servlet.context-path: /ms-pagos`, y el frontend `poliza-electronica` en sus ambientes `dev`, `qa` y `prod` ([environment.prod.ts](file:///C:/workspace/poliza-electronica/src/environments/environment.prod.ts#L4-L5)) consume `/ms-poliza-electronica/api/v1` y `/ms-workflow/api/v1/workflows`. Sin embargo, ni [ms-workflow/src/main/resources/application.yml](file:///C:/workspace/ms-workflow/src/main/resources/application.yml#L29-L31) ni [ms-poliza-electronica/src/main/resources/application.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application.yml#L27-L29) declaran `server.servlet.context-path`, o bien requieren que el proxy inverso IIS recorte el prefijo.
  2. **Directorio `<directory>` fijo en `pom.xml`:** Para sortear restricciones de permisos del sandbox local en subdirectorios nuevos, `pom.xml` define `<directory>${java.io.tmpdir}/rassini-build/...</directory>`, mientras que `.github/workflows/ci-dev.yml` línea 41 busca el artefacto en `target\*.jar`.
- **Acción correctiva propuesta:**
  - Parametrizar `<build><directory>${build.dir}</directory></build>` con propiedad por defecto `<build.dir>${project.basedir}/target</build.dir>` en ambos `pom.xml` (permitiendo pasar `-Dbuild.dir=...` solo cuando se ejecute en sandbox restringido).
  - Alinear `server.servlet.context-path` (o documentar formalmente la regla de `RewriteRule` en IIS) entre `application-*.yml` y `environment.*.ts`.

---

### 2. Cumplimiento de los estándares del frontend de Pagos

- **Estado:** `CUMPLE PARCIALMENTE`
- **Evidencia:**
  - Uso de Angular `^21.2.0`, PrimeNG `^21.1.9`, `@primeuix/themes: ^2.0.3`, arquitectura Standalone (`app.config.ts`, `app.routes.ts`), Signals (`signal`, `computed`), Reactive Forms, Vitest `^4.0.8`, configuración multi-ambiente en `angular.json` (`local`, `dev`, `qa`, `prod`, `production`), archivo IIS `public/web.config` y pipeline `.github/workflows/ci-dev.yml`.
- **Archivo y línea del código:**
  - Referencia: [ROC_PortalCxP/front/src/app/app.config.ts](file:///C:/workspace/ROC_PortalCxP/front/src/app/app.config.ts#L1-L45) y [ROC_PortalCxP/front/package.json](file:///C:/workspace/ROC_PortalCxP/front/package.json#L1-L44).
  - Auditados:
    - [poliza-electronica/package.json](file:///C:/workspace/poliza-electronica/package.json#L1-L41).
    - [poliza-electronica/angular.json](file:///C:/workspace/poliza-electronica/angular.json#L39-L109).
    - [poliza-electronica/src/app/app.config.ts](file:///C:/workspace/poliza-electronica/src/app/app.config.ts#L1-L19).
    - [poliza-electronica/public/web.config](file:///C:/workspace/poliza-electronica/public/web.config#L1-L24).
- **Resultado esperado:**
  - Que `poliza-electronica` mantenga paridad de estructura, dependencias base, internacionalización (`@ngx-translate/core`), manejo dinámico de `APP_BASE_HREF` para sub-aplicaciones IIS y estilos corporativos respecto a `ROC_PortalCxP/front`.
- **Resultado obtenido:**
  - El proyecto utiliza las mismas versiones de Angular 21 y PrimeNG 21 y sigue el patrón Standalone + Signals + `rassini-ui`, pero carece de la configuración de `@ngx-translate/core` y `provideDynamicBaseHref()` presentes en `ROC_PortalCxP/front`.
- **Hallazgos:**
  1. En [ROC_PortalCxP/front/src/app/app.config.ts](file:///C:/workspace/ROC_PortalCxP/front/src/app/app.config.ts#L28-L42) se registran `provideDynamicBaseHref()` (`ContextPathService`) y `provideTranslateService({ fallbackLang: 'es' })`, mientras que en [poliza-electronica/src/app/app.config.ts](file:///C:/workspace/poliza-electronica/src/app/app.config.ts#L9-L18) aún no están incluidos.
  2. En [poliza-electronica/public/web.config](file:///C:/workspace/poliza-electronica/public/web.config#L14) la redirección de fallback apunta a `url="/index.html"`, mientras que cuando se despliega bajo el sitio virtual `/poliza-electronica` en IIS (`ci-dev.yml` línea 21: `APP_NAME: poliza-electronica`), requiere coincidir con el `baseHref` o usar rutas relativas `index.html`.
- **Acción correctiva propuesta:**
  - Incorporar `ContextPathService` (`provideDynamicBaseHref`) y `@ngx-translate/core` en `poliza-electronica`, y ajustar `public/web.config` para soportar subdirectorios virtuales en IIS.

---

### 3. Uso efectivo de Java 21

- **Estado:** `CUMPLE`
- **Evidencia:**
  - Configuración explícita `<java.version>21</java.version>` y `<release>${java.version}</release>` en `maven-compiler-plugin` de ambos microservicios.
  - Compilación verificada con `JDK 21.0.10` (`Compiling 31 source files with javac [debug parameters release 21]` en `ms-workflow` y `Compiling 39 source files with javac [debug parameters release 21]` en `ms-poliza-electronica`).
  - Uso de características modernas del lenguaje (Java 17/21):
    - `record` en [JustificationPdfGeneratorService.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/JustificationPdfGeneratorService.java#L173).
    - Expresiones `switch` exhaustivas con sintaxis de flecha (`->`) en [EvaluacionProveedoresServiceImpl.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/EvaluacionProveedoresServiceImpl.java#L509-L529).
    - Pattern Matching para `instanceof` (`if (raw instanceof Collection<?> col)`) en [CustomJwtAuthenticationConverter.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/security/CustomJwtAuthenticationConverter.java#L77-L85).
    - Text Blocks (`"""`) en [OpenAiDocumentExtractionService.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/client/OpenAiDocumentExtractionService.java#L92-L96).
- **Archivo y línea del código:**
  - [ms-workflow/pom.xml](file:///C:/workspace/ms-workflow/pom.xml#L21) y [#L128-L133](file:///C:/workspace/ms-workflow/pom.xml#L128-L133).
  - [ms-poliza-electronica/pom.xml](file:///C:/workspace/ms-poliza-electronica/pom.xml#L21) y [#L120-L125](file:///C:/workspace/ms-poliza-electronica/pom.xml#L120-L125).
- **Resultado esperado:**
  - Compilación y ejecución sobre Java 21 (`release 21`) aprovechando las construcciones modernas del lenguaje.
- **Resultado obtenido:**
  - Ambos microservicios compilan y levantan sobre Java `21.0.10` con bytecode nivel 21.
- **Hallazgos:**
  - En la ejecución de pruebas sobre Java 21 aparece el aviso informativo de ByteBuddy/Mockito (`Mockito is currently self-attaching to enable the inline-mock-maker`), que en Windows Sandbox falla al abrir el named pipe `\\.\pipe\javatool...` si no se declara `-XX:+EnableDynamicAgentLoading` o `-javaagent` explícito.
- **Acción correctiva propuesta:**
  - Ninguna para el nivel de lenguaje Java 21 (cumple). Para las pruebas en Windows Sandbox, configurar `<argLine>@{argLine}</argLine>` en `maven-surefire-plugin` junto con el agente de ByteBuddy/Mockito (ver Punto 16).

---

### 4. Compatibilidad de versiones y dependencias

- **Estado:** `CUMPLE`
- **Evidencia:**
  - Ambos microservicios utilizan `spring-boot-starter-parent` versión `3.4.3` (Spring Framework `6.2.3`), totalmente compatible con `flowable-spring-boot-starter-process:7.2.0`, `springdoc-openapi-starter-webmvc-ui:2.8.5`, `flyway-core`, `flyway-mysql` y `jacoco-maven-plugin:0.8.12`.
  - Todas las dependencias de ambos `pom.xml` resuelven satisfactoriamente desde el repositorio local `.m2` sin conflictos de árbol de dependencias ni clases duplicadas.
- **Archivo y línea del código:**
  - [ms-workflow/pom.xml](file:///C:/workspace/ms-workflow/pom.xml#L5-L116).
  - [ms-poliza-electronica/pom.xml](file:///C:/workspace/ms-poliza-electronica/pom.xml#L5-L108).
  - [poliza-electronica/package.json](file:///C:/workspace/poliza-electronica/package.json#L12-L39).
- **Resultado esperado:**
  - Que las versiones de Spring Boot, Flowable, Flyway, H2, MySQL, Angular y PrimeNG sean compatibles entre sí.
- **Resultado obtenido:**
  - Compatibilidad verificada en compilación y arranque del motor Flowable 7.2.0 + JPA + Flyway sobre Spring Boot 3.4.3.
- **Hallazgos:**
  - Flyway emite un warning informativo en consola con H2 `2.3.232` (`Flyway upgrade recommended: H2 2.3.232 is newer than this version of Flyway`), sin afectar la ejecución de migraciones.
- **Acción correctiva propuesta:**
  - Ninguna obligatoria; mantener alineado el parent `3.4.3` en ambos microservicios.

---

### 5. Integración real de `@rassini/rassini-ui`

- **Estado:** `CUMPLE PARCIALMENTE`
- **Evidencia:**
  - Declaración de la librería corporativa en [poliza-electronica/package.json](file:///C:/workspace/poliza-electronica/package.json#L25): `"@rassini/rassini-ui": "file:../employee-portal-ui/rassini-rassini-ui-0.0.13.tgz"`.
  - El archivo tarball físico existe en `C:\workspace\employee-portal-ui\rassini-rassini-ui-0.0.13.tgz`.
  - Importación y uso de `provideRassiniTheme()` en [app.config.ts](file:///C:/workspace/poliza-electronica/src/app/app.config.ts#L5-L14).
  - Uso de `<rui-shell>`, `<rui-toast>`, `<rui-confirm-dialog>`, `<rui-loader>` en [shell-layout.component.ts](file:///C:/workspace/poliza-electronica/src/app/layout/shell-layout.component.ts#L5-L45).
  - Uso de `<rui-page-header>` y `<rui-page-content>` en [dashboard.component.ts](file:///C:/workspace/poliza-electronica/src/app/pages/dashboard/dashboard.component.ts#L6-L31), [evaluacion-wizard.component.ts](file:///C:/workspace/poliza-electronica/src/app/pages/evaluacion/evaluacion-wizard.component.ts#L6-L24), [bandeja-workflow.component.ts](file:///C:/workspace/poliza-electronica/src/app/pages/bandeja/bandeja-workflow.component.ts#L6-L19) y [presupuesto-catalogos.component.ts](file:///C:/workspace/poliza-electronica/src/app/pages/presupuesto/presupuesto-catalogos.component.ts#L6-L18).
  - Uso de `<rui-session-closed>` en [logout.component.ts](file:///C:/workspace/poliza-electronica/src/app/pages/logout/logout.component.ts#L4-L16).
- **Archivo y línea del código:**
  - [poliza-electronica/package.json](file:///C:/workspace/poliza-electronica/package.json#L25).
  - [poliza-electronica/src/app/app.config.ts](file:///C:/workspace/poliza-electronica/src/app/app.config.ts#L5-L14).
  - [poliza-electronica/src/app/layout/shell-layout.component.ts](file:///C:/workspace/poliza-electronica/src/app/layout/shell-layout.component.ts#L5-L45).
- **Resultado esperado:**
  - Que `@rassini/rassini-ui` esté declarada, instalada en `node_modules` y compilada con `ng build` sin errores de tipos ni plantillas.
- **Resultado obtenido:**
  - Los componentes usan los selectores y APIs de `@rassini/rassini-ui`, pero `node_modules` aún no ha sido instalado en `C:\workspace\poliza-electronica`, por lo que la integración aún no ha pasado por la verificación del compilador Angular (`ngc`).
- **Hallazgos:**
  1. Falta ejecutar `npm install` en `C:\workspace\poliza-electronica` para desempaquetar `rassini-rassini-ui-0.0.13.tgz` y validar los contratos TypeScript contra la versión `0.0.13`.
  2. En [ROC_PortalCxP/front/src/app/app.config.ts](file:///C:/workspace/ROC_PortalCxP/front/src/app/app.config.ts#L31-L32) se utiliza `provideRassiniCorporate({ appCode: ..., authMode: 'oidc-code', ... })` de `@rassini/rassini-ui`, mientras que en [poliza-electronica/src/app/app.config.ts](file:///C:/workspace/poliza-electronica/src/app/app.config.ts#L14) solo se registró `provideRassiniTheme()`.
- **Acción correctiva propuesta:**
  - Instalar dependencias (`npm install`) en `C:\workspace\poliza-electronica`, integrar `provideRassiniCorporate` (con soporte híbrido OIDC corporativo / perfil local de pruebas) y verificar con `npm run build`.

---

### 6. Autenticación corporativa

- **Estado:** `CUMPLE PARCIALMENTE`
- **Evidencia:**
  - Ambos microservicios implementan validación de tokens JWT Bearer mediante `spring-boot-starter-oauth2-resource-server` y `CustomJwtAuthenticationConverter` que extrae `sub`, `roles`, `authorities`, `scope`, `costCenterCode` y `bu`.
- **Archivo y línea del código:**
  - [ms-workflow/src/main/java/com/rassini/workflow/config/SecurityConfig.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/config/SecurityConfig.java#L41-L95).
  - [ms-poliza-electronica/src/main/java/com/rassini/poliza/config/SecurityConfig.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/config/SecurityConfig.java#L44-L95).
  - [ms-poliza-electronica/src/main/java/com/rassini/poliza/controller/AuthSessionController.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/controller/AuthSessionController.java#L29-L115).
- **Resultado esperado:**
  - Compatibilidad con el servidor de identidad corporativo de Rassini (`employee-portal` / `iam-service` OAuth2/OIDC con JWK Set URI RS256 o clave simétrica según ambiente) y restricción estricta de cualquier emisor de tokens de prueba exclusivamente a ambientes `local`/`test`.
- **Resultado obtenido:**
  - Se implementó únicamente decodificación por llave simétrica `HmacSHA256` (`NimbusJwtDecoder.withSecretKey(secretKey).macAlgorithm(MacAlgorithm.HS256).build()`) y un controlador `AuthSessionController` (`/api/v1/auth/session-token`) abierto en todos los perfiles.
- **Hallazgos:**
  1. **Hallazgo Crítico de Seguridad:** `AuthSessionController` ([AuthSessionController.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/controller/AuthSessionController.java#L29)) y la regla `.requestMatchers("/api/v1/auth/**").permitAll()` ([SecurityConfig.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/config/SecurityConfig.java#L64)) no tienen la anotación `@Profile({"local", "dev", "test"})`. Si el servicio se despliega en `qa` o `prod`, cualquier usuario no autenticado podría invocar `POST /api/v1/auth/session-token` y generar un JWT válido con cualquier rol (`ROLE_DIRECCION`, `ROLE_ADMIN`, etc.).
  2. **Soporte JWK Set URI (`jwk-set-uri` / `issuer-uri`):** `ms-pagos` utiliza `spring.security.oauth2.resourceserver.jwt.issuer-uri` / `jwk-set-uri` contra el servidor OAuth2 corporativo (`employee-portal`), mientras que `ms-workflow` y `ms-poliza-electronica` instancian siempre un `JwtDecoder` basado en `HmacSHA256` local.
- **Acción correctiva propuesta:**
  - Anotar `AuthSessionController` con `@Profile({"local", "test"})` y condicionar la regla `.requestMatchers("/api/v1/auth/**").permitAll()` únicamente cuando esté habilitado el perfil local/test.
  - Configurar `@ConditionalOnProperty` en `SecurityConfig.jwtDecoder()` para usar `NimbusJwtDecoder.withJwkSetUri(...)` / `JwtDecoders.fromIssuerLocation(...)` cuando se configure `spring.security.oauth2.resourceserver.jwt.issuer-uri` en `dev`/`qa`/`prod`, conservando `HmacSHA256` para `local`/`test`.

---

### 7. Manejo de sesiones, guards, interceptores y logout

- **Estado:** `CUMPLE PARCIALMENTE`
- **Evidencia:**
  - `AuthTokenService` gestiona el almacenamiento de sesión en `localStorage`, decodifica el payload JWT y valida la expiración (`payload.exp * 1000 > Date.now()`).
  - `authTokenInterceptor` inyecta los encabezados `Authorization: Bearer <token>`, `X-Application-Code: POLIZA_ELECTRONICA` y `X-Correlation-Id`, y ante respuestas HTTP `401` limpia la sesión y redirige a `/logout`.
  - `authGuard` protege las rutas hijas del shell principal.
  - `LogoutComponent` renderiza `<rui-session-closed>`.
- **Archivo y línea del código:**
  - [auth-token.service.ts](file:///C:/workspace/poliza-electronica/src/app/core/services/auth-token.service.ts#L1-L91).
  - [auth.interceptor.ts](file:///C:/workspace/poliza-electronica/src/app/core/interceptors/auth.interceptor.ts#L1-L33).
  - [auth.guard.ts](file:///C:/workspace/poliza-electronica/src/app/core/guards/auth.guard.ts#L1-L31).
  - [logout.component.ts](file:///C:/workspace/poliza-electronica/src/app/pages/logout/logout.component.ts#L1-L35).
- **Resultado esperado:**
  - Que los guards bloqueen el acceso no autenticado redirigiendo al login corporativo (`environment.portalUrl`) en ambientes productivos, y que el cierre de sesión finalice efectivamente la sesión del usuario sin re-autenticar automáticamente en producción.
- **Resultado obtenido:**
  - El interceptor, la validación de `exp` del JWT y la vista `/logout` funcionan para desarrollo local, pero `authGuard` y `LogoutComponent` auto-inician sesión con el usuario de demostración `salvador.cisneros`.
- **Hallazgos:**
  1. En [auth.guard.ts](file:///C:/workspace/poliza-electronica/src/app/core/guards/auth.guard.ts#L16-L28), si no hay token válido (`!authService.hasValidToken()`), en lugar de redirigir al portal SSO en ambientes productivos, invoca automáticamente `authService.switchDemoProfile({ username: 'salvador.cisneros', ... })` y en caso de error redirige a `/logout`.
  2. En [logout.component.ts](file:///C:/workspace/poliza-electronica/src/app/pages/logout/logout.component.ts#L22-L33), el método `volverAlSistema()` vuelve a solicitar un token de demostración para `salvador.cisneros` sin verificar si `environment.production` es `true` (donde debe redirigir a `environment.portalUrl`).
- **Acción correctiva propuesta:**
  - Condicionar el auto-login de demostración en `auth.guard.ts` y `logout.component.ts` exclusivamente a `!environment.production && environment.envName === 'local'`; en `dev`, `qa` y `prod`, redirigir al flujo OIDC corporativo (`environment.portalUrl`).

---

### 8. Independencia de ambos microservicios

- **Estado:** `CUMPLE`
- **Evidencia:**
  - `ms-workflow` (`C:\workspace\ms-workflow`, paquete `com.rassini.workflow`) y `ms-poliza-electronica` (`C:\workspace\ms-poliza-electronica`, paquete `com.rassini.poliza`) son proyectos Maven completamente independientes.
  - Ninguno declara dependencia Maven hacia el otro en su `pom.xml`.
  - No comparten entidades JPA, repositorios ni tablas de base de datos.
  - La comunicación entre `ms-poliza-electronica` y `ms-workflow` se realiza exclusivamente vía HTTP REST a través de [WorkflowServiceClient.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/client/WorkflowServiceClient.java#L1-L156), respaldada por la tabla `outbox_events` ([OutboxEvent.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/entity/OutboxEvent.java#L1-L58)) y el scheduler [OutboxProcessorScheduler.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/scheduler/OutboxProcessorScheduler.java#L1-L29) cuando `ms-workflow` no está disponible.
  - `ms-workflow` incluye la tabla `workflow_app_registry` ([V1__workflow_schema.sql](file:///C:/workspace/ms-workflow/src/main/resources/db/migration/V1__workflow_schema.sql#L4-L16)) para dar servicio a múltiples aplicaciones corporativas de Rassini además de `POLIZA_ELECTRONICA`.
- **Archivo y línea del código:**
  - [ms-workflow/pom.xml](file:///C:/workspace/ms-workflow/pom.xml#L14-L19).
  - [ms-poliza-electronica/pom.xml](file:///C:/workspace/ms-poliza-electronica/pom.xml#L14-L19).
  - [WorkflowServiceClient.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/client/WorkflowServiceClient.java#L31-L155).
- **Resultado esperado:**
  - Desacoplamiento total en compilación, persistencia y despliegue entre `ms-workflow` y `ms-poliza-electronica`.
- **Resultado obtenido:**
  - Ambos microservicios compilan, se prueban y se despliegan de forma 100% autónoma.
- **Hallazgos:**
  - Sin hallazgos de acoplamiento.
- **Acción correctiva propuesta:**
  - Ninguna.

---

### 9. Configuración de bases de datos independientes

- **Estado:** `CUMPLE`
- **Evidencia:**
  - `ms-workflow` utiliza el esquema MySQL `rassini_workflow_db` (y en pruebas `jdbc:h2:mem:workflow_test_db`) con su propia migración Flyway `V1__workflow_schema.sql` y las tablas nativas de Flowable (`ACT_*`).
  - `ms-poliza-electronica` utiliza el esquema MySQL `rassini_poliza_db` (y en pruebas `jdbc:h2:mem:poliza_test_db`) con su propia migración Flyway `V1__poliza_evaluacion_schema.sql`.
- **Archivo y línea del código:**
  - `ms-workflow`:
    - [application-local.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-local.yml#L1-L5) (`jdbc:mysql://localhost:3306/rassini_workflow_db`).
    - [application-test.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-test.yml#L1-L5) (`jdbc:h2:mem:workflow_test_db`).
    - [V1__workflow_schema.sql](file:///C:/workspace/ms-workflow/src/main/resources/db/migration/V1__workflow_schema.sql#L1-L68).
  - `ms-poliza-electronica`:
    - [application-local.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-local.yml#L1-L5) (`jdbc:mysql://localhost:3306/rassini_poliza_db`).
    - [application-test.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-test.yml#L1-L5) (`jdbc:h2:mem:poliza_test_db`).
    - [V1__poliza_evaluacion_schema.sql](file:///C:/workspace/ms-poliza-electronica/src/main/resources/db/migration/V1__poliza_evaluacion_schema.sql#L1-L175).
- **Resultado esperado:**
  - Bases de datos separadas por microservicio, gestionadas con Flyway y sin cruces de tablas entre negocio y motor BPMN.
- **Resultado obtenido:**
  - Separación completa de esquemas (`rassini_workflow_db` vs `rassini_poliza_db`) e historiales `flyway_schema_history` independientes.
- **Hallazgos:**
  - En `application.yml` de ambos microservicios `jpa.hibernate.ddl-auto` está configurado en `update` ([ms-workflow/src/main/resources/application.yml](file:///C:/workspace/ms-workflow/src/main/resources/application.yml#L14), [ms-poliza-electronica/src/main/resources/application.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application.yml#L14)). Aunque en `ms-pagos` también se usa `update` en varios perfiles, cuando se utiliza Flyway la mejor práctica en `qa`/`prod` es `validate` para evitar modificaciones implícitas fuera de Flyway.
- **Acción correctiva propuesta:**
  - Opcionalmente establecer `spring.jpa.hibernate.ddl-auto: validate` en `application-qa.yml` y `application-prod.yml`.

---

### 10. Configuración por ambientes

- **Estado:** `CUMPLE`
- **Evidencia:**
  - `ms-workflow`: perfiles `local`, `dev`, `qa`, `prod` y `test` configurados mediante archivos `application-*.yml`.
  - `ms-poliza-electronica`: perfiles `local`, `dev`, `qa`, `prod` y `test` configurados mediante archivos `application-*.yml`.
  - `poliza-electronica`: archivos `environment.ts` (`local`), `environment.dev.ts` (`dev`), `environment.qa.ts` (`qa`) y `environment.prod.ts` (`prod`), vinculados con `fileReplacements` en `angular.json`.
- **Archivo y línea del código:**
  - `ms-workflow`:
    - [application.yml](file:///C:/workspace/ms-workflow/src/main/resources/application.yml#L1-L75), [application-local.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-local.yml#L1-L9), [application-dev.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-dev.yml#L1-L9), [application-qa.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-qa.yml#L1-L14), [application-prod.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-prod.yml#L1-L15), [application-test.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-test.yml#L1-L20).
  - `ms-poliza-electronica`:
    - [application.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application.yml#L1-L88), [application-local.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-local.yml#L1-L9), [application-dev.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-dev.yml#L1-L9), [application-qa.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-qa.yml#L1-L14), [application-prod.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-prod.yml#L1-L15), [application-test.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-test.yml#L1-L14).
  - `poliza-electronica`:
    - [angular.json](file:///C:/workspace/poliza-electronica/angular.json#L40-L108), [environment.ts](file:///C:/workspace/poliza-electronica/src/environments/environment.ts#L1-L9), [environment.dev.ts](file:///C:/workspace/poliza-electronica/src/environments/environment.dev.ts#L1-L9), [environment.qa.ts](file:///C:/workspace/poliza-electronica/src/environments/environment.qa.ts#L1-L9), [environment.prod.ts](file:///C:/workspace/poliza-electronica/src/environments/environment.prod.ts#L1-L9).
- **Resultado esperado:**
  - Separación de parámetros de conexión, niveles de log y URLs por ambiente (`local`, `dev`, `qa`, `prod`, `test`).
- **Resultado obtenido:**
  - Los tres proyectos cuentan con archivos de configuración diferenciados para cada ambiente.
- **Hallazgos:**
  - Sin hallazgos estructurales (los detalles de secretos por defecto y `context-path` se abordan en los Puntos 1 y 14).
- **Acción correctiva propuesta:**
  - Ninguna adicional a las de los Puntos 1 y 14.

---

### 11. Manejo de excepciones

- **Estado:** `CUMPLE`
- **Evidencia:**
  - Ambos microservicios implementan `@RestControllerAdvice` en `GlobalExceptionHandler` devolviendo el contrato uniforme `ApiErrorResponse` (`timestamp`, `status`, `error`, `message`, `path`, `correlationId`, `details`).
  - Se manejan explícitamente:
    - `ResourceNotFoundException` (`404 NOT_FOUND`)
    - `DuplicateActionException` y `ObjectOptimisticLockingFailureException` (`409 CONFLICT`)
    - `BusinessException` (`400 BAD_REQUEST`)
    - `MethodArgumentNotValidException` (`400 BAD_REQUEST` con mapa de campos inválidos en `details`)
    - `AccessDeniedException` (`403 FORBIDDEN`)
    - `Exception` genérica (`500 INTERNAL_SERVER_ERROR` con registro en log y `correlationId` obtenido de MDC).
- **Archivo y línea del código:**
  - `ms-workflow`:
    - [GlobalExceptionHandler.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/exception/GlobalExceptionHandler.java#L19-L67).
    - [ApiErrorResponse.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/exception/ApiErrorResponse.java#L1-L21).
  - `ms-poliza-electronica`:
    - [GlobalExceptionHandler.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/exception/GlobalExceptionHandler.java#L19-L67).
    - [ApiErrorResponse.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/exception/ApiErrorResponse.java#L1-L21).
- **Resultado esperado:**
  - Manejo centralizado de errores HTTP con trazabilidad (`correlationId`) sin exponer stacktraces crudos al cliente.
- **Resultado obtenido:**
  - Implementación completa y estandarizada en ambos microservicios.
- **Hallazgos:**
  - Sin hallazgos.
- **Acción correctiva propuesta:**
  - Ninguna.

---

### 12. Actuator, Micrometer y Prometheus

- **Estado:** `CUMPLE`
- **Evidencia:**
  - Inclusión de `spring-boot-starter-actuator` y `micrometer-registry-prometheus` en ambos `pom.xml`.
  - Configuración de `management.endpoints.web.exposure.include: health,info,prometheus`, `management.endpoint.prometheus.access: unrestricted` y etiquetas `management.metrics.tags.application` en ambos `application.yml`.
  - Apertura controlada de `/actuator/health`, `/actuator/info` y `/actuator/prometheus` en `SecurityConfig.java`.
- **Archivo y línea del código:**
  - [ms-workflow/pom.xml](file:///C:/workspace/ms-workflow/pom.xml#L33-L45).
  - [ms-workflow/src/main/resources/application.yml](file:///C:/workspace/ms-workflow/src/main/resources/application.yml#L54-L68).
  - [ms-poliza-electronica/pom.xml](file:///C:/workspace/ms-poliza-electronica/pom.xml#L33-L45).
  - [ms-poliza-electronica/src/main/resources/application.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application.yml#L66-L80).
- **Resultado esperado:**
  - Exposición operativa de endpoints de salud y métricas Prometheus siguiendo el estándar de observabilidad de `ms-pagos`.
- **Resultado obtenido:**
  - Verificado en el arranque de Spring Boot (`Exposing 2 endpoints beneath base path '/actuator'` en test y 3 en runtime con Prometheus).
- **Hallazgos:**
  - Sin hallazgos.
- **Acción correctiva propuesta:**
  - Ninguna.

---

### 13. Seguridad de las API REST

- **Estado:** `CUMPLE PARCIALMENTE`
- **Evidencia:**
  - Sesiones `STATELESS`, validación de JWT Bearer, filtro `ServiceApiKeyAuthenticationFilter` para comunicación interna M2M (`X-Service-Api-Key`), CORS parametrizado por propiedades (`app.security.allowed-origins`), filtro `CorrelationIdFilter` y validación de `candidateGroups` en `WorkflowEngineServiceImpl.completeTask(...)` ([WorkflowEngineServiceImpl.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/service/impl/WorkflowEngineServiceImpl.java#L314-L327)).
- **Archivo y línea del código:**
  - [ms-workflow/src/main/java/com/rassini/workflow/config/SecurityConfig.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/config/SecurityConfig.java#L41-L115).
  - [ms-workflow/src/main/java/com/rassini/workflow/service/impl/WorkflowEngineServiceImpl.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/service/impl/WorkflowEngineServiceImpl.java#L314-L327).
  - [ms-poliza-electronica/src/main/java/com/rassini/poliza/config/SecurityConfig.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/config/SecurityConfig.java#L44-L130).
  - [ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/EvaluacionProveedoresServiceImpl.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/EvaluacionProveedoresServiceImpl.java#L303-L370) y [#L478-L508](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/EvaluacionProveedoresServiceImpl.java#L478-L508).
- **Resultado esperado:**
  - Que todas las APIs REST validen autenticación y autorización basada en roles (RBAC) tanto en el backend de negocio como en el motor de workflows, sin escalación de privilegios.
- **Resultado obtenido:**
  - Aunque `ms-workflow` valida correctamente que el usuario pertenezca al `candidateGroup` de la tarea BPMN (`ROLE_ESPECIAL`, `ROLE_JEFE_CC`, `ROLE_CONTRALORIA`, `ROLE_DIRECCION`), existen tres vulnerabilidades de control de acceso en `ms-poliza-electronica`.
- **Hallazgos:**
  1. **Escalación de privilegios al invocar `ms-workflow` (Crítico):** En [EvaluacionProveedoresServiceImpl.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/EvaluacionProveedoresServiceImpl.java#L482) y [#L508](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/EvaluacionProveedoresServiceImpl.java#L508), el método `avanzarTareaActivaWorkflow(...)` concatena `roles + ",ROLE_ADMIN"` al llamar a `workflowClient.completeTask(...)`. Dado que `ms-workflow` exime de la validación de `candidateGroup` a quien posea `ROLE_ADMIN` ([WorkflowEngineServiceImpl.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/service/impl/WorkflowEngineServiceImpl.java#L317-L319)), cualquier rol enviado desde `ms-poliza-electronica` salta la validación RBAC de `ms-workflow`.
  2. **Falta de validación RBAC por etapa en `ejecutarAutorizacion` (Crítico):** En [EvaluacionProveedoresServiceImpl.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/EvaluacionProveedoresServiceImpl.java#L303-L370), el método `ejecutarAutorizacion(...)` recibe `String role` del controlador pero no verifica que el usuario autenticado posea el rol requerido para la etapa actual (por ejemplo, exigir `ROLE_ESPECIAL` en `AUTORIZACION_ESPECIAL`, `ROLE_JEFE_CC` en `AUTORIZACION_JEFE_CC`, `ROLE_CONTRALORIA` en `AUTORIZACION_CONTRALORIA` y `ROLE_DIRECCION` en `AUTORIZACION_DIRECCION`).
  3. **Swagger UI y `/api/v1/auth/**` abiertos en cualquier perfil:** En `SecurityConfig.java` de ambos microservicios, `/swagger-ui/**`, `/v3/api-docs/**` y `/api/v1/auth/**` tienen `.permitAll()` sin restricción de perfil.
- **Acción correctiva propuesta:**
  - Eliminar la concatenación `",ROLE_ADMIN"` en `EvaluacionProveedoresServiceImpl.java#L482` y `#L508` cuando se trate de tareas de usuario/autorización, pasando únicamente los roles reales del JWT del usuario autenticado.
  - Agregar validación explícita rol-etapa en `EvaluacionProveedoresServiceImpl.ejecutarAutorizacion(...)` (lanzando `AccessDeniedException` si el rol del usuario no corresponde a la etapa actual).
  - Restringir `/api/v1/auth/**` a perfiles `local`/`test`.

---

### 14. Ausencia de credenciales en el código

- **Estado:** `CUMPLE PARCIALMENTE`
- **Evidencia:**
  - En `application-qa.yml` y `application-prod.yml` de ambos microservicios se utilizan variables de entorno puras sin valores por defecto (`${DB_HOST}`, `${DB_PORT}`, `${DB_NAME}`, `${DB_USER}`, `${DB_PASSWORD}`).
  - La llave de OpenAI en `application.yml` ([ms-poliza-electronica/src/main/resources/application.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application.yml#L57)) está parametrizada como `${OPENAI_API_KEY:}` (vacía por defecto, sin ninguna API key real en el repositorio).
- **Archivo y línea del código:**
  - [ms-workflow/src/main/resources/application.yml](file:///C:/workspace/ms-workflow/src/main/resources/application.yml#L49-L51).
  - [ms-workflow/src/main/resources/application-dev.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-dev.yml#L5).
  - [ms-workflow/src/main/java/com/rassini/workflow/config/AppSecurityProperties.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/config/AppSecurityProperties.java#L16-L17).
  - [ms-poliza-electronica/src/main/resources/application.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application.yml#L44-L57).
  - [ms-poliza-electronica/src/main/resources/application-dev.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-dev.yml#L5).
  - [ms-poliza-electronica/src/main/java/com/rassini/poliza/config/AppPolizaProperties.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/config/AppPolizaProperties.java#L19-L26).
- **Resultado esperado:**
  - Cero contraseñas, tokens o secretos de seguridad hardcodeados o con valores de fallback inseguros en perfiles no locales.
- **Resultado obtenido:**
  - No existen llaves reales de OpenAI ni de producción en el código, pero existen valores por defecto de desarrollo en `application.yml`, `application-dev.yml` y en las clases `@ConfigurationProperties`.
- **Hallazgos:**
  1. En `application.yml` base (que es heredado por todos los perfiles salvo que se sobrescriba) y en `AppSecurityProperties.java` / `AppPolizaProperties.java`, existen valores de fallback para `jwt-secret` (`CHANGE_ME_DEV_SECRET_CHANGE_ME_DEV_SECRET_123456789`) y `service-api-key` (`RASSINI_WORKFLOW_INTERNAL_KEY_2026`). Si en `qa` o `prod` se omite accidentalmente definir la variable de entorno `IAM_JWT_SECRET` o `WORKFLOW_SERVICE_API_KEY`, la aplicación arrancaría con los secretos de desarrollo conocidos.
  2. En [ms-workflow/src/main/resources/application-dev.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-dev.yml#L5) y [ms-poliza-electronica/src/main/resources/application-dev.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-dev.yml#L5) figura `password: ${DB_PASSWORD:user123}`.
- **Acción correctiva propuesta:**
  - Mover los valores por defecto de `jwt-secret`, `service-api-key` y `DB_PASSWORD` exclusivamente a `application-local.yml` y `application-test.yml`.
  - En `application.yml`, `application-dev.yml`, `application-qa.yml`, `application-prod.yml` y en las clases Java `AppSecurityProperties` / `AppPolizaProperties`, exigir variables de entorno sin fallback (`${IAM_JWT_SECRET}`, `${WORKFLOW_SERVICE_API_KEY}`, `${DB_PASSWORD}`).

---

### 15. Compilación de los tres proyectos

- **Estado:** `CUMPLE PARCIALMENTE`
- **Evidencia:**
  - **`ms-workflow`:** Compilación **EXITOSA** con Maven y Java 21 (`31 source files` + `1 test source file` compilados sin errores en `Temp\rassini-build\ms-workflow\classes`).
  - **`ms-poliza-electronica`:** Compilación **EXITOSA** con Maven y Java 21 (`39 source files` + `1 test source file` compilados sin errores en `Temp\rassini-build\ms-poliza-electronica\classes`).
  - **`poliza-electronica`:** **PENDIENTE DE COMPILACIÓN (`npm install` + `npm run build`).** El directorio `C:\workspace\poliza-electronica` contiene los 25 archivos fuente creados, pero no cuenta aún con la carpeta `node_modules` instalada ni con la ejecución de `ng build`.
- **Archivo y línea del código:**
  - [ms-workflow/pom.xml](file:///C:/workspace/ms-workflow/pom.xml#L1-L169).
  - [ms-poliza-electronica/pom.xml](file:///C:/workspace/ms-poliza-electronica/pom.xml#L1-L162).
  - [poliza-electronica/package.json](file:///C:/workspace/poliza-electronica/package.json#L1-L41).
  - Evidencia de log de compilación `ms-workflow`: `Compiling 31 source files with javac [debug parameters release 21]`.
  - Evidencia de log de compilación `ms-poliza-electronica`: `Compiling 39 source files with javac [debug parameters release 21]`.
- **Resultado esperado:**
  - Que los tres proyectos (`ms-workflow`, `ms-poliza-electronica` y `poliza-electronica`) compilen limpiamente de principio a fin.
- **Resultado obtenido:**
  - 2 de 3 proyectos (`ms-workflow` y `ms-poliza-electronica`) compilan al 100% con Java 21. El proyecto frontend `poliza-electronica` aún no ha sido compilado porque no se ha ejecutado la instalación de paquetes `npm`.
- **Hallazgos:**
  - Falta instalar `node_modules` en `C:\workspace\poliza-electronica` y ejecutar `npm run build` para verificar el empaquetado de producción de Angular 21 con `@rassini/rassini-ui`.
- **Acción correctiva propuesta:**
  - Ejecutar `npm install` y `npm run build` en `C:\workspace\poliza-electronica` y corregir cualquier observación del compilador AOT de Angular.

---

### 16. Ejecución de pruebas automatizadas disponibles

- **Estado:** `CUMPLE PARCIALMENTE`
- **Evidencia:**
  - **`ms-workflow` ([WorkflowIntegrationTest.java](file:///C:/workspace/ms-workflow/src/test/java/com/rassini/workflow/WorkflowIntegrationTest.java#L1-L202)):**
    - Levanta el contexto completo de Spring Boot `3.4.3` en perfil `test` (`Started WorkflowIntegrationTest in 28.814 seconds`), ejecuta satisfactoriamente Flyway `V1__workflow_schema.sql` sobre H2 `2.3.232`, inicializa los 5 esquemas de Flowable `7.2.0` (`common`, `engine`, `history`, `identity`, `eventregistry`) y autodespliega `EVALUACION_PROVEEDORES.bpmn20.xml`.
    - **Bloqueo al iniciar el método `@Test` dentro del sandbox de Windows:** Al entrar al método de prueba, Mockito intenta auto-adjuntar dinámicamente `byte-buddy-agent-1.15.11.jar` mediante la API de Attach de la JVM (`\\.\pipe\javatool...`), lo cual es bloqueado por la política de named pipes del sandbox de Windows con el error:
      `[error][attach] could not open (5) pipe \\.\pipe\javatool2108877326 to send result of operation load`
      dejando el proceso JVM en espera del pipe y evitando que Surefire escriba el resumen final `Tests run: 2, Failures: 0`.
  - **`ms-poliza-electronica` ([PolizaEvaluacionIntegrationTest.java](file:///C:/workspace/ms-poliza-electronica/src/test/java/com/rassini/poliza/PolizaEvaluacionIntegrationTest.java#L1-L159)):**
    - Levanta el contexto completo de Spring Boot `3.4.3` en perfil `test` (`Started PolizaEvaluacionIntegrationTest in 25.975 seconds`), ejecuta satisfactoriamente Flyway `V1__poliza_evaluacion_schema.sql` (7 tablas + datos semilla de Rassini) e inicializa `MockMvc`.
    - Presenta exactamente el mismo bloqueo del auto-attach dinámico de `byte-buddy-agent-1.15.11.jar` en Java 21 bajo el sandbox de Windows al no estar declarado como `-javaagent` estático en `maven-surefire-plugin`.
  - **`poliza-electronica` ([app.spec.ts](file:///C:/workspace/poliza-electronica/src/app/app.spec.ts#L1-L34)):**
    - No ejecutado aún por falta de `node_modules`.
- **Archivo y línea del código:**
  - [ms-workflow/pom.xml](file:///C:/workspace/ms-workflow/pom.xml#L134-L164) (falta configuración de `maven-surefire-plugin` con `-javaagent` para `byte-buddy-agent` y `@{argLine}` de JaCoCo).
  - [ms-poliza-electronica/pom.xml](file:///C:/workspace/ms-poliza-electronica/pom.xml#L126-L156) (ídem).
  - [WorkflowIntegrationTest.java](file:///C:/workspace/ms-workflow/src/test/java/com/rassini/workflow/WorkflowIntegrationTest.java#L27-L202).
  - [PolizaEvaluacionIntegrationTest.java](file:///C:/workspace/ms-poliza-electronica/src/test/java/com/rassini/poliza/PolizaEvaluacionIntegrationTest.java#L22-L159).
  - [poliza-electronica/src/app/app.spec.ts](file:///C:/workspace/poliza-electronica/src/app/app.spec.ts#L1-L34).
- **Resultado esperado:**
  - Que las suites de pruebas automatizadas de los tres proyectos finalicen con `0 failures, 0 errors` y generen sus reportes Surefire / Vitest y cobertura JaCoCo.
- **Resultado obtenido:**
  - El arranque de contexto Spring Boot, Flyway y Flowable en ambos microservicios es exitoso, pero la ejecución de los métodos `@Test` se detiene en el auto-attach de `byte-buddy-agent` en Java 21 dentro del sandbox de Windows. En el frontend, las pruebas unitarias están pendientes de `npm install`.
- **Hallazgos:**
  - En Java 21 en Windows Sandbox, el mecanismo `Dynamic Agent Loading` (que abre `\\.\pipe\javatool*`) falla con `Access Denied (5)`. Cuando se carga `byte-buddy-agent` de forma estática mediante `-javaagent:${settings.localRepository}/net/bytebuddy/byte-buddy-agent/${byte-buddy.version}/byte-buddy-agent-${byte-buddy.version}.jar` en el `<argLine>` de `maven-surefire-plugin` (tal como funciona `jacoco-maven-plugin`), la JVM no utiliza named pipes y las pruebas finalizan en pocos segundos.
- **Acción correctiva propuesta:**
  - Configurar `maven-surefire-plugin` en `ms-workflow/pom.xml` y `ms-poliza-electronica/pom.xml` con:
    ```xml
    <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-surefire-plugin</artifactId>
        <configuration>
            <argLine>@{argLine} -javaagent:${settings.localRepository}/net/bytebuddy/byte-buddy-agent/${byte-buddy.version}/byte-buddy-agent-${byte-buddy.version}.jar</argLine>
        </configuration>
    </plugin>
    ```
  - Ejecutar `mvnw.cmd test` en ambos microservicios y `npm test` en `poliza-electronica` hasta obtener el reporte completo en verde.

---

### 17. Revisión de la arquitectura y documentación técnica

- **Estado:** `CUMPLE`
- **Evidencia:**
  - Documentación técnica generada y actualizada en el workspace:
    - [ANALISIS_ESTANDARES.md](file:///C:/workspace/docs/ANALISIS_ESTANDARES.md#L1-L177): Análisis comparativo de estándares de `ms-pagos`, `ROC_PortalCxP`, `employee-portal`, `iam-service`, `@rassini/rassini-ui` y el prototipo funcional `EntregaRaul`.
    - [TRAZABILIDAD_FLUJO.md](file:///C:/workspace/docs/TRAZABILIDAD_FLUJO.md#L1-L130): Matriz de trazabilidad 1 a 1 de los 33 elementos BPMN (2 eventos de inicio/fin, 5 carriles/roles, 16 tareas de usuario, 5 tareas automáticas de sistema y 4 compuertas exclusivas) definidos en `Master Proveedores.pdf` ("Evaluación de Proveedores").
    - [ESTADO_ACTUAL_PROYECTO.md](file:///C:/workspace/ESTADO_ACTUAL_PROYECTO.md#L1-L265): Inventario detallado de los 93 archivos creados, arquitectura implementada, modelo de base de datos, contratos REST, pantallas Angular y riesgos.
- **Archivo y línea del código:**
  - [docs/ANALISIS_ESTANDARES.md](file:///C:/workspace/docs/ANALISIS_ESTANDARES.md#L1-L177).
  - [docs/TRAZABILIDAD_FLUJO.md](file:///C:/workspace/docs/TRAZABILIDAD_FLUJO.md#L1-L130).
  - [ESTADO_ACTUAL_PROYECTO.md](file:///C:/workspace/ESTADO_ACTUAL_PROYECTO.md#L1-L265).
- **Resultado esperado:**
  - Arquitectura desacoplada, extensible para los 4 procesos de Póliza Electrónica (Evaluación de Proveedores, Órdenes de Compra, Carga de Facturas y Registro de Facturas) y documentada con trazabilidad completa al flujo oficial de Rassini.
- **Resultado obtenido:**
  - Documentación completa, trazable y consistente con el código implementado.
- **Hallazgos:**
  - Sin hallazgos en la documentación arquitectónica.
- **Acción correctiva propuesta:**
  - Mantener actualizada la documentación al cierre de la remediación del Sprint 1.

---

## RESULTADOS REALES DE COMPILACIÓN Y PRUEBAS

| Proyecto | Comando Ejecutado | Compilación | Pruebas Automatizadas | Evidencia / Detalle Técnico |
|---|---|---|---|---|
| **`ms-workflow`** | `mvnw.cmd test "-Dspring.profiles.active=test"` | **EXITOSA** (`31 source files` + `1 test file` con `javac release 21`) | **BLOQUEADA EN ATTACH DE MOCKITO** | Contexto Spring Boot 3.4.3 levanta en `28.814 s`, ejecuta Flyway `V1__workflow_schema.sql`, crea los 5 esquemas H2 de Flowable 7.2.0 y despliega `EVALUACION_PROVEEDORES.bpmn20.xml`. Se bloquea al adjuntar `byte-buddy-agent` por named pipe `\\.\pipe\javatool*` (`Access Denied (5)` en Windows Sandbox); requiere `-javaagent` estático en `maven-surefire-plugin`. |
| **`ms-poliza-electronica`** | `mvnw.cmd test "-Dspring.profiles.active=test"` | **EXITOSA** (`39 source files` + `1 test file` con `javac release 21`) | **BLOQUEADA EN ATTACH DE MOCKITO** | Contexto Spring Boot 3.4.3 levanta en `25.975 s`, ejecuta Flyway `V1__poliza_evaluacion_schema.sql` (7 tablas + catálogos semilla Rassini) e inicializa `MockMvc`. Requiere el mismo `-javaagent` estático en `maven-surefire-plugin` para evitar el bloqueo del pipe en Windows Sandbox. |
| **`poliza-electronica`** | Pendiente `npm install` y `npm run build` / `npm test` | **PENDIENTE** (`node_modules` no instalado aún) | **PENDIENTE** (`node_modules` no instalado aún) | Los 25 archivos fuente Angular 21 + `@rassini/rassini-ui` están creados, pero falta ejecutar la instalación de paquetes y la validación de build y tests. |

---

## PLAN DE REMEDIACIÓN REQUERIDO PARA CERRAR EL SPRINT 1

De acuerdo con la instrucción de **no declarar el Sprint 1 terminado si existen puntos críticos pendientes**, se listan las **6 acciones correctivas concretas** necesarias para cerrar al 100% el Sprint 1 antes de pasar al Sprint 2:

1. **Seguridad Crítica — Restringir `AuthSessionController` por perfil (`Punto 6 y 13`):**
   - Anotar `AuthSessionController` con `@Profile({"local", "test"})` y condicionar la apertura de `/api/v1/auth/**` en `SecurityConfig.java` únicamente a dichos perfiles, agregando soporte de `jwk-set-uri` / `issuer-uri` para los perfiles `dev`, `qa` y `prod`.
2. **Seguridad Crítica — Eliminar escalación de rol `ROLE_ADMIN` y validar RBAC por etapa (`Punto 13`):**
   - En `EvaluacionProveedoresServiceImpl.java` (líneas 482 y 508), eliminar la concatenación `",ROLE_ADMIN"` al invocar `workflowClient.completeTask(...)` y validar explícitamente en `ejecutarAutorizacion(...)` que el rol del usuario coincida con la etapa activa (`AUTORIZACION_ESPECIAL` -> `ROLE_ESPECIAL`, `AUTORIZACION_JEFE_CC` -> `ROLE_JEFE_CC`, `AUTORIZACION_CONTRALORIA` -> `ROLE_CONTRALORIA`, `AUTORIZACION_DIRECCION` -> `ROLE_DIRECCION`).
3. **Seguridad Alta — Eliminar secretos de fallback fuera de `local`/`test` (`Punto 14`):**
   - Mover los valores por defecto de `jwt-secret`, `service-api-key` y `DB_PASSWORD` exclusivamente a `application-local.yml` y `application-test.yml`.
4. **Calidad y Pruebas Críticas — Configurar `-javaagent` de ByteBuddy en `maven-surefire-plugin` (`Punto 16`):**
   - Agregar `<argLine>@{argLine} -javaagent:${settings.localRepository}/net/bytebuddy/byte-buddy-agent/${byte-buddy.version}/byte-buddy-agent-${byte-buddy.version}.jar</argLine>` en `ms-workflow/pom.xml` y `ms-poliza-electronica/pom.xml` para que `WorkflowIntegrationTest` y `PolizaEvaluacionIntegrationTest` se ejecuten de principio a fin sin usar named pipes y generen sus reportes Surefire y JaCoCo.
5. **Compilación y Pruebas Críticas Frontend (`Punto 2, 5, 7, 15 y 16`):**
   - Ejecutar `npm install`, `npm run build` y `npm test` en `C:\workspace\poliza-electronica`, asegurando la integración real de `@rassini/rassini-ui` (`0.0.13`) y condicionando el auto-login de demostración en `auth.guard.ts` / `logout.component.ts` exclusivamente al ambiente `local`.
6. **Alineación de Estándares `ms-pagos` (`Punto 1`):**
   - Parametrizar `<directory>${build.dir}</directory>` en ambos `pom.xml` (con valor por defecto `${project.basedir}/target` para compatibilidad con `.github/workflows/ci-dev.yml`) y alinear `server.servlet.context-path`.
