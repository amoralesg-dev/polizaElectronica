# Arquitectura de Seguridad Corporativa Rassini — Análisis de lo existente

**Sprint:** 01 — Revisión de arquitectura corporativa de roles y permisos
**Fecha:** 17-nov-2026
**Alcance:** solo lectura. No se modificó el Portal de Empleados, el Authorization Server, `ms-pagos`, `ROC_PortalCxP` ni `@rassini/rassini-ui`. No se ejecutó ningún script.

> [!IMPORTANT]
> Todos los nombres de tablas, columnas, claims y endpoints de este documento salen del código fuente del workspace. Donde algo no se pudo comprobar, se marca como **PENDIENTE DE VERIFICAR**.

---

## 1. Mapa de componentes

| Componente | Ruta | Rol real |
|---|---|---|
| Portal de Empleados (backend) | `C:\workspace\employee-portal` | **IAM central + Authorization Server OAuth2/OIDC** (Spring Authorization Server), administración de usuarios, aplicaciones, roles, permisos, menús y unidades de negocio. Context path `/employee-portal`. |
| Portal de Empleados (frontend) | `C:\workspace\employee-portal-ui` | Consola administrativa (usuarios, roles, permisos, menús, aplicaciones, BU) y lanzador SSO de aplicaciones satélite. |
| `iam-service` | `C:\workspace\iam-service` | Prototipo legado (solo `users`/`roles`, login sin JWT). **No es la fuente de verdad.** |
| `@rassini/rassini-ui` 0.0.13 | Código fuente: `C:\workspace\sakai-ng\projects\rassini-ui`; paquete: `employee-portal-ui\rassini-rassini-ui-0.0.13.tgz` | Cliente OIDC con PKCE (`provideRassiniCorporate`), guards, interceptor, directivas, menús dinámicos, shell y logout. |
| `ms-pagos` | `C:\workspace\ms-pagos` | Backend de Pagos. **Hoy no valida JWT** (ver §6). |
| `ROC_PortalCxP/front` | `C:\workspace\ROC_PortalCxP\front` | Frontend de Pagos. **Hoy usa un login local temporal** (ver §6). |
| `SDK_DEMO` | `C:\workspace\SDK_DEMO` | **Única aplicación satélite del workspace que integra por completo el modelo corporativo** (OIDC + PKCE + guards + menús dinámicos + logout). |

---

## 2. Modelo entidad-relación de seguridad (esquema `iam`)

```mermaid
erDiagram
    users ||--o{ user_roles : tiene
    roles ||--o{ user_roles : asignado
    roles ||--o{ role_permissions : agrupa
    permissions ||--o{ role_permissions : otorgado
    applications ||--o{ permissions : posee
    applications ||--o{ menus : posee
    permissions ||--o{ permission_menu : habilita
    menus ||--o{ permission_menu : visible_por
    menus ||--o{ menu_parameters : parametriza
    applications ||--o{ oauth_clients : expone
    oauth_clients ||--o{ oauth_client_redirect_uris : autoriza
    users ||--o{ user_business_unit : pertenece
    business_units ||--o{ user_business_unit : agrupa
```

| Tabla | Columnas relevantes | Evidencia |
|---|---|---|
| `users` | `id`, `username` (UQ), `email` (UQ), `password_hash`, `enabled`, `force_password_change`, `has_all_business_units`, `mfa_enabled`, `mfa_required`, `mfa_secret`, `mfa_enabled_at`, `created_at`, `updated_at` | [UserEntity.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/entity/UserEntity.java#L15-L94), [schema.sql](file:///C:/workspace/employee-portal/schema.sql#L198-L214) |
| `applications` | `id`, `code` (UQ, VARCHAR 50), `name`, `description`, `active`, `client_id`, `client_secret`, `redirect_uri`, `is_internal` | [ApplicationEntity.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/entity/ApplicationEntity.java#L8-L55), [schema.sql](file:///C:/workspace/employee-portal/schema.sql#L25-L35) |
| `roles` | `id`, `code` (UQ, **VARCHAR 50**), `name`, `description`, `created_at`. **No tiene `application_id`.** | [RoleEntity.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/entity/RoleEntity.java#L13-L57), [schema.sql](file:///C:/workspace/employee-portal/schema.sql#L146-L154) |
| `permissions` | `id`, `code` (UQ global, **VARCHAR 100**), `description`, `application_id` (FK, NOT NULL), `created_at` | [PermissionEntity.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/entity/PermissionEntity.java#L14-L61), [schema.sql](file:///C:/workspace/employee-portal/schema.sql#L109-L119) |
| `user_roles` | PK (`user_id`, `role_id`) | [schema.sql](file:///C:/workspace/employee-portal/schema.sql#L181-L188) |
| `role_permissions` | PK (`role_id`, `permission_id`) | [schema.sql](file:///C:/workspace/employee-portal/schema.sql#L129-L136) |
| `menus` | `code` (UQ), `label`, `route`, `icon`, `parent_id`, `order_index`, `application_id`, `target_type` (`INTERNO`/`EXTERNO`), `external_url`, `open_in_new_tab`, `app_type`, `auth_type` (`NONE`/`SSO_IAM`/`OIDC`/`CREDENCIALES_PROPIAS`) | [schema.sql](file:///C:/workspace/employee-portal/schema.sql#L67-L82), [migration_menus_sso.sql](file:///C:/workspace/employee-portal/src/main/resources/db/migration_menus_sso.sql#L17-L35) |
| `permission_menu` | PK (`permission_id`, `menu_id`) | [schema.sql](file:///C:/workspace/employee-portal/schema.sql#L92-L99) |
| `oauth_clients` | `client_id` (UQ), `client_secret`, `client_name`, `application_id`, `client_authentication_methods`, `authorization_grant_types`, `scopes`, `require_proof_key`, `require_authorization_consent`, `access_token_time_to_live_seconds`, `refresh_token_time_to_live_seconds`, `reuse_refresh_tokens`, `enabled` | [OauthClientEntity.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/oauth2/entity/OauthClientEntity.java#L13-L89) |
| `oauth_client_redirect_uris` | `oauth_client_id`, `uri`, `uri_type` (`REDIRECT`/`POST_LOGOUT`) | [OauthClientRedirectUriEntity.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/oauth2/entity/OauthClientRedirectUriEntity.java#L9-L45) |
| `oauth_jwk_keys` | `key_id`, `algorithm` (RS256), `public_key_pem`, `private_key_encrypted`, `status` (`ACTIVE`/`ROTATING`/`RETIRED`) | [OauthJwkKeyEntity.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/oauth2/entity/OauthJwkKeyEntity.java#L9-L63) |
| `business_units` / `user_business_unit` | `code` (preserva ceros: `0111`, `09`…), `parent_id`; puente usuario–BU | [schema.sql](file:///C:/workspace/employee-portal/schema.sql#L45-L57), [schema.sql](file:///C:/workspace/employee-portal/schema.sql#L164-L171) |

### Hallazgos clave del modelo

1. **Los roles son globales**; la pertenencia a una aplicación se da **por los permisos** (`permissions.application_id`). Por eso los códigos de rol deben llevar prefijo de aplicación para evitar colisiones (patrón ya usado: `CXP_USER`).
2. **`permissions.code` es único a nivel global** → también se prefija (`CXP_ACCESS`, `SDK_DEMO_ACCESS`).
3. **No existe tabla de centros de costo en `iam`.** Lo único organizacional es `business_units`. El centro de costos es un dato de negocio de Póliza (`cat_centro_costo` en [V1__poliza_evaluacion_schema.sql](file:///C:/workspace/ms-poliza-electronica/src/main/resources/db/migration/V1__poliza_evaluacion_schema.sql#L7-L15)).

---

## 3. Convenciones de nombres (obtenidas del código)

| Elemento | Convención | Ejemplos reales |
|---|---|---|
| `applications.code` | `UPPER_SNAKE_CASE` | `EMPLOYEE_PORTAL`, `MS_PAGOS`, `SDK_DEMO` |
| `oauth_clients.client_id` | `kebab-case` + `-client` | `ms-pagos-client`, `sdk-demo-client` |
| `roles.code` | `UPPER_SNAKE_CASE`, sin `ROLE_` (Spring lo antepone en [CustomUserDetails.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/security/CustomUserDetails.java#L27)) | `ADMIN`, `CXP_USER` (existe también `ROLE_DEMO` como excepción histórica) |
| `permissions.code` | `<APP|MODULO>_<ACCION>` | `CXP_ACCESS`, `SDK_DEMO_ACCESS`, `USER_READ`, `BU_VIEW` |
| `menus.code` | `<APP>_<PANTALLA>` | `SDK_DEMO_ROOT`, `SDK_DEMO_HOME` |

Fuente: [iam-permission-authorization.md](file:///C:/workspace/employee-portal-ui/.agents/rules/iam-permission-authorization.md#L38-L57), [SDK_DEMO_PROVISIONING_PLAN.md](file:///C:/workspace/employee-portal/SDK_DEMO_PROVISIONING_PLAN.md#L233-L317).

---

## 4. Authorization Server y JWT

### 4.1 Emisores

| Emisor | Algoritmo | Uso | Evidencia |
|---|---|---|---|
| Spring Authorization Server (OIDC) | **RS256** con llaves en `oauth_jwk_keys` | **Aplicaciones satélite** (Pagos, SDK_DEMO, Póliza) | [AuthorizationServerConfig.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/oauth2/config/AuthorizationServerConfig.java#L25-L155), [JpaJwkSourceService.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/oauth2/service/JpaJwkSourceService.java#L28-L117) |
| `JwtService` (login directo) | HMAC (jjwt) | Solo la consola del Portal de Empleados (`/api/v1/auth/login`) | [JwtService.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/security/JwtService.java#L16-L110) |

### 4.2 Endpoints (issuer = `https://<host>/employee-portal`)

`/.well-known/openid-configuration`, `/oauth2/authorize`, `/oauth2/token`, `/oauth2/jwks`, `/userinfo`, `/connect/logout` ([AuthorizationServerConfig.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/oauth2/config/AuthorizationServerConfig.java#L41-L51)). Menús: `GET /api/v1/auth/me` ([http-navigation.adapter.ts](file:///C:/workspace/sakai-ng/projects/rassini-ui/src/lib/corporate/services/http-navigation.adapter.ts#L15-L28)).

### 4.3 Claims del access token / id token

Inyectados por [RassiniOAuth2TokenCustomizer.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/oauth2/service/RassiniOAuth2TokenCustomizer.java#L59-L68):

| Claim | Tipo | Contenido |
|---|---|---|
| `iss`, `sub` (username), `aud` (client_id), `exp`, `iat`, `jti`, `scope` | estándar | Spring Authorization Server |
| `userId`, `employeeId` | Long / String | `users.id` |
| `email` | String | `users.email` |
| `roles` | `List<String>` | `roles.code` **sin prefijo `ROLE_`** |
| `permissions` | `List<String>` | `permissions.code` consolidados de todos los roles |
| `businessUnits` | `List<{id,code,name}>` | BU asignadas |
| `hasAllBusinessUnits` | Boolean | `users.has_all_business_units` |
| `bu` | String | códigos de BU separados por coma |

> [!WARNING]
> **El token NO se filtra por aplicación.** Ni el customizer ni [AccessContextServiceImpl.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/service/impl/AccessContextServiceImpl.java#L56-L119) restringen roles/permisos por `client_id`. Un token emitido para `poliza-electronica-client` traerá también los permisos de Pagos y del Portal. **Consecuencia de diseño:** cada consumidor debe evaluar únicamente los permisos de su propio prefijo (`POLIZA_…`) y nunca roles genéricos como `ADMIN`.

**Scopes** por defecto del cliente: `openid,profile,email,roles,permissions,business_units` ([OauthClientEntity.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/oauth2/entity/OauthClientEntity.java#L50-L52)). Son scopes OIDC de consentimiento, **no** permisos de negocio.

### 4.4 Validación del token

- Los resource servers deben validar firma RS256 contra `/oauth2/jwks`, `iss` y `exp`. Referencia de validación: `SDK_DEMO/test-jwks-validation.mjs` y [GUIA_INTEGRACION_SSO_OIDC_RASSINI.md](file:///C:/workspace/employee-portal/docs/GUIA_INTEGRACION_SSO_OIDC_RASSINI.md).
- En el propio portal, [JwtAuthenticationFilter.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/security/JwtAuthenticationFilter.java#L26-L111) acepta HMAC y, si falla, RS256.

---

## 5. Frontend corporativo (`@rassini/rassini-ui`, modo corporativo)

| Pieza | Comportamiento | Evidencia |
|---|---|---|
| `provideRassiniCorporate(config)` | Registra `AuthenticationService`, `NavigationService`, `SessionBootstrapService`, interceptor; inicializa la sesión al arrancar | [corporate.provider.ts](file:///C:/workspace/sakai-ng/projects/rassini-ui/src/lib/corporate/providers/corporate.provider.ts#L15-L61) |
| Login | Authorization Code + **PKCE S256**, `state`, `nonce` | [authentication.service.ts](file:///C:/workspace/sakai-ng/projects/rassini-ui/src/lib/corporate/services/authentication.service.ts#L255-L360) |
| Almacenamiento | `sessionStorage` con llaves `rassini_<APP>_access_token` / `refresh_token` / `id_token` | [token-storage.adapter.ts](file:///C:/workspace/sakai-ng/projects/rassini-ui/src/lib/corporate/storage/token-storage.adapter.ts#L68-L169) |
| Guards | `rassiniAuthGuard`, `rassiniRoleGuard`, `rassiniPermissionGuard`, `rassiniBusinessUnitGuard` | [rassini-corporate.guards.ts](file:///C:/workspace/sakai-ng/projects/rassini-ui/src/lib/corporate/guards/rassini-corporate.guards.ts#L5-L84) |
| Interceptor | Bearer solo hacia `allowedApiOrigins`; 403 → `/access-denied`; 401 → refresh single-flight → logout | [rassini-token.interceptor.ts](file:///C:/workspace/sakai-ng/projects/rassini-ui/src/lib/corporate/interceptors/rassini-token.interceptor.ts#L63-L135) |
| Directivas | `*rassiniHasRole`, `*rassiniHasPermission`, `*rassiniHasBusinessUnit` | [corporate.directives.ts](file:///C:/workspace/sakai-ng/projects/rassini-ui/src/lib/corporate/directives/corporate.directives.ts#L1-L159) |
| Menús dinámicos | `GET {issuer}/api/v1/auth/me` → `menus` (filtrados por `permission_menu`) | [navigation.service.ts](file:///C:/workspace/sakai-ng/projects/rassini-ui/src/lib/corporate/services/navigation.service.ts#L8-L99) |
| Logout | Construye `/connect/logout?id_token_hint&post_logout_redirect_uri&client_id` **antes** de limpiar el storage; protección BFCache | [authentication.service.ts](file:///C:/workspace/sakai-ng/projects/rassini-ui/src/lib/corporate/services/authentication.service.ts#L362-L419), [session-bootstrap.service.ts](file:///C:/workspace/sakai-ng/projects/rassini-ui/src/lib/corporate/services/session-bootstrap.service.ts#L35-L62) |
| Logout en el servidor | Invalida sesiones del usuario, borra `JSESSIONID`, redirige con `?oidc_logout=1` | [AuthorizationServerConfig.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/oauth2/config/AuthorizationServerConfig.java#L52-L126) |

> [!CAUTION]
> `hasRole()` del SDK devuelve `true` si el usuario tiene `ROLE_ADMIN` o `IAM_ADMIN`, y `hasPermission()` devuelve `true` con `IAM_ADMIN` ([authentication.service.ts](file:///C:/workspace/sakai-ng/projects/rassini-ui/src/lib/corporate/services/authentication.service.ts#L421-L432)). Esto **solo afecta la UI**. Es la razón por la que el backend nunca debe aplicar el mismo comodín en aprobaciones de negocio (ver la segregación de funciones en [MATRIZ_ROLES_PERMISOS_POLIZA.md](file:///C:/workspace/docs/MATRIZ_ROLES_PERMISOS_POLIZA.md)).

---

## 6. Modelo de seguridad de Pagos (referencia obligatoria)

### 6.1 Cómo está registrado Pagos en el Portal de Empleados

| Elemento | Valor | Evidencia |
|---|---|---|
| `applications.code` | `MS_PAGOS` ("Portal Pagos") | [MS-Pagos-SSO-Reference.md](file:///C:/workspace/employee-portal/docs/MS-Pagos-SSO-Reference.md#L9-L35), [OAuth2ServicesTest.java](file:///C:/workspace/employee-portal/src/test/java/com/rassini/employeeportal/oauth2/OAuth2ServicesTest.java#L50-L85) |
| `oauth_clients` | `ms-pagos-client`, cliente público (`none`), `authorization_code,refresh_token`, PKCE obligatorio | ídem |
| Redirect / post-logout URIs | **Hardcodeadas en Java** además de la tabla | [JpaRegisteredClientRepository.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/oauth2/service/JpaRegisteredClientRepository.java#L93-L108) |
| Rol | `CXP_USER` ("Cuentas por Pagar") | [migrate_cxp_users.sql](file:///C:/workspace/migrate_cxp_users.sql#L2-L4) |
| Permiso | `CXP_ACCESS` → `role_permissions` | [migrate_cxp_users.sql](file:///C:/workspace/migrate_cxp_users.sql#L6-L10) |
| Usuarios y BU | 14 usuarios con `CXP_USER` + `user_business_unit` | [migrate_cxp_users.sql](file:///C:/workspace/migrate_cxp_users.sql#L12-L86) |

### 6.2 Cómo se transmiten y validan hoy (estado real)

| Capa | Estado real | Evidencia |
|---|---|---|
| `ROC_PortalCxP/front` | Usa `rassini-ui` 0.0.8, **no usa `provideRassiniCorporate`**. Login local temporal contra `POST /usuarios/login`, guarda `auth_usuario`, `auth_bu`, `auth_rol` en `sessionStorage` | [app.config.ts](file:///C:/workspace/ROC_PortalCxP/front/src/app/app.config.ts#L26-L49), [login.component.ts](file:///C:/workspace/ROC_PortalCxP/front/src/app/components/login/login.component.ts#L28-L43), [auth.service.ts](file:///C:/workspace/ROC_PortalCxP/front/src/app/services/auth.service.ts#L31-L62) |
| `ms-pagos` | **No tiene `spring-boot-starter-security` ni resource server.** Sin `SecurityConfig` ni `@PreAuthorize`. Tabla propia `usuarios` con `rol` y `bu` | [pom.xml](file:///C:/workspace/ms-pagos/pom.xml#L26-L83), [Usuario.java](file:///C:/workspace/ms-pagos/src/main/java/com/rassini/pagos/entity/Usuario.java#L16-L49), [UsuarioServiceImpl.java](file:///C:/workspace/ms-pagos/src/main/java/com/rassini/pagos/service/impl/UsuarioServiceImpl.java#L25-L73) |

> [!IMPORTANT]
> **Conclusión sobre la referencia de Pagos.** Pagos está **registrado** en el IAM (aplicación, cliente OIDC, rol, permiso, usuarios y BU), y eso es lo que se toma como plantilla para el registro de Póliza. Pero su **runtime todavía no consume** el modelo corporativo (login local en el front, backend sin validación de JWT). Para la parte de runtime, la referencia que sí funciona de punta a punta en el workspace es **`SDK_DEMO`** ([app.config.ts](file:///C:/workspace/SDK_DEMO/src/app/app.config.ts#L13-L36), [app.routes.ts](file:///C:/workspace/SDK_DEMO/src/app/app.routes.ts#L32-L73)). Póliza va a seguir **el registro de Pagos y el runtime de SDK_DEMO**, sin inventar ningún mecanismo nuevo.

---

## 7. Estado actual de Póliza y ms-workflow frente al modelo corporativo

| # | Hallazgo | Severidad | Evidencia |
|---|---|---|---|
| H1 | `ms-poliza-electronica` y `ms-workflow` validan **HS256 con secreto local**, no RS256/JWKS del issuer corporativo | Crítica | `SecurityConfig.java` (ambos) líneas 83-89 |
| H2 | `AuthSessionController` **emite tokens propios** con cualquier rol (`/api/v1/auth/session-token`, `permitAll`) — es un IdP paralelo | Crítica | [AuthSessionController.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/controller/AuthSessionController.java#L74-L116) |
| H3 | Se agrega `",ROLE_ADMIN"` a los roles al completar tareas → evade el control de `candidateGroups` | Crítica | [EvaluacionProveedoresServiceImpl.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/EvaluacionProveedoresServiceImpl.java#L482) y #L508 |
| H4 | `ms-workflow` **confía en los headers `X-Acting-User` / `X-Acting-Roles` / `X-Cost-Center`** que envía el consumidor | Crítica | [ServiceApiKeyAuthenticationFilter.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/security/ServiceApiKeyAuthenticationFilter.java#L27-L81), [WorkflowServiceClient.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/client/WorkflowServiceClient.java#L48-L86) |
| H5 | `ms-workflow` exime de validación a `ROLE_ADMIN`/servicio (`isAdminOrService`) | Crítica | [WorkflowEngineServiceImpl.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/service/impl/WorkflowEngineServiceImpl.java#L314-L327) |
| H6 | El BPMN usa grupos candidatos `ROLE_SOLICITANTE`, `ROLE_JEFE_CC`… que **no existen en `iam`** | Alta | `EVALUACION_PROVEEDORES.bpmn20.xml` |
| H7 | El frontend de Póliza hace autologin con usuario demo y no usa `provideRassiniCorporate` | Alta | [auth.guard.ts](file:///C:/workspace/poliza-electronica/src/app/core/guards/auth.guard.ts#L16-L28) |
| H8 | `ejecutarAutorizacion` no valida rol vs etapa ni el centro de costos | Crítica | [EvaluacionProveedoresServiceImpl.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/EvaluacionProveedoresServiceImpl.java#L303-L370) |

La propuesta de corrección está en [INTEGRACION_SEGURIDAD_WORKFLOW.md](file:///C:/workspace/docs/INTEGRACION_SEGURIDAD_WORKFLOW.md) y la matriz en [MATRIZ_ROLES_PERMISOS_POLIZA.md](file:///C:/workspace/docs/MATRIZ_ROLES_PERMISOS_POLIZA.md).

---

## 8. Diagrama de secuencia: del login en el Portal a la autorización de una tarea

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuario (Jefe CC)
    participant EPUI as employee-portal-ui
    participant AS as employee-portal (IAM + Authorization Server)
    participant PUI as poliza-electronica (rassini-ui corporate)
    participant MSP as ms-poliza-electronica
    participant MSW as ms-workflow (Flowable)

    U->>EPUI: Login (usuario, password, MFA)
    EPUI->>AS: POST /api/v1/auth/login
    AS-->>EPUI: Sesión JSESSIONID + menús
    U->>EPUI: Clic en menú Póliza (auth_type=OIDC)
    EPUI->>PUI: Navega a /poliza-electronica
    PUI->>AS: GET /oauth2/authorize (client_id=poliza-electronica-client, PKCE S256)
    AS-->>PUI: 302 /callback?code&state (sesión SSO existente)
    PUI->>AS: POST /oauth2/token (code + code_verifier)
    AS-->>PUI: access_token RS256 (roles, permissions, businessUnits) + id_token
    PUI->>AS: GET /api/v1/auth/me
    AS-->>PUI: Menús filtrados por permission_menu
    U->>PUI: Aprobar requisición REQ-2026-0001
    PUI->>MSP: POST /requisiciones/{id}/autorizaciones (Bearer usuario)
    MSP->>AS: GET /oauth2/jwks (cacheado)
    MSP->>MSP: Valida firma, iss, exp; exige permiso POLIZA_EV_AUT_JEFE_CC, etapa=AUTORIZACION_JEFE_CC, CC del usuario, no es el solicitante
    MSP->>MSW: POST /tasks/{taskId}/complete (Authorization: Bearer usuario + X-Service-Api-Key)
    MSW->>MSW: 1) Autentica servicio consumidor (POLIZA_ELECTRONICA)
    MSW->>AS: GET /oauth2/jwks (cacheado)
    MSW->>MSW: 2) Valida JWT del usuario. 3) Proceso pertenece a la app del consumidor. 4) candidateGroup de la tarea está en permissions del usuario y lleva el prefijo de la app. 5) Reglas SoD
    MSW-->>MSP: 200 Tarea completada, siguiente actividad
    MSP-->>PUI: 200 Detalle actualizado
    U->>PUI: Cerrar sesión
    PUI->>AS: GET /connect/logout?id_token_hint&post_logout_redirect_uri
    AS-->>PUI: Invalida sesiones, redirige a /logout?oidc_logout=1
```
