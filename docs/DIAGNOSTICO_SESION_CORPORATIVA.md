# Diagnóstico de Sesión Corporativa (`JSESSIONID` + OIDC + Proxy Local)

**Fecha:** 18-nov-2026  
**Escenario analizado:** Navegación SSO desde `employee-portal-ui` (`http://localhost:4205`) hacia `poliza-electronica` (`http://localhost:4206`) usando `employee-portal` (`http://localhost:8083`).

---

## 1. Cadena de Peticiones y Manejo de `JSESSIONID`

1. **Login en Portal de Empleados (`4205 -> proxy -> 8083`):**
   - `employee-portal-ui` envía `POST http://localhost:4205/employee-portal/api/v1/auth/login` (y `POST /api/v1/auth/mfa/verify` si el usuario tiene MFA).
   - `employee-portal` (`8083`) autentica al usuario, guarda el `SecurityContext` en `HttpSession` y responde `Set-Cookie: JSESSIONID=<id>; Path=/employee-portal; HttpOnly; SameSite=Lax`.
   - En RFC 6265, las cookies en `localhost` **no se aíslan por puerto**, por lo que `http://localhost:8083/employee-portal/oauth2/authorize` recibe la misma cookie `JSESSIONID` siempre que:
     - El navegador haya completado el flujo de login/MFA en `8083` (sin reiniciar `8083` después del login, ya que las sesiones HTTP están en memoria de Tomcat).
     - No exista otra cookie `JSESSIONID` con distinto `Path` o de una sesión previa.
2. **Redirección a `/oauth2/authorize` (`8083`):**
   - En el log real de `employee-portal` (`task-8979.log`, líneas `1926-1929` y `3669-3672`), la petición `GET /employee-portal/oauth2/authorize?response_type=code&client_id=poliza-electronica-client&redirect_uri=http%3A%2F%2Flocalhost%3A4206%2Fcallback...` llegó **sin sesión autenticada** (antes de completar el login MFA), por lo que Spring Security ejecutó `LoginUrlAuthenticationEntryPoint` y redirigió a `http://localhost:4205/employee-portal/auth/login`.
3. **CORS en `/oauth2/token`:**
   - Resuelto mediante `APP_CORS_ALLOWED_ORIGINS=http://localhost:4200,http://localhost:4205,http://localhost:4206` en el arranque local de `employee-portal` (`8083`), verificado con `OPTIONS /employee-portal/oauth2/token` -> `HTTP 200`, `Access-Control-Allow-Origin: http://localhost:4206`.

## 2. Conclusión del Diagnóstico

- **Infraestructura local:** Requería (a) proxy `--proxy-config` en `employee-portal-ui:4205` hacia `8083`, (b) `SPRING_DATASOURCE_URL=jdbc:mysql://localhost:3306/iam`, (c) `MFA_ENCRYPTION_KEY` de `launch.json`, (d) `OIDC_ISSUER=http://localhost:8083/employee-portal` y (e) `APP_CORS_ALLOWED_ORIGINS` incluyendo `4206`. Todo ello ya está activo en la ejecución local.
- **Diferencia menor en código de `poliza-electronica` (pendiente de autorización):** incorporar `provideDynamicBaseHref()` (`context-path.service.ts`) y la normalización de `externalUrl` del mismo origen en `shell-layout.component.ts` para paridad total con `ROC_PortalCxP`.
