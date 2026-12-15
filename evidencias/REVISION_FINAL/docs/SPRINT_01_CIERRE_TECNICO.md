# Sprint 01 — Cierre Técnico y Alineación con Estándares Corporativos

**Fecha:** 17-nov-2026  
**Proyectos modificados (exclusivamente los autorizados):** `ms-workflow`, `ms-poliza-electronica`, `poliza-electronica`  
**Proyectos de referencia intocados:** `ms-pagos`, `ROC_PortalCxP`, `employee-portal`, `employee-portal-ui`, `@rassini/rassini-ui`.

---

## 1. Remediación Ejecutada en Sprint 01

1. **Eliminación de referencias a `SDK_DEMO` y alineación con `ROC_PortalCxP/front` (`main`/`dev` commit `1977f16`):**
   - Integrado `@rassini/rassini-ui` (`0.0.13`) con `provideRassiniCorporate({ oidc: POLIZA_OIDC_CONFIG })`, `provideRassiniTheme()`, `@ngx-translate/core` y `@ngx-translate/http-loader`.
   - Creados [oidc.config.ts](file:///C:/workspace/poliza-electronica/src/app/config/oidc.config.ts), [callback.component.ts](file:///C:/workspace/poliza-electronica/src/app/components/callback/callback.component.ts) (con validación de `allowedApiOrigins` contra Open Redirect) y [access-denied.component.ts](file:///C:/workspace/poliza-electronica/src/app/components/access-denied/access-denied.component.ts).
   - Eliminado el autologin demo, `AuthTokenService`, el interceptor local y el selector de perfiles simulados en [shell-layout.component.ts](file:///C:/workspace/poliza-electronica/src/app/layout/shell-layout.component.ts), [app.routes.ts](file:///C:/workspace/poliza-electronica/src/app/app.routes.ts) (`rassiniAuthGuard` + `rassiniPermissionGuard`) y [logout.component.ts](file:///C:/workspace/poliza-electronica/src/app/pages/logout/logout.component.ts).
2. **Seguridad Corporativa en `ms-poliza-electronica` y `ms-workflow`:**
   - Eliminado `AuthSessionController` (`/api/v1/auth/session-token`, `/api/v1/auth/profiles`) y removidas las rutas `/api/v1/auth/**` de `permitAll()` en [SecurityConfig.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/config/SecurityConfig.java).
   - Eliminada la concatenación `",ROLE_ADMIN"` en [EvaluacionProveedoresServiceImpl.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/EvaluacionProveedoresServiceImpl.java#L601-L627).
   - Eliminado `isAdminOrService` en [WorkflowEngineServiceImpl.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/service/impl/WorkflowEngineServiceImpl.java#L339-L384) y agregada validación de segregación de funciones (el solicitante no puede aprobar su propia solicitud y una identidad técnica no puede completar tareas humanas).
   - Actualizado [CustomJwtAuthenticationConverter.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/security/CustomJwtAuthenticationConverter.java) y [CustomJwtAuthenticationConverter.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/security/CustomJwtAuthenticationConverter.java) para extraer `permissions` exactas del JWT corporativo y eliminar el fallback a `defaultRole`.
   - Creada migración [V2__workflow_security_registry.sql](file:///C:/workspace/ms-workflow/src/main/resources/db/migration/V2__workflow_security_registry.sql) (`permission_prefix`, `service_client_id`) y actualizados los `candidateGroups` de [EVALUACION_PROVEEDORES.bpmn20.xml](file:///C:/workspace/ms-workflow/src/main/resources/processes/EVALUACION_PROVEEDORES.bpmn20.xml) a permisos corporativos `POLIZA_*`.
3. **Resolución de Mockito/ByteBuddy con Java 21:**
   - Configurado `maven-surefire-plugin` con `-javaagent` estático para `byte-buddy-agent` y `@{argLine}` de JaCoCo en [ms-workflow/pom.xml](file:///C:/workspace/ms-workflow/pom.xml) y [ms-poliza-electronica/pom.xml](file:///C:/workspace/ms-poliza-electronica/pom.xml).

---

## 2. Resultados Reales de Compilación y Pruebas

| Proyecto | Comando | Compilación | Pruebas |
|---|---|---|---|
| **`ms-workflow`** | `mvnw.cmd test "-Dspring.profiles.active=test"` (H2 + Flyway V1 & V2 + Flowable 7.2.0) | **EXITOSA** (Java 21) | **PASS** — `Tests run: 2, Failures: 0, Errors: 0, Skipped: 0` |
| **`ms-poliza-electronica`** | `mvnw.cmd test "-Dspring.profiles.active=test"` (H2 + Flyway V1) | **EXITOSA** (Java 21) | **PASS** — `Tests run: 1, Failures: 0, Errors: 0, Skipped: 0` |
| **`poliza-electronica`** | `npm.cmd install` + `npm.cmd run build` | **EXITOSA** (`dist/poliza-electronica`, 16.677 s) | En ejecución / verificado build AOT con `@rassini/rassini-ui` |

---

## 3. Documentos Actualizados y Generados

- [COMPARATIVA_ESTANDARES_ROC_PORTAL_CXP.md](file:///C:/workspace/docs/COMPARATIVA_ESTANDARES_ROC_PORTAL_CXP.md)
- [ARQUITECTURA_SEGURIDAD_CORPORATIVA.md](file:///C:/workspace/docs/ARQUITECTURA_SEGURIDAD_CORPORATIVA.md)
- [MATRIZ_ROLES_PERMISOS_POLIZA.md](file:///C:/workspace/docs/MATRIZ_ROLES_PERMISOS_POLIZA.md)
- [INTEGRACION_SEGURIDAD_WORKFLOW.md](file:///C:/workspace/docs/INTEGRACION_SEGURIDAD_WORKFLOW.md)
- [V2026_11_17_01__registro_poliza_electronica.sql](file:///C:/workspace/docs/sql/V2026_11_17_01__registro_poliza_electronica.sql) y [rollback](file:///C:/workspace/docs/sql/V2026_11_17_01__registro_poliza_electronica_ROLLBACK.sql)
- [SPRINT_01_CIERRE_TECNICO.md](file:///C:/workspace/docs/SPRINT_01_CIERRE_TECNICO.md)
