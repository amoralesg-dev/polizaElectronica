# Sprint 2 — Estimación de Interfaz Corporativa y Notificaciones (`ms-workflow` / Portal)

**Fecha:** 2026-11-30  
**Referencia:** Cronograma vigente de 10 sprints (`Paquete_Integral_Poliza_Rassini_10_Sprints`).

---

## 1. Matriz de Estimación Detallada

| Funcionalidad | Repositorio | Existe | Falta | Dependencias | Esfuerzo Estimado | Sprint Actual (Plan 10 Sprints) | Sprint Propuesto | Riesgo |
| :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| Enriquecer `WorkflowNotificationDTO` (`businessEntityId/Type/Key`) | `ms-workflow` | DTO base y persistencia | Exponer campos del `WorkflowInstanceLink` en DTO | Ninguna | **3 h** | No asignado | Sprint 6 (o Sprint 2 ampliado) | **Bajo** |
| Extensión `RassiniTopbar` / `RassiniShell` (slot + campana reutilizable) | `@rassini/rassini-ui` | `rui-shell` y `rui-topbar` v0.0.15 | Slot `topbar-actions` + componente campana + empaquetado v0.0.16 | Validación de compatibilidad con `employee-portal-ui` y `portal-cxp` | **8 h** | No asignado | Sprint 6 (o Sprint 2 ampliado) | **Medio** |
| Campana + popover + contador `unreadNotifications` + `PATCH /read` | `employee-portal-ui` | Sesión OIDC y `AppLayout` | `WorkflowPortalService`, proxy a `ms-workflow`, campana conectada a `/summary` y `/notifications` | `@rassini/rassini-ui` v0.0.16 + IAM LOCAL | **8 h** | No asignado | Sprint 6 (o Sprint 2 ampliado) | **Medio** |
| Página transversal `Mis tareas` (filtros por app, paginación, estados UI, link externo) | `employee-portal-ui` | Guards y `launchOidcMenu()` | Componente `/mis-tareas`, filtros por `applicationCode`, estados loading/empty/error, resolución de URL externa | `WorkflowPortalService` + registro menú en IAM (si va en sidebar) | **10 h** | No asignado | Sprint 6 (o Sprint 2 ampliado) | **Medio** |
| Soporte deep-link `evaluacion/:id` para abrir expediente desde Portal | `poliza-electronica` | `EvaluacionWizardComponent` ya lee `paramMap('id')` | Registrar ruta `evaluacion/:id` en `app.routes.ts` y validar retorno OIDC | Ninguna | **3 h** | No asignado | Sprint 6 (o Sprint 2 ampliado) | **Bajo** |
| Pruebas E2E manuales con IAM LOCAL real (Portal + `ms-workflow` + Póliza) | Transversal | Guía y scripts S02-06 | Validar flujo completo con 2 usuarios reales + `403` + persistencia | IAM LOCAL activo con permisos | **4 h** | No asignado | Sprint 6 (o Sprint 2 ampliado) | **Bajo** |
| **SUBTOTAL BLOQUE 1: UI Angular + Notificaciones Internas** | **Multi-repo** | **APIs backend listas** | **UI + librería + deep-link** | **IAM LOCAL + `@rassini/rassini-ui`** | **36 h** | **No contemplado** | **Sprint 6 (con S06-03/04)** | **Medio** |
| Correo Microsoft 365 (Outbox correo, Graph API, IAM S2S, plantillas, reintentos, auditoría) | `ms-workflow` / IAM | Solo notificaciones internas en BD | Tabla `workflow_email_outbox`, cliente Graph/OAuth2 S2S, plantillas, scheduler de reintentos, auditoría | Tenant Azure AD / credenciales M365 `Mail.Send` | **32 h** | No contemplado | **Fase independiente / Sprint 7–8** | **Alto** |
| **TOTAL GENERAL (Bloque 1 + M365)** | **Multi-repo** | — | — | — | **68 h** | — | — | **Alto** |

---

## 2. Resumen de Esfuerzo vs Capacidad de Sprint 2

- **Capacidad oficial de Sprint 2 (`Capacidad` en plan de 10 sprints):** `80 h` (Desarrollador 1).
- **Carga ya comprometida en Sprint 2 (`S02-01` a `S02-08`):** `85 h` (**holgura: `-5 h`**).
- **Horas adicionales requeridas para Bloque 1 (solo UI Angular + notificaciones internas):** **`+36 h`** (~4.5 días hábiles).
- **Horas adicionales requeridas si se incluye Microsoft 365:** **`+68 h`** (~8.5 días hábiles).
