# Contrato Técnico de Desarrollo BPMN — `ms-workflow` (Flowable 7.2.0)

Este documento establece las **convenciones obligatorias** que debe seguir cualquier desarrollador al modelar procesos BPMN 2.0 ejecutables sobre el motor corporativo `ms-workflow`.

> **Principio rector:** `ms-workflow` es un motor **100% agnóstico del negocio**. Está prohibido introducir `if (processKey.equals(...))` o reglas comerciales dentro de `WorkflowEngineServiceImpl`.

---

## 1. Ubicación, Identificadores y Nombres
- **Ubicación única del XML ejecutable:** `C:\workspace\ms-workflow\src\main\resources\processes\<PROCESS_KEY>.bpmn20.xml`
- **Process Definition Key (`<process id="...">`):** `MAYUSCULAS_CON_GUION_BAJO` (ej. `GENERACION_OC`, `CARGA_FACTURA`, `REGISTRO_FACTURA`).
- **Prefijos obligatorios de elementos:**
  - Evento de inicio: `start_<proceso>`
  - Tarea humana: `ut_<accion_descriptiva>` (para tareas de aprobación explícita puede usarse `ut_autorizacion_<rol>`)
  - Tarea automática: `st_<accion_descriptiva>` usando `flowable:delegateExpression="${workflowAutoStepDelegate}"`
  - Compuerta exclusiva: `gw_<decision>`
  - Evento final: `end_<resultado>` (ej. `end_aprobado`, `end_rechazado`)
  - Flujo de secuencia: `sf_<origen>_to_<destino>`

## 2. Versionado BPMN y BPMN-DI
- Flowable versiona automáticamente cada cambio de contenido del XML al desplegar (`ACT_RE_PROCDEF.VERSION_`). **No** cambiar el `id` del proceso para nuevas versiones del mismo flujo.
- Todo XML **debe incluir `<bpmndi:BPMNDiagram>` completo** (`BPMNShape` y `BPMNEdge` con coordenadas válidas) para que `GET /api/v1/workflows/instances/{id}/diagram` genere el PNG correctamente.

## 3. Variables de Proceso y Acciones (`COMPLETE`, `APPROVE`, `REJECT`, `RETURN`)
- El motor fija determinísticamente las siguientes variables de control en `WorkflowEngineServiceImpl.applyGatewayControlVariables(...)` (sobrescribiendo cualquier intento de manipulación desde cliente):
  - `lastAction`: `"COMPLETE"` | `"APPROVE"` | `"REJECT"` | `"RETURN"`
  - `approved`: `true` si `APPROVE`/`COMPLETE`, `false` en caso contrario
  - `lastTaskKey`, `lastPerformedBy`
- **Regla obligatoria en compuertas de aprobación:** usar `${lastAction == 'APPROVE'}`, `${lastAction == 'REJECT'}` y `${lastAction == 'RETURN'}`. **Nunca** depender de variables `approved` enviadas por el cliente.
- **Acciones permitidas automáticamente por el motor (`determineAllowedActions`):**
  - Tareas con `candidateGroups` que contengan `_AUT_` o `_VOBO_`, o `id` con prefijo `ut_autorizacion_` → permiten `["APPROVE", "REJECT", "RETURN"]`.
  - Resto de tareas humanas → permiten `["COMPLETE"]`.
- Las acciones `REJECT` y `RETURN` **exigen comentario obligatorio** (el motor lanza HTTP `400` si viene vacío).

## 4. CandidateGroups, Permisos IAM y Segregación de Funciones
- Todo `flowable:candidateGroups` debe corresponder exactamente a un **permiso existente en IAM** (ej. `POLIZA_EV_REQUISICION_CREAR`, `POLIZA_EV_AUT_JEFE_CC`, `POLIZA_EV_AUT_CONTRALORIA`).
- Para tareas que regresan al solicitante original (incluyendo devoluciones `RETURN`), asignar `flowable:assignee="${requestedBy}"` junto con su `candidateGroups`.
- **Segregación de funciones automática:** en cualquier tarea de aprobación (`_AUT_`, `_VOBO_` o `ut_autorizacion_*`), el motor bloquea con **HTTP 403** si el usuario ejecutor coincide con `requestedBy`.
- Ninguna identidad técnica (`client_credentials`) puede completar tareas humanas.

## 5. Registro del Proceso, Notificaciones, Historial e Idempotencia
- **Registro en `workflow_app_registry`:** todo nuevo proceso debe registrarse mediante migración Flyway idempotente (`V<N>__register_<proceso>.sql`) agregando su `processDefinitionKey` a `allowed_process_keys` de `POLIZA_ELECTRONICA`.
- **Notificaciones:** se generan automáticamente en `workflow_notification` / `workflow_notification_read` al crear tareas (`TASK_ASSIGNED`), devolver (`RETURN`), rechazar (`REJECT`) o finalizar (`COMPLETED`). No duplicar lógica de notificaciones en el BPMN.
- **Historial y comentarios:** registrados automáticamente en `ACT_HI_*` y `workflow_task_action_log`.
- **Idempotencia:** soportada nativamente mediante `idempotencyKey` en `POST /instances` y `POST /tasks/{id}/complete`.

## 6. Pruebas Obligatorias antes de Entregar un Nuevo BPMN
Cada nuevo XML debe entregarse acompañado de una clase `<Proceso>IntegrationTest.java` que valide:
1. Despliegue y generación de XML + diagrama PNG (`BPMN-DI`).
2. Camino feliz (`APPROVE` / `COMPLETE`) hasta `COMPLETED`.
3. Camino de rechazo (`REJECT`) validando comentario obligatorio.
4. Ciclo de devolución (`RETURN`) conservando historial y comentarios.
5. Seguridad: segregación de funciones (`403`) y usuario sin permiso (`403`).
6. No regresión de `EVALUACION_PROVEEDORES` (`mvn test` en verde).
