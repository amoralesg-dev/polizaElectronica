# Matriz Completa de Endpoints y Permisos — Sprint 01

## 1. `ms-poliza-electronica` (`/api/v1/evaluacion-proveedores`)

| Método | Ruta | Permiso(s) Requerido(s) (`@PreAuthorize`) |
|---|---|---|
| `GET` | `/catalogos/centros-costo` | `POLIZA_ACCESS`, `POLIZA_CATALOGOS_ADMIN` |
| `GET` | `/catalogos/partidas-presupuestales` | `POLIZA_EV_PARTIDA_SELECCIONAR`, `POLIZA_EV_PARTIDA_CREAR`, `POLIZA_CATALOGOS_ADMIN` |
| `GET` | `/catalogos/proveedores-potenciales` | `POLIZA_EV_PROVEEDORES_IDENTIFICAR`, `POLIZA_CATALOGOS_ADMIN`, `POLIZA_ACCESS` |
| `GET` | `/catalogos/ejemplos-pdf` | `POLIZA_EV_COTIZACION_CARGAR`, `POLIZA_ACCESS` |
| `GET` | `/requisiciones` | `POLIZA_EV_REQUISICION_VER_PROPIAS`, `POLIZA_EV_REQUISICION_VER_CC`, `POLIZA_EV_REQUISICION_VER_TODAS` |
| `GET` | `/requisiciones/{id}` | `POLIZA_EV_REQUISICION_VER_PROPIAS`, `POLIZA_EV_REQUISICION_VER_CC`, `POLIZA_EV_REQUISICION_VER_TODAS` |
| `POST` | `/requisiciones` | `POLIZA_EV_REQUISICION_CREAR` |
| `POST` | `/extraccion-ia/pdf` | `POLIZA_EV_COTIZACION_CARGAR` |
| `POST` | `/extraccion-ia/ejemplo` | `POLIZA_EV_COTIZACION_CARGAR` |
| `POST` | `/requisiciones/{id}/cotizaciones` | `POLIZA_EV_COTIZACION_CARGAR` |
| `POST` | `/requisiciones/{id}/justificacion-excepcion` | `POLIZA_EV_JUSTIFICACION_EXCEPCION` |
| `POST` | `/requisiciones/{id}/matriz-comparativa` | `POLIZA_EV_DATOS_TECNICOS_CAPTURAR` |
| `POST` | `/requisiciones/{id}/presupuesto` | `POLIZA_EV_PARTIDA_SELECCIONAR`, `POLIZA_EV_PARTIDA_CREAR` |
| `POST` | `/requisiciones/{id}/autorizaciones` | `POLIZA_EV_AUT_ESPECIAL`, `POLIZA_EV_AUT_JEFE_CC`, `POLIZA_EV_AUT_CONTRALORIA`, `POLIZA_EV_AUT_DIRECCION` |
| `GET` | `/requisiciones/{id}/justificacion-pdf` | `POLIZA_EV_PDF_DESCARGAR` |
| `GET` | `/bandeja-tareas` | `POLIZA_BANDEJA_VER` |
| `GET` | `/requisiciones/{id}/diagrama-workflow` | `POLIZA_EV_REQUISICION_VER_PROPIAS`, `POLIZA_EV_REQUISICION_VER_CC`, `POLIZA_EV_REQUISICION_VER_TODAS`, `POLIZA_BANDEJA_VER` |
| `POST` | `/outbox/sincronizar` | `POLIZA_CONFIG_ADMIN`, `WORKFLOW_INSTANCIAS_ADMIN` |

## 2. `ms-workflow` (`/api/v1/workflows` — `WorkflowController`)

| Método | Ruta | Método Java | Control / Permiso |
|---|---|---|---|
| `GET` | `/definitions` | `listDefinitions` | Autenticado / `X-Service-Api-Key` (`WorkflowSecurityIntegrationTest.sinCredenciales_debeRetornar401`) |
| `POST` | `/instances` | `startInstance` | Servicio autorizado + `allowed_process_keys` en `workflow_app_registry` |
| `GET` | `/instances` | `listInstances` | Autenticado (filtrado por `applicationCode`) |
| `GET` | `/instances/{id}` | `getInstance` | Autenticado |
| `GET` | `/instances/{id}/history` | `getInstanceHistory` | Autenticado |
| `GET` | `/instances/{id}/diagram` | `getInstanceDiagram` | Autenticado |
| `GET` | `/instances/{id}/xml` | `getInstanceXml` | Autenticado |
| `GET` | `/tasks/my-tasks` | `getMyTasks` | Autenticado (filtrado por `candidateGroups` = permisos del usuario) |
| `GET` | `/tasks/{id}` | `getTaskDetail` | Autenticado |
| `POST` | `/tasks/{id}/claim` | `claimTask` | `canUserAccessTask` estricto (sin `ROLE_ADMIN`) |
| `POST` | `/tasks/{id}/complete` | `completeTask` | `canUserAccessTask` estricto + bloqueo identidad técnica + SoD (`requestedBy != actor`) (`WorkflowSecurityIntegrationTest`) |
| `GET` | `/notifications` | `getNotifications` | Autenticado |
