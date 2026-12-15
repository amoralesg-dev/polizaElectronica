# Cierre de Integración — S02-09, S02-10 y PORTAL-WF-01

- **Fecha:** 2026-12-08
- **Ambiente:** LOCAL únicamente (sin cambios en DEV, QA ni PROD; MFA de IAM LOCAL intacto; BPMNs funcionales de Póliza sin modificar).

---

## 1. Funcionalidades Terminadas y Verificadas

| Bloque | Componente | Estado | Evidencia |
|---|---|---|---|
| **S02-09** | Delegación temporal, reasignación administrativa, revocación y vencimiento bajo demanda (`REQUIRES_NEW`) | **Completado** | `V6__workflow_task_delegation.sql`, `WorkflowController`, `WorkflowEngineServiceImpl`, `WorkflowTaskDelegationIntegrationTest` |
| **S02-10** | Suplencias programadas (`SCHEDULED`/`ACTIVE`/`EXPIRED`/`CANCELLED`), prevención de ciclos/traslapes, `includePendingTasks`, sin `WORKFLOW_ADMIN` | **Completado** | `V7__workflow_approver_substitution.sql`, `WorkflowSubstitutionController`, `WorkflowSubstitutionServiceImpl`, `WorkflowSubstitutionIntegrationTest` |
| **Resolución de titular** | `NominalApproverResolver` (soporta `assignee`, `approverByTaskKey[taskKey]`, `nominalApprover` y `costCenterApprover` sin redirigir tareas solo de `candidateGroups`) | **Completado** | `NominalApproverResolver.java` + pruebas unitarias/integración |
| **Contrato IAM S2S** | `IamUserLookupPort` integrado en `DelegateIdentityValidationService` (verifica existencia, `enabled` y autoridades efectivas ignorando authorities del cliente cuando el adaptador está activo) | **Completado (puerto)** | `IamUserLookupPort.java`, `DelegateIdentityValidationService.java` |
| **PORTAL-WF-01** | Pantallas «Mis suplencias» (`/workflows/mis-suplencias`) y «Mis aprobaciones» (`/workflows/mis-aprobaciones` con 5 pestañas) en `employee-portal-ui` | **Completado** | `mis-suplencias.ts/html`, `mis-aprobaciones.ts/html`, `workflows.routes.ts`, `app.routes.ts` |
| **Menús IAM LOCAL** | Script SQL idempotente para `Workflows → Mis aprobaciones` y `Workflows → Mis suplencias` | **Preparado** | `docs/suplencias-s0210/sql/register_portal_workflow_menus_local.sql` |

---

## 2. Matriz de Compatibilidad con los 4 BPMN de Póliza Electrónica (Sin Modificarlos)

| Proceso BPMN | Estado BPMN | Compatibilidad con Suplencias S02-10 | Dependencia / Nota |
|---|---|---|---|
| `EVALUACION_PROVEEDORES` | **Probado (Desplegado)** | Compatible al enviar `nominalApprover` o `costCenterApprover` desde `ms-poliza-electronica` | Asignar `responsable_pe2026_id` en `cat_centro_costo` (`SOL-02`) |
| `GENERACION_OC` | **Borrador** | Compatible en `ut_decision_aprobacion_proveedor` si se confirma como `userTask` | Separado de `TEC-02` (alineación de permisos OC/CF/RF) |
| `CARGA_FACTURA` | **Borrador** | Operativo/externo (no aplica suplencia a proveedor externo) | Separado de `TEC-02` |
| `REGISTRO_FACTURA` | **Borrador** | Compatible en todas las tareas de aprobación (`Jefe CC`, `Especial`, `Contraloría`, `Dirección`, `Revisión Comprador` tras `BT-01`) | Separado de `TEC-02` |

---

## 3. Pendientes Reales para Aceptación Funcional en Vivo
1. **Adaptador HTTP S2S `IamUserLookupPort` → `employee-portal`:** requiere confirmar/exponer un endpoint S2S de consulta de usuario+permisos en `employee-portal` (sin alterar el contrato de IAM sin autorización previa).
2. **Aplicación del script de menús en IAM LOCAL:** ejecutar `register_portal_workflow_menus_local.sql` contra `rasinniDB/iam` una vez confirmadas las columnas exactas de `iam.menus` en LOCAL.
3. **Prueba integral en navegador LOCAL (escenario de vacaciones de 15 pasos):** lista para ejecutarse manualmente con los 3 servicios levantados (`employee-portal :8083`, `ms-workflow :8085`, `employee-portal-ui :4205`) y los usuarios `s2_*` (no se declara ejecutada en vivo).
4. **`TEC-02`:** alineación de permisos específicos de `GENERACION_OC`, `CARGA_FACTURA` y `REGISTRO_FACTURA` con IAM (mantenido separado para Sprint 3).
