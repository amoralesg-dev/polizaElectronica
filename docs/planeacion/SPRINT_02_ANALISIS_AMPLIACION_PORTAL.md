# Sprint 2 — Análisis de Ampliación: Bandeja Corporativa y Notificaciones en Portal de Empleados

**Fecha:** 2026-11-30  
**Plan de referencia vigente:** `Paquete_Integral_Poliza_Rassini_10_Sprints` (10 sprints, `2026-11-16` a `2027-03-31`, 85 tareas, 992 h). *(Se excluye el plan legado de 16 sprints).*

---

## 1. Validación del Motor `ms-workflow` (Fase 1)

- **Estado operativo:** Validado en MySQL `8.0.45` (`rassini_workflow_s0201_test`, Flyway `V1`–`V4`, `51` tablas, `nullCatalogMeansCurrent=true`) y `27/27` pruebas automatizadas (`BUILD SUCCESS`).
- **APIs disponibles para el frontend:**
  - `GET /api/v1/workflows/tasks/my-tasks` (paginación, ordenamiento, filtro `applicationCode`)
  - `GET /api/v1/workflows/tasks/my-tasks/summary` (`totalPendingTasks`, `unreadNotifications`, `byApplication[]`)
  - `GET /api/v1/workflows/notifications` (`unreadOnly`, `applicationCode`, paginación)
  - `PATCH /api/v1/workflows/notifications/{id}/read` (lectura individual por usuario en `candidateGroup`, idempotente)
- **Brechas detectadas en DTOs para navegación directa desde el Portal:**
  - `WorkflowTaskSummaryDTO`: **Listo** para badges y contadores por aplicación.
  - `WorkflowTaskDTO`: Cuenta con `applicationCode`, `businessKey`, `businessEntityType`, `businessEntityId`, `allowedActions`; no incluye `targetUrl` (puede resolverse mediante mapa configurable por aplicación en el Portal o agregarse como campo opcional).
  - `WorkflowNotificationDTO`: **No incluye `businessEntityId`, `businessEntityType` ni `businessKey`**. Sin estos campos, hacer clic en una notificación de la campana requiere una consulta extra a `/instances/{id}` para abrir el expediente destino.
- **Pruebas contra IAM LOCAL real (`IAM-01` a `IAM-03`):** Preparadas y documentadas en `C:\workspace\ms-workflow\docs\pruebas-locales\`, pendientes de ejecución manual con JWT real del Portal de Empleados (sin modificar usuarios, roles, permisos ni MFA).

---

## 2. Hallazgos en el Cronograma Vigente de 10 Sprints (Fase 2)

| Funcionalidad | ¿Documentada en Plan de 10 Sprints? | Actividades Relacionadas Existentes |
| :--- | :---: | :--- |
| Bandeja corporativa transversal en Portal (`Mis tareas`) | **NO** | Solo existen `S02-03` (API en `ms-workflow`), `S06-03` (Bandeja F1 en Póliza, 14 h) y `S07-05` (Bandeja F4 en Póliza, 14 h). |
| Campana de notificaciones en topbar del Portal | **NO** | Solo existen `S04-11` (10 h), `S06-04` (10 h) y `S06-11` (12 h) acotadas a notificaciones dentro de Póliza Electrónica. |
| Envío de correos Microsoft 365 (Graph / Outbox correo / IAM S2S) | **NO** | El Outbox documentado en `docs/` corresponde exclusivamente al Outbox transaccional `ms-poliza-electronica` -> `ms-workflow`. |

- **Capacidad real de Sprint 2 (`S02 — Base y motor`, `2026-11-30` a `2026-12-11`):**
  - Desarrollador 1: **85 h planeadas** (`S02-01`..`S02-08`) vs **80 h de capacidad** -> **Holgura: `-5 h`** (ya marcada como `Revisar / riesgo` en la hoja `Capacidad`).
  - Desarrollador 2: `0 h` asignadas en Sprint 2.

---

## 3. Auditoría de Arquitectura Frontend (Fase 3 — Solo Lectura)

1. **Topbar y `@rassini/rassini-ui` (`v0.0.15`):**
   - `employee-portal-ui` renderiza `<rui-shell [menu]="menu" ...>` desde `@rassini/rassini-ui`.
   - `RassiniTopbar` (`rui-topbar`) **no expone slots `ng-content`** ni componente de campana de notificaciones.
   - Para integrar una campana corporativa reutilizable sin romper aplicaciones existentes, se requiere extender `@rassini/rassini-ui` (`v0.0.16`) con un slot de acciones en el topbar o un componente `<rui-notification-bell>`.
2. **Navegación y menú en `employee-portal-ui`:**
   - El menú lateral es 100% dinámico desde IAM (`/auth/me`). No existe ruta `/mis-tareas` ni proxy a `ms-workflow` en `proxy.conf.json`.
   - Autenticación OAuth2/OIDC via `provideRassiniAuth` + `authInterceptor` + `permissionGuard`.
3. **Navegación `EXTERNO` y Deep-Link hacia `poliza-electronica`:**
   - `AppLayout.launchOidcMenu()` ya soporta navegación `EXTERNO` con PKCE hacia `poliza-electronica`.
   - **Brecha detectada en `poliza-electronica`:** `BandejaWorkflowComponent` navega a `['/evaluacion', id]`, pero `app.routes.ts` solo declara `path: 'evaluacion'` y **no registra `path: 'evaluacion/:id'`**, por lo que un deep-link directo cae actualmente en el wildcard hacia `dashboard`.

---

## 4. Diseño Propuesto (Fase 4 — Transversal, Sin Duplicar Pantallas de Negocio)

- **Principio rector:** El Portal de Empleados muestra **qué está pendiente** (campana + página `/mis-tareas` con filtros por `applicationCode`, estados de carga/vacío/error y marcado de lectura) y **redirige al expediente** en la aplicación dueña (`poliza-electronica`, `portal-cxp`, etc.) mediante navegación `EXTERNO` OIDC; **nunca** duplica formularios de negocio dentro del Portal.
- **Componentes propuestos:**
  1. `@rassini/rassini-ui`: slot `topbar-actions` en `RassiniTopbar`/`RassiniShell` + componente reutilizable de campana con badge de `unreadNotifications` y popover de avisos.
  2. `employee-portal-ui`: servicio `WorkflowPortalService` (consumiendo `/api/v1/workflows/**` vía proxy/gateway), campana en `AppLayout`, y página `/mis-tareas` protegida por `authGuard` con filtro por aplicación y enlace externo al expediente.
  3. `ms-workflow`: enriquecimiento menor y retrocompatible de `WorkflowNotificationDTO` (`businessKey`, `businessEntityType`, `businessEntityId`).
  4. `poliza-electronica`: registrar ruta `evaluacion/:id` en `app.routes.ts` para soportar deep-link directo desde el Portal.
- **Correo Microsoft 365 (evaluación separada):** Requiere Outbox dedicado de correos, cliente IAM S2S / Azure AD App Registration (`Mail.Send`), plantillas HTML/Thymeleaf, reintentos con backoff y tabla de auditoría de envíos. Debe mantenerse desacoplado de la UI Angular.
