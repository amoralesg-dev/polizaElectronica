# Entrega Consolidada — S02-10 (Suplencias Programadas) y PORTAL-WF-01 (Mis Suplencias)

## 1. Arquitectura y Reutilización de S02-09
- **`ms-workflow` (S02-10):** extiende S02-09 reutilizando `workflow_task_delegation`, `workflow_task_action_log`, `workflow_notification` y Flowable `setOwner` + `delegateTask` / `resolveTask`.
- **`employee-portal-ui` (PORTAL-WF-01):** pantalla `Workflows → Mis suplencias` (`/workflows/mis-suplencias`) usando PrimeNG + `authGuard` corporativo, **sin requerir `WORKFLOW_ADMIN`**.
- **`ms-poliza-electronica` y BPMNs funcionales:** **0 modificaciones**.

## 2. Resolución de Titular Nominal vs `candidateGroups`
- Cuando Flowable crea una tarea humana, `WorkflowSubstitutionServiceImpl.applyActiveSubstitutionsToTasks`:
  1. Identifica al titular nominal únicamente si existe `task.getAssignee()` o la variable genérica de proceso `nominalApprover`.
  2. Si la tarea solo tiene `candidateGroups` y **no** tiene titular nominal, **conserva su asignación ordinaria de grupo** sin redirigir indiscriminadamente al grupo completo.
  3. **Brecha documentada para los 4 BPMN de Póliza:** cuando se asigne `responsable_pe2026_id` en `cat_centro_costo` (`SOL-02`), `ms-poliza-electronica` podrá enviar `nominalApprover` (username IAM del Jefe CC) al iniciar o avanzar la instancia para activar la suplencia automática sin modificar los XML BPMN.

## 3. Endpoints REST S02-10 (`/api/v1/workflows/substitutions`)
- `POST /api/v1/workflows/substitutions` — Crear suplencia (titular derivado del JWT; valida fechas, ciclos y traslapes).
- `GET /api/v1/workflows/substitutions/my` — Historial y estado actualizado (`SCHEDULED`, `ACTIVE`, `EXPIRED`, `CANCELLED`).
- `GET /api/v1/workflows/substitutions/my/active` — Suplencia vigente actual.
- `PATCH /api/v1/workflows/substitutions/{id}/cancel` — Cancelación anticipada por el titular.
- `GET /api/v1/workflows/substitutions/received-tasks` — Tareas activas recibidas por suplencia.

## 4. Pendientes Reales Documentados
1. **Validación en línea de sustituto contra IAM:** conectar un cliente HTTP S2S hacia `employee-portal` para búsqueda/validación en tiempo real del sustituto desde el selector de `MisSuplencias`.
2. **Entrada de menú en BD de IAM:** registrar el ítem de menú `Workflows → Mis suplencias` (`/workflows/mis-suplencias`) en `iam.menus` cuando se apruebe el despliegue en LOCAL.
3. **Bandeja corporativa unificada de aprobaciones:** aún no existe en `employee-portal-ui`; la vista incluye la tabla de *Aprobaciones recibidas por suplencia* sin duplicar la bandeja funcional de Póliza Electrónica.
