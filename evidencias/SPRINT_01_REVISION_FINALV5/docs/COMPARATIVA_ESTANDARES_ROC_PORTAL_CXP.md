# Comparativa de Estándares: `ROC_PortalCxP/front` vs `poliza-electronica`

**Proyecto de referencia oficial:** `C:\workspace\ROC_PortalCxP\front`  
**Ramas consultadas en `ROC_PortalCxP`:** `main` y `dev` (idénticas, sin diferencias: `git diff main..dev --stat` vacío).  
**Últimos commits consultados en `ROC_PortalCxP` (`main` / `dev`):**
- `1977f16` — `Merge pull request #86 from amoralesg-dev/qa`
- `9343099` — `Merge pull request #85 from amoralesg-dev/dev`
- `c079383` — `eliminar enmascaramiento`
- `31dd365` — `fix(security): validate callback redirect against environment allowedApiOrigins`

*(Nota: la rama `main-legacy` / `dev-legacy` corresponde a la versión anterior previa a OIDC y no se utiliza como referencia).*

---

## Tabla Comparativa Técnica

| Aspecto | Archivo de referencia (`ROC_PortalCxP` `main`/`dev`) | Implementación en `ROC_PortalCxP` | Implementación en `poliza-electronica` | Diferencias / Correcciones realizadas |
|---|---|---|---|---|
| **Librería corporativa** | `front/package.json#L25` | `"@rassini/rassini-ui": "file:rassini-rassini-ui-0.0.13.tgz"` | `"@rassini/rassini-ui": "file:../employee-portal-ui/rassini-rassini-ui-0.0.13.tgz"` | Alineado a la versión `0.0.13`. |
| **Angular / PrimeNG / Vitest** | `front/package.json#L17-L42` | Angular `^21.2.0`, PrimeNG `^21.1.9`, `@primeuix/themes: ^2.0.3`, Vitest `^4.0.8` | Angular `^21.2.0`, PrimeNG `^21.1.9`, `@primeuix/themes: ^2.0.3`, Vitest `^4.0.8` | Alineado. |
| **Internacionalización (`i18n`)** | `front/src/app/app.config.ts#L34-L42` | `provideTranslateService({ lang: 'es', fallbackLang: 'es' })` + `provideTranslateHttpLoader({ prefix: './assets/i18n/', suffix: '.json' })` | Agregado `@ngx-translate/core: ^18.0.0` y `@ngx-translate/http-loader: ^18.0.0` en `package.json` y `app.config.ts`. | **Corregido** en `poliza-electronica/src/app/app.config.ts`. |
| **Autenticación corporativa (OIDC + PKCE)** | `front/src/app/app.config.ts#L45-L47`, `front/src/app/config/oidc.config.ts` | `provideRassiniCorporate({ oidc: CXP_OIDC_CONFIG })` (`applicationCode: 'MS_PAGOS'`, `clientId: 'ms-pagos-client'`, `scope: 'openid profile email roles permissions business_units'`) | `provideRassiniCorporate({ oidc: POLIZA_OIDC_CONFIG })` (`applicationCode: 'POLIZA_ELECTRONICA'`, `clientId: 'poliza-electronica-client'`) | **Corregido**: eliminado `AuthTokenService`, interceptor propio y autologin demo; creada `oidc.config.ts`. |
| **Callback OIDC y validación Open Redirect** | `front/src/app/components/callback/callback.component.ts` | `CallbackComponent` valida `isTrustedRedirectOrigin()` contra `environment.allowedApiOrigins` antes de redirigir | `CallbackComponent` creado en `src/app/components/callback/callback.component.ts` con la misma validación contra `allowedApiOrigins`. | **Corregido**. |
| **Guards y Protección de Rutas** | `front/src/app/app.routes.ts#L59-L63` | `canActivate: [rassiniAuthGuard]`, `canActivateChild: [rassiniAuthGuard]`, rutas `/callback`, `/logout`, `/access-denied` | `rassiniAuthGuard` + `rassiniPermissionGuard` con `data: { permission: 'POLIZA_*' }`, rutas `/callback`, `/logout`, `/access-denied`. | **Corregido**: eliminado `authGuard` local con autologin. |
| **Acceso Denegado (`403`)** | `front/src/app/components/access-denied/access-denied.component.ts` | `AccessDeniedComponent` usando `PageHeaderComponent` y `PageContentComponent` de `rassini-ui` | `AccessDeniedComponent` creado en `src/app/components/access-denied/access-denied.component.ts`. | **Corregido**. |
| **Logout y BFCache** | `front/src/app/components/logout/logout.component.ts` | `<rui-session-closed (returnClick)="goToEmployeePortal()">`, limpia storage, invoca `corporateAuth.logout(false)` y redirige a `employeePortalUrl/auth/login?oidc_logout=1` | `LogoutComponent` actualizado en `src/app/pages/logout/logout.component.ts` replicando el comportamiento exacto. | **Corregido**. |
| **Shell y Menús Dinámicos** | `front/src/app/layout/shell-layout.component.ts` | `<rui-shell [menu]="menuTree()" (logout)="onLogout()">`, `NavigationService.loadNavigation('MS_PAGOS')` | `<rui-shell [menu]="menuTree()" (logout)="onLogout()">`, `NavigationService.loadNavigation('POLIZA_ELECTRONICA')`. | **Alineado**. |
| **Ambientes y Despliegue IIS / CI** | `front/src/environments/environment*.ts`, `.github/workflows/ci-dev.yml` | `environment.ts`, `environment.dev.ts`, `environment.qa.ts`, `environment.prod.ts`, `web.config` IIS, GitHub Actions (`npm install`, `npm run build:*`) | Mismos 4 archivos de ambiente, `public/web.config` y `.github/workflows/ci-dev.yml`. | **Alineado**. |
