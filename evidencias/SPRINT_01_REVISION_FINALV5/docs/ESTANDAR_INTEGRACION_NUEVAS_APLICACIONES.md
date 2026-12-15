# Estándar Corporativo de Integración de Nuevas Aplicaciones (Rassini SSO / OIDC)

**Basado en:** `ROC_PortalCxP/front` (`main`/`dev`), `employee-portal`, `@rassini/rassini-ui` (`0.0.13`) y `ms-pagos`.

---

## 1. Checklist Obligatorio en IAM (`employee-portal`)
1. Registrar aplicación en `applications` (`UPPER_SNAKE_CASE`).
2. Registrar cliente OIDC público en `oauth_clients` (`<app>-client`, `none`, `authorization_code,refresh_token`, `require_proof_key=1`, scopes `openid,profile,email,roles,permissions,business_units`).
3. Registrar `REDIRECT` (`/callback`) y `POST_LOGOUT` (`/logout`) en `oauth_client_redirect_uris` para `local`, `dev`, `qa` y `prod`.
4. Registrar permisos con prefijo `<APP>_*` en `permissions`, roles en `roles`, relación `role_permissions`, menús `target_type='EXTERNO'`, `auth_type='OIDC'` en `menus` y `permission_menu`.

## 2. Checklist Obligatorio en Frontend Angular (`@rassini/rassini-ui`)
1. Instalar `@rassini/rassini-ui` (`0.0.13`), `@ngx-translate/core` y `@ngx-translate/http-loader`.
2. Configurar `provideDynamicBaseHref()`, `provideRassiniTheme()` y `provideRassiniCorporate({ oidc })` en `app.config.ts`.
3. Definir `oidc.config.ts` con `applicationCode`, `clientId`, `issuer`, `redirectUri`, `postLogoutRedirectUri` y `allowedApiOrigins`.
4. Configurar rutas `/callback` (`CallbackComponent` validando `allowedApiOrigins`), `/logout` (`LogoutComponent` con `<rui-session-closed>`), `/access-denied` (`AccessDeniedComponent`) y rutas protegidas con `rassiniAuthGuard` + `rassiniPermissionGuard`.
5. Usar `<rui-shell>` y `NavigationService.loadNavigation('<APP>')` en `ShellLayoutComponent` — **nunca** reimplementar PKCE, interceptores de token, guards ni almacenamiento propio.

## 3. Checklist Obligatorio en Backend (`Spring Boot 3 + Java 21`)
1. Configurar `spring-boot-starter-oauth2-resource-server` validando JWT RS256 contra `/oauth2/jwks` del issuer corporativo.
2. Extraer `permissions` del JWT como `GrantedAuthority` y autorizar siempre por permiso exacto (`@PreAuthorize("hasAuthority('<APP>_...')")`), nunca por `ROLE_ADMIN` ni `IAM_ADMIN`.
3. Mantener CORS habilitado en `employee-portal` para el puerto local de la nueva aplicación (`APP_CORS_ALLOWED_ORIGINS`).
