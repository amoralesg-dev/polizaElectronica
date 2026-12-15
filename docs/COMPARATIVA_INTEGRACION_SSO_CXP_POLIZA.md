# Comparativa Exhaustiva de Integración SSO: `ROC_PortalCxP/front` (`main`/`dev`) vs `poliza-electronica`

**Fecha:** 18-nov-2026  
**Referencia oficial:** `ROC_PortalCxP/front` (ramas `main` y `dev`, commit `1977f16`)  
**Aplicación auditada:** `poliza-electronica`

---

## 1. Tabla Comparativa Archivo por Archivo

| Componente | `ROC_PortalCxP/front` (`main`/`dev`) | `poliza-electronica` | ¿Resuelto por `@rassini/rassini-ui`? | Diferencia / Acción Propuesta |
|---|---|---|---|---|
| `package.json` | `@rassini/rassini-ui: file:rassini-rassini-ui-0.0.13.tgz`, `@ngx-translate/core: ^18.0.0`, `@ngx-translate/http-loader: ^18.0.0` | `@rassini/rassini-ui: file:../employee-portal-ui/rassini-rassini-ui-0.0.13.tgz`, `@ngx-translate/core: ^18.0.0`, `@ngx-translate/http-loader: ^18.0.0` | Sí | Alineado. |
| `app.config.ts` | `provideDynamicBaseHref()`, `provideRassiniTheme()`, `provideRassiniCorporate({ oidc: CXP_OIDC_CONFIG })`, `provideTranslateService` | `provideRassiniTheme()`, `provideRassiniCorporate({ oidc: POLIZA_OIDC_CONFIG })`, `provideTranslateService` | Sí (`provideRassiniCorporate`, `provideRassiniTheme`) | Falta `provideDynamicBaseHref()` (`context-path.service.ts`) para subcontextos IIS (`/poliza-electronica/`). |
| `oidc.config.ts` | `applicationCode: 'MS_PAGOS'`, `clientId: 'ms-pagos-client'`, `issuer: environment.oidcIssuer`, `redirectUri` dinámico | `applicationCode: 'POLIZA_ELECTRONICA'`, `clientId: 'poliza-electronica-client'`, `issuer: environment.oidcIssuer`, `redirectUri` dinámico | Sí (consume `CorporateOidcConfig`) | Alineado. |
| `app.routes.ts` | `/callback`, `/logout`, `/access-denied`, shell protegido con `rassiniAuthGuard` | `/callback`, `/logout`, `/access-denied`, shell protegido con `rassiniAuthGuard` + `rassiniPermissionGuard` | Sí (`rassiniAuthGuard`, `rassiniPermissionGuard`) | Alineado. |
| `callback.component.ts` | `CallbackComponent` valida `isTrustedRedirectOrigin()` contra `environment.allowedApiOrigins`, llama `corporateAuth.handleCallback(code, state)` | `CallbackComponent` replica la misma validación contra `allowedApiOrigins` y llama `corporateAuth.handleCallback(code, state)` | Parcial (`handleCallback` en SDK; validación de origen en app) | Alineado. |
| `shell-layout.component.ts` | `<rui-shell [menu]="menuTree()" (logout)="onLogout()">`, `NavigationService.loadNavigation('MS_PAGOS')`, normaliza `externalUrl` del mismo origen a ruta interna | `<rui-shell [menu]="menuTree()" (logout)="onLogout()">`, `NavigationService.loadNavigation('POLIZA_ELECTRONICA')` | Sí (`RassiniShell`, `NavigationService`) | Falta normalización de `externalUrl` del mismo origen en `mapCorporateMenusToRassiniItems` (propuesto). |
| `logout.component.ts` | `<rui-session-closed (returnClick)="goToEmployeePortal()">`, limpia storage, `corporateAuth.logout(false)` | `<rui-session-closed (returnClick)="goToEmployeePortal()">`, `corporateAuth.logout(false)` | Sí (`RassiniSessionClosedComponent`, `AuthenticationService.logout`) | Alineado. |
| Guards / Interceptores / PKCE / `state` / BFCache | Delegados 100% a `@rassini/rassini-ui` (`rassiniTokenInterceptor`, `SessionBootstrapService`) | Delegados 100% a `@rassini/rassini-ui` (`rassiniTokenInterceptor`, `SessionBootstrapService`) | **Sí, 100% en librería** | Sin reimplementación propia en `poliza-electronica`. |
