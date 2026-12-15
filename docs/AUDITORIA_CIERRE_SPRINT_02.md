# Auditoría de Cierre — Sprint 2 (`S02-01` a `S02-08`)

- **Fecha de auditoría:** 2026-12-07
- **Ventana objetivo original:** 2026-11-30 a 2026-12-11
- **Modalidad:** Análisis documental y técnico de **solo lectura** (sin modificaciones en código, BPMN, IAM ni BD).

---

## 1. Dictamen Ejecutivo de Cierre

- **Veredicto:** **APTO PARA CIERRE TÉCNICO DEL MOTOR (`S02-01` a `S02-06` = 100% COMPLETADOS)**, con **cierre condicionado / formalización de negocio** para `S02-07` y `S02-08` (actividades de definición funcional de F4 que **dependen de confirmación de negocio** y no bloquean la estabilidad del motor `ms-workflow`).

---

## 2. Evaluación Actividad por Actividad (`S02-01` a `S02-08`)

| ID | Actividad (Plan 10 Sprints) | Entregable Esperado | Evidencia Existente | Estado Real | Qué Falta Exactamente | ¿Depende de Negocio? | ¿Bloquea Cierre Sprint 2? |
|---|---|---|---|---|---|---|---|
| **S02-01** | Validar compatibilidad Flowable y configurar MySQL | Flowable 7.2.0 operando sobre MySQL 8.0 sin generar versiones duplicadas al reiniciar | `ms-workflow` en MySQL `8.0.45` (`rasinniDB:3306`, `rassini_workflow_db` y `rassini_workflow_s0201_test`); reinicio sin duplicar versiones verificado; `41/41 PASS` | **Completado** | Nada | No | No |
| **S02-02** | Definiciones versionadas e instancias BPMN | Endpoints de definiciones versionadas, inicio de instancias, XML y diagrama PNG | `WorkflowController`, `WorkflowEngineServiceImpl`, `WorkflowGeneralizationAndVersioningTest`, `DemoSolicitudDosPasosIntegrationTest` | **Completado** | Nada | No | No |
| **S02-03** | API de tareas, acciones e historial | API de `my-tasks`, `claim`, `complete` (`COMPLETE`/`APPROVE`/`REJECT`/`RETURN`), historial, comentarios y notificaciones | `WorkflowEngineServiceImpl`, `WorkflowNotificationsAndSummaryTest`, `workflow_task_action_log`, `workflow_notification`, `workflow_notification_read` | **Completado** | Nada | No | No |
| **S02-04** | Asignación, seguridad y aislamiento por aplicación | JWT OAuth2 RS256 (IAM), S2S `client_credentials`, segregación de funciones, `workflow_app_registry` y propagación humana en `ms-poliza-electronica` | `WorkflowSecurityIntegrationTest`, `WorkflowOAuth2ClientCredentialsTest`, `WorkflowServiceClient` (18/18 PASS), 4 usuarios `s2_*` + `WORKFLOW_TAREA_COMPLETAR` en IAM LOCAL | **Completado** | Ejecución manual final en Postman de `SPRINT2-EVAL-002` (colección ya importable) | No | No |
| **S02-05** | Idempotencia, auditoría y recuperación | Clave de idempotencia única en inicio y acciones, concurrencia, logs con `correlationId` | `WorkflowConcurrencyAndIdempotencyTest`, `WorkflowTransactionalIntegrityTest`, `WorkflowObservabilityAndLoggingTest` | **Completado** | Nada | No | No |
| **S02-06** | Proceso sintético y pruebas | Proceso BPMN independiente para demostrar agnosticismo del motor | `SOLICITUD_VACACIONES_TEST.bpmn20.xml` (`WorkflowSyntheticEndToEndTest`) + `DEMO_SOLICITUD_DOS_PASOS.bpmn20.xml` (`DemoSolicitudDosPasosIntegrationTest`) | **Completado** | Nada | No | No |
| **S02-07** | Mapear reglas de coincidencia y tolerancias (F4) | Definición documentada de tolerancias de 3-way match (OC vs Recepción vs Factura) | Sin confirmación formal de negocio en repositorios; dependencias documentadas en `PREGUNTAS_PENDIENTES_NEGOCIO.xlsx` | **Pendiente (Negocio)** | Confirmación escrita de tolerancias de monto/cantidad/impuestos por Contabilidad, Compras y Contraloría | **Sí** | **No bloquea el motor**; corresponde cerrar con negocio antes de construir F4 |
| **S02-08** | Confirmar matriz de roles y decisiones (F4) | Matriz firmada de roles IAM, umbrales de autorización y escalamiento para F4 | `MATRIZ_ROLES_PERMISOS_POLIZA.md` implementada para Evaluación de Proveedores; falta validación formal de umbrales y decisiones de F4 | **Parcial (Negocio)** | Firma/validación de negocio sobre umbrales de monto, excepciones y matriz de decisiones de F4 | **Sí** | **No bloquea el motor**; corresponde cerrar con negocio antes de construir F4 |
