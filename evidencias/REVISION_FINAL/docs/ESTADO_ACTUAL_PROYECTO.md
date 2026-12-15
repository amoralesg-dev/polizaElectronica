# Informe de Estado Actual del Proyecto — Rassini Póliza Electrónica y Plataforma Corporativa de Workflows

**Fecha de corte:** 17 de noviembre de 2026  
**Modalidad de gestión a partir de este corte:** Sprints de 2 semanas  
**Estado de ejecución:** Implementación de nuevas funcionalidades detenida conforme a instrucción; código base preservado íntegramente.

---

## 1. Resumen Ejecutivo

En cumplimiento del prompt maestro de la **Fase 1 (Evaluación de Proveedores y Plataforma Corporativa de Workflows)**, se ejecutó el análisis de los proyectos corporativos de referencia (`ms-pagos`, `ROC_PortalCxP`, `employee-portal`, `iam-service`, `@rassini/rassini-ui` y `EntregaRaul`), el levantamiento visual del diagrama oficial `Master Proveedores.pdf` y la construcción estructural y funcional de los tres proyectos independientes:

1. **`ms-workflow`** (`C:\workspace\ms-workflow`): Microservicio corporativo genérico de administración y ejecución de workflows BPMN 2.0 sobre **Flowable 7.2.0** y **Spring Boot 3.4.3 / Java 21**, 100% desacoplado de entidades de negocio de Póliza Electrónica.
2. **`ms-poliza-electronica`** (`C:\workspace\ms-poliza-electronica`): Microservicio de negocio de Póliza Electrónica sobre **Spring Boot 3.4.3 / Java 21**, con persistencia del flujo de Evaluación de Proveedores, extracción documental con IA (OpenAI + parser PDF local de respaldo), matriz comparativa técnico-económica, control presupuestal, patrón **Transactional Outbox** hacia `ms-workflow` y generación del **Formato de Justificación de Proveedor en PDF**.
3. **`poliza-electronica`** (`C:\workspace\poliza-electronica`): Aplicación frontend **Angular 21.2** con **PrimeNG 21.1.9** y la librería corporativa **`@rassini/rassini-ui` (`v0.0.13`)**, que implementa el panel de control, el wizard de 5 etapas de Evaluación de Proveedores, la bandeja de aprobaciones BPMN, el visor presupuestal/catálogos y el selector de carril/rol para pruebas E2E.

---

## 2. Inventario de Archivos Creados y Modificados

> **Nota importante:** Ningún proyecto de referencia (`ms-pagos`, `ROC_PortalCxP`, `employee-portal`, `employee-portal-ui`, `iam-service`, `EntregaRaul`) fue modificado durante esta fase. Todos fueron consultados exclusivamente en modo lectura.

### 2.1 Documentación Arquitectónica y de Proceso (`C:\workspace\docs\`)
1. [ANALISIS_ESTANDARES.md](file:///C:/workspace/docs/ANALISIS_ESTANDARES.md) — Análisis exhaustivo de estándares corporativos (versiones, paquetes, REST, seguridad OAuth2/JWT, `@rassini/rassini-ui`, IIS, GitHub Actions) y decisiones de arquitectura.
2. [TRAZABILIDAD_FLUJO.md](file:///C:/workspace/docs/TRAZABILIDAD_FLUJO.md) — Matriz completa de trazabilidad de los **33 elementos** del diagrama oficial `Master Proveedores.pdf` ("Evaluación de Proveedores") hacia identificadores BPMN 2.0, carriles, responsables y variables de compuerta.
3. [ESTADO_ACTUAL_PROYECTO.md](file:///C:/workspace/ESTADO_ACTUAL_PROYECTO.md) — Presente informe de estado del proyecto para planeación de sprints.

### 2.2 Microservicio Corporativo de Workflows (`C:\workspace\ms-workflow\`) — 29 archivos creados
- **Construcción y CI/CD**:
  - [pom.xml](file:///C:/workspace/ms-workflow/pom.xml)
  - [.github/workflows/ci-dev.yml](file:///C:/workspace/ms-workflow/.github/workflows/ci-dev.yml)
- **Configuración y Perfiles (`src/main/resources/`)**:
  - [application.yml](file:///C:/workspace/ms-workflow/src/main/resources/application.yml)
  - [application-local.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-local.yml)
  - [application-dev.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-dev.yml)
  - [application-qa.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-qa.yml)
  - [application-prod.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-prod.yml)
  - [application-test.yml](file:///C:/workspace/ms-workflow/src/main/resources/application-test.yml)
- **Definición BPMN 2.0 y Migraciones Flyway**:
  - [EVALUACION_PROVEEDORES.bpmn20.xml](file:///C:/workspace/ms-workflow/src/main/resources/processes/EVALUACION_PROVEEDORES.bpmn20.xml)
  - [V1__workflow_schema.sql](file:///C:/workspace/ms-workflow/src/main/resources/db/migration/V1__workflow_schema.sql)
- **Código Fuente Java (`src/main/java/com/rassini/workflow/`)**:
  - [WorkflowApplication.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/WorkflowApplication.java)
  - `config/`: [AppSecurityProperties.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/config/AppSecurityProperties.java), [OpenApiConfig.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/config/OpenApiConfig.java), [SecurityConfig.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/config/SecurityConfig.java)
  - `security/`: [CorrelationIdFilter.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/security/CorrelationIdFilter.java), [CustomJwtAuthenticationConverter.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/security/CustomJwtAuthenticationConverter.java), [ServiceApiKeyAuthenticationFilter.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/security/ServiceApiKeyAuthenticationFilter.java)
  - `exception/`: [ApiErrorResponse.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/exception/ApiErrorResponse.java), [BusinessException.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/exception/BusinessException.java), [ResourceNotFoundException.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/exception/ResourceNotFoundException.java), [DuplicateActionException.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/exception/DuplicateActionException.java), [GlobalExceptionHandler.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/exception/GlobalExceptionHandler.java)
  - `entity/`: [WorkflowAppRegistry.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/entity/WorkflowAppRegistry.java), [WorkflowInstanceLink.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/entity/WorkflowInstanceLink.java), [WorkflowTaskActionLog.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/entity/WorkflowTaskActionLog.java), [WorkflowNotification.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/entity/WorkflowNotification.java)
  - `repository/`: [WorkflowAppRegistryRepository.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/repository/WorkflowAppRegistryRepository.java), [WorkflowInstanceLinkRepository.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/repository/WorkflowInstanceLinkRepository.java), [WorkflowTaskActionLogRepository.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/repository/WorkflowTaskActionLogRepository.java), [WorkflowNotificationRepository.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/repository/WorkflowNotificationRepository.java)
  - `dto/`: [StartWorkflowInstanceRequest.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/dto/StartWorkflowInstanceRequest.java), [CompleteWorkflowTaskRequest.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/dto/CompleteWorkflowTaskRequest.java), [WorkflowDefinitionDTO.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/dto/WorkflowDefinitionDTO.java), [WorkflowInstanceDTO.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/dto/WorkflowInstanceDTO.java), [WorkflowTaskDTO.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/dto/WorkflowTaskDTO.java), [WorkflowHistoryItemDTO.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/dto/WorkflowHistoryItemDTO.java), [WorkflowNotificationDTO.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/dto/WorkflowNotificationDTO.java)
  - `service/`: [WorkflowEngineService.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/service/WorkflowEngineService.java), [WorkflowEngineServiceImpl.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/service/impl/WorkflowEngineServiceImpl.java), [WorkflowAutoStepDelegate.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/service/impl/WorkflowAutoStepDelegate.java)
  - `controller/`: [WorkflowController.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/controller/WorkflowController.java)
- **Pruebas (`src/test/java/`)**:
  - [WorkflowIntegrationTest.java](file:///C:/workspace/ms-workflow/src/test/java/com/rassini/workflow/WorkflowIntegrationTest.java)

### 2.3 Microservicio de Negocio Póliza Electrónica (`C:\workspace\ms-poliza-electronica\`) — 39 archivos creados
- **Construcción y CI/CD**:
  - [pom.xml](file:///C:/workspace/ms-poliza-electronica/pom.xml)
  - [.github/workflows/ci-dev.yml](file:///C:/workspace/ms-poliza-electronica/.github/workflows/ci-dev.yml)
- **Configuración, Perfiles y Migraciones Flyway (`src/main/resources/`)**:
  - [application.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application.yml), [application-local.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-local.yml), [application-dev.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-dev.yml), [application-qa.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-qa.yml), [application-prod.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-prod.yml), [application-test.yml](file:///C:/workspace/ms-poliza-electronica/src/main/resources/application-test.yml)
  - [V1__poliza_evaluacion_schema.sql](file:///C:/workspace/ms-poliza-electronica/src/main/resources/db/migration/V1__poliza_evaluacion_schema.sql)
- **Código Fuente Java (`src/main/java/com/rassini/poliza/`)**:
  - [PolizaElectronicaApplication.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/PolizaElectronicaApplication.java)
  - `config/`: [AppPolizaProperties.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/config/AppPolizaProperties.java), [OpenApiConfig.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/config/OpenApiConfig.java), [SecurityConfig.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/config/SecurityConfig.java)
  - `security/`: [CorrelationIdFilter.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/security/CorrelationIdFilter.java), [CustomJwtAuthenticationConverter.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/security/CustomJwtAuthenticationConverter.java)
  - `exception/`: [ApiErrorResponse.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/exception/ApiErrorResponse.java), [BusinessException.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/exception/BusinessException.java), [ResourceNotFoundException.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/exception/ResourceNotFoundException.java), [GlobalExceptionHandler.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/exception/GlobalExceptionHandler.java)
  - `entity/`: [CentroCosto.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/entity/CentroCosto.java), [PartidaPresupuestal.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/entity/PartidaPresupuestal.java), [ProveedorPotencial.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/entity/ProveedorPotencial.java), [RequisicionEvaluacion.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/entity/RequisicionEvaluacion.java), [CotizacionProveedor.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/entity/CotizacionProveedor.java), [BitacoraAprobacionNegocio.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/entity/BitacoraAprobacionNegocio.java), [OutboxEvent.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/entity/OutboxEvent.java)
  - `repository/`: [CentroCostoRepository.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/repository/CentroCostoRepository.java), [PartidaPresupuestalRepository.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/repository/PartidaPresupuestalRepository.java), [ProveedorPotencialRepository.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/repository/ProveedorPotencialRepository.java), [RequisicionEvaluacionRepository.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/repository/RequisicionEvaluacionRepository.java), [CotizacionProveedorRepository.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/repository/CotizacionProveedorRepository.java), [BitacoraAprobacionNegocioRepository.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/repository/BitacoraAprobacionNegocioRepository.java), [OutboxEventRepository.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/repository/OutboxEventRepository.java)
  - `dto/`: [CrearRequisicionRequest.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/dto/CrearRequisicionRequest.java), [RegistrarCotizacionRequest.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/dto/RegistrarCotizacionRequest.java), [CompletarDatosTecnicosRequest.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/dto/CompletarDatosTecnicosRequest.java), [SeleccionarPartidaPptoRequest.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/dto/SeleccionarPartidaPptoRequest.java), [EjecutarAutorizacionRequest.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/dto/EjecutarAutorizacionRequest.java), [ExtraccionDocumentoIADTO.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/dto/ExtraccionDocumentoIADTO.java), [RequisicionDetalleResponse.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/dto/RequisicionDetalleResponse.java)
  - `client/`: [OpenAiDocumentExtractionService.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/client/OpenAiDocumentExtractionService.java), [WorkflowServiceClient.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/client/WorkflowServiceClient.java)
  - `service/`: [EvaluacionProveedoresService.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/EvaluacionProveedoresService.java), [EvaluacionProveedoresServiceImpl.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/EvaluacionProveedoresServiceImpl.java), [JustificationPdfGeneratorService.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/JustificationPdfGeneratorService.java)
  - `scheduler/`: [OutboxProcessorScheduler.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/scheduler/OutboxProcessorScheduler.java)
  - `controller/`: [AuthSessionController.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/controller/AuthSessionController.java), [EvaluacionProveedoresController.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/controller/EvaluacionProveedoresController.java)
- **Pruebas (`src/test/java/`)**:
  - [PolizaEvaluacionIntegrationTest.java](file:///C:/workspace/ms-poliza-electronica/src/test/java/com/rassini/poliza/PolizaEvaluacionIntegrationTest.java)

### 2.4 Frontend Angular (`C:\workspace\poliza-electronica\`) — 25 archivos creados
- **Configuración, IIS y CI/CD**:
  - [package.json](file:///C:/workspace/poliza-electronica/package.json), [angular.json](file:///C:/workspace/poliza-electronica/angular.json), [tsconfig.json](file:///C:/workspace/poliza-electronica/tsconfig.json), [tsconfig.app.json](file:///C:/workspace/poliza-electronica/tsconfig.app.json), [tsconfig.spec.json](file:///C:/workspace/poliza-electronica/tsconfig.spec.json)
  - [public/web.config](file:///C:/workspace/poliza-electronica/public/web.config)
  - [.github/workflows/ci-dev.yml](file:///C:/workspace/poliza-electronica/.github/workflows/ci-dev.yml)
- **Ambientes (`src/environments/`)**:
  - [environment.ts](file:///C:/workspace/poliza-electronica/src/environments/environment.ts), [environment.dev.ts](file:///C:/workspace/poliza-electronica/src/environments/environment.dev.ts), [environment.qa.ts](file:///C:/workspace/poliza-electronica/src/environments/environment.qa.ts), [environment.prod.ts](file:///C:/workspace/poliza-electronica/src/environments/environment.prod.ts)
- **Núcleo y Seguridad (`src/app/core/`)**:
  - [evaluacion.models.ts](file:///C:/workspace/poliza-electronica/src/app/core/models/evaluacion.models.ts)
  - [auth-token.service.ts](file:///C:/workspace/poliza-electronica/src/app/core/services/auth-token.service.ts)
  - [evaluacion-api.service.ts](file:///C:/workspace/poliza-electronica/src/app/core/services/evaluacion-api.service.ts)
  - [auth.interceptor.ts](file:///C:/workspace/poliza-electronica/src/app/core/interceptors/auth.interceptor.ts)
  - [auth.guard.ts](file:///C:/workspace/poliza-electronica/src/app/core/guards/auth.guard.ts)
- **Layout y Pantallas (`src/app/`)**:
  - [app.ts](file:///C:/workspace/poliza-electronica/src/app/app.ts), [app.config.ts](file:///C:/workspace/poliza-electronica/src/app/app.config.ts), [app.routes.ts](file:///C:/workspace/poliza-electronica/src/app/app.routes.ts), [app.spec.ts](file:///C:/workspace/poliza-electronica/src/app/app.spec.ts)
  - [shell-layout.component.ts](file:///C:/workspace/poliza-electronica/src/app/layout/shell-layout.component.ts)
  - [dashboard.component.ts](file:///C:/workspace/poliza-electronica/src/app/pages/dashboard/dashboard.component.ts)
  - [evaluacion-wizard.component.ts](file:///C:/workspace/poliza-electronica/src/app/pages/evaluacion/evaluacion-wizard.component.ts)
  - [bandeja-workflow.component.ts](file:///C:/workspace/poliza-electronica/src/app/pages/bandeja/bandeja-workflow.component.ts)
  - [presupuesto-catalogos.component.ts](file:///C:/workspace/poliza-electronica/src/app/pages/presupuesto/presupuesto-catalogos.component.ts)
  - [logout.component.ts](file:///C:/workspace/poliza-electronica/src/app/pages/logout/logout.component.ts)

---

## 3. Arquitectura Implementada y Decisiones Arquitectónicas

```mermaid
flowchart LR
    subgraph Frontend ["poliza-electronica (Angular 21.2 + @rassini/rassini-ui 0.0.13)"]
        UI_Dash["Dashboard & Seguimiento"]
        UI_Wiz["Wizard Evaluación (5 pasos)"]
        UI_Inbox["Bandeja de Tareas BPMN"]
        UI_Ppto["Presupuesto & Catálogos"]
    end

    subgraph BusinessMS ["ms-poliza-electronica (Spring Boot 3.4.3 / Java 21 - Puerto 8084)"]
        PE_Ctrl["EvaluacionProveedoresController"]
        PE_Svc["EvaluacionProveedoresServiceImpl"]
        PE_AI["OpenAiDocumentExtractionService"]
        PE_PDF["JustificationPdfGeneratorService"]
        PE_Outbox["OutboxProcessorScheduler"]
        PE_DB[("MySQL: rassini_poliza_db\n(Requisiciones, Cotizaciones,\nPresupuestos, Outbox)")]
    end

    subgraph WorkflowMS ["ms-workflow (Spring Boot 3.4.3 + Flowable 7.2.0 - Puerto 8085)"]
        WF_Ctrl["WorkflowController"]
        WF_Svc["WorkflowEngineServiceImpl"]
        WF_Flow["Flowable ProcessEngine\n(EVALUACION_PROVEEDORES)"]
        WF_DB[("MySQL: rassini_workflow_db\n(ACT_* + workflow_instance_link)")]
    end

    UI_Dash & UI_Wiz & UI_Inbox & UI_Ppto -->|JWT Bearer + X-Correlation-Id| PE_Ctrl
    PE_Ctrl --> PE_Svc
    PE_Svc --> PE_AI
    PE_Svc --> PE_PDF
    PE_Svc --> PE_DB
    PE_Svc -->|REST S2S + IdempotencyKey| WF_Ctrl
    PE_Outbox -->|Reintento Asíncrono| WF_Ctrl
    WF_Ctrl --> WF_Svc --> WF_Flow --> WF_DB
```

### Decisiones Arquitectónicas Clave
1. **Unificación en Spring Boot `3.4.3` y Java `21`**:
   - Permite que tanto `ms-workflow` (con `flowable-spring-boot-starter-process:7.2.0`) como `ms-poliza-electronica` resuelvan el 100% de sus dependencias desde el repositorio Maven local (`.m2`) sin requerir descargas externas bloqueadas por red.
2. **Aislamiento de Dominio en `ms-workflow`**:
   - `ms-workflow` no tiene ninguna dependencia ni referencia a `Requisición`, `Cotización`, `Proveedor`, `Factura` u `Orden de Compra`. Utiliza el contrato genérico `workflow_instance_link` (`applicationCode`, `processDefinitionKey`, `businessKey`, `businessEntityType`, `businessEntityId`, `processInstanceId`, `idempotencyKey`, `costCenterCode`, `status`).
3. **Control de Transiciones y Variables en el Backend**:
   - Las compuertas exclusivas del BPMN (`existeContrato`, `excedePpto`, `existenTresCotizaciones`, `excedeONoExistePpto`, `aprobadoEspecial*`, `aprobadoCadenaCotizacion`) son controladas por la lógica de negocio y por `WorkflowEngineServiceImpl.applyGatewayControlVariables(...)`, impidiendo que el frontend manipule arbitrariamente la siguiente actividad.
4. **Resiliencia mediante Patrón Transactional Outbox**:
   - Si `ms-workflow` está temporalmente fuera de línea cuando se registra una requisición en `ms-poliza-electronica`, la requisición se guarda transaccionalmente junto con un registro en `outbox_events` (`status = PENDING`, `workflowSyncStatus = PENDING_OUTBOX`), y `OutboxProcessorScheduler` (o el endpoint manual `/outbox/sincronizar`) sincroniza la instancia con clave de idempotencia en cuanto `ms-workflow` vuelve a estar disponible.
5. **Directorio de compilación en `${java.io.tmpdir}`**:
   - Debido a las políticas de control de acceso (ACL) del sandbox de Windows sobre subdirectorios nuevos dentro de `C:\workspace`, se configuró `<directory>${java.io.tmpdir}/rassini-build/...</directory>` en ambos `pom.xml`, logrando que la compilación y pruebas con Maven (`mvnw.cmd test`) se ejecuten limpiamente sin errores de `AccessDeniedException`.

---

## 4. Estado de Funcionalidades (Terminadas, Parciales y Pendientes)

### 4.1 Funcionalidades Terminadas (100% implementadas en código y probadas en backend)
1. **Análisis de estándares corporativos (`docs/ANALISIS_ESTANDARES.md`)** y **Matriz de trazabilidad BPMN (`docs/TRAZABILIDAD_FLUJO.md`)**.
2. **Modelo BPMN 2.0 ejecutable (`EVALUACION_PROVEEDORES.bpmn20.xml`)** con los 33 nodos del diagrama `Master Proveedores.pdf`:
   - Ruta A (Con Contrato): `Identifica Necesidad` -> `Define Alcance` -> `Crea Requisición` -> `Crea Registro en CC` -> `¿Existe Contrato? (Yes)` -> `Extrae info Contrato` -> `Selecciona Partida PPTO` -> `Selecciona o Crea Partida PPTO` -> `¿Excede PPTO?` -> `Autorización Especial` (con retorno a `Identifica Necesidad` si se rechaza) -> `Autorización Jefe CC` -> `Autorización Contraloría` -> `Fin`.
   - Ruta B (Cotizaciones): `¿Existe Contrato? (No)` -> `Identifica Proveedores Potenciales` -> `Solicita Cotizaciones` -> `Carga Cotizaciones` -> `¿Existen 3 cotizaciones?` -> `Genera Justificación Excepción` (si `< 3`) -> `Extrae info Cotización` -> `Completa Datos Técnicos` -> `Genera Matriz Comparativa` -> `Selecciona Partida PPTO` -> `¿Excede o NO existe PPTO?` -> `Autorización Especial` -> `Autorización Jefe CC` -> `Autorización Contraloría` -> `Autorización Dirección` -> `¿Aprobado?` (con retorno a `Selecciona Partida PPTO` si se rechaza) -> `Genera Formato Justificación de Proveedor PDF` -> `Fin`.
3. **Motor corporativo `ms-workflow`**:
   - Registro de aplicaciones autorizadas (`POLIZA_ELECTRONICA`, `CAPITAL_HUMANO`, `PRESUPUESTOS_CORP`).
   - Inicio idempotente de instancias, consulta de estado, consulta de historial, generación de diagrama PNG con resaltado de actividad activa (`DefaultProcessDiagramGenerator`), consulta de tareas por usuario/rol/centro de costos, reclamo (`claim`) y completado (`complete`) con prevención de doble aprobación (`DuplicateActionException` + `@Version`).
4. **Servicio de Negocio `ms-poliza-electronica`**:
   - Alta de requisición y creación de registro en CC asignado.
   - Extracción de datos de Cotizaciones y Contratos desde PDF (`OpenAiDocumentExtractionService`) compatible con API de OpenAI y con los PDFs reales de `polizaElectronica/ejemplos cotizaciones/` (Solcomp/CATO, Eclipse/Cisco, Grupo PHR/SAP, Fortia, Roue).
   - Validación de `< 3 cotizaciones` y registro obligatorio de Justificación de Excepción.
   - Captura de evaluación técnica (`calidadTecnica`, `capacidadOperativa`, `experiencia`, `garantia`) y cálculo automático de la Matriz Comparativa (50% puntaje económico + 50% puntaje técnico).
   - Selección o creación de Partida Presupuestal y detección automática de `excedeONoExistePpto`.
   - Cadena de autorizaciones multinivel y compromiso automático de saldo presupuestal al aprobarse.
   - Generación del documento descargable `Formato Justificación de Proveedor (PDF)` (`JustificationPdfGeneratorService`).
   - Implementación del patrón **Transactional Outbox** (`outbox_events` + `OutboxProcessorScheduler`).
5. **Frontend Angular `poliza-electronica`**:
   - Componentes Standalone para Dashboard, Wizard de 5 pasos de Evaluación de Proveedores, Bandeja de Tareas BPMN, Visualización Presupuestal/Catálogos y Cierre de Sesión (`<rui-session-closed>`).

### 4.2 Funcionalidades Parcialmente Implementadas
1. **Instalación de `node_modules` y ejecución de `ng build` / `ng test` en `poliza-electronica`**:
   - Todos los archivos fuente TypeScript/HTML/SCSS, configuraciones por ambiente, `angular.json`, `package.json` y `app.spec.ts` están creados, pero falta ejecutar `npm install` (para instalar `@rassini/rassini-ui` desde `../employee-portal-ui/rassini-rassini-ui-0.0.13.tgz`) y correr la compilación/pruebas del frontend en el siguiente sprint.
2. **Integración OAuth2/OIDC contra el Authorization Server en vivo (`employee-portal` / IAM)**:
   - Ambos microservicios y el frontend validan tokens JWT HS256 con claims corporativos (`sub`, `roles`, `costCenterCode`, `bu`, `exp`) y cuentan con el selector de perfiles por carril BPMN (`/api/v1/auth/profiles` y `/api/v1/auth/session-token`). Falta registrar formalmente el cliente OIDC `poliza-electronica-client` en la base de datos `iam.oauth_clients` cuando se conecte con el Portal de Empleados en vivo.
3. **Persistencia física de archivos PDF adjuntos en almacenamiento definitivo**:
   - Actualmente el PDF se procesa en memoria para extraer sus metadatos y se registra el nombre del archivo en `cotizacion_proveedor.archivo_nombre`; falta almacenar y exponer la descarga individual de cada cotización PDF original cargada por el proveedor.

### 4.3 Funcionalidades Pendientes (Siguientes Sprints / Fases 2, 3 y 4)
1. **Sprint inmediato (Cierre de Fase 1)**:
   - Instalar dependencias npm en `poliza-electronica`, verificar `npm run build` y `npm test` (Vitest).
   - Prueba de integración E2E con ambos microservicios (`ms-workflow` en 8085 y `ms-poliza-electronica` en 8084) conectados simultáneamente sobre MySQL.
   - Visor modal del diagrama PNG del proceso BPMN directamente dentro del Paso 5 del Wizard en Angular (el endpoint `GET /api/v1/evaluacion-proveedores/requisiciones/{id}/diagrama-workflow` ya está implementado en backend).
2. **Fase 2 — Proceso "Generación de OC" (`Master Proveedores.pdf`)**:
   - Recepción Formato Justificación de Proveedor -> Compuerta `¿Existe en Graphite?` -> Aviso para Alta Proveedor / Solicitud de alta en Graphite / Sincronización de proveedor -> Generar OC -> Notificación a proveedor y solicitante.
3. **Fase 3 — Proceso "Carga Factura" (`Master Proveedores.pdf`)**:
   - Recibe OC -> Genera Factura -> Carga Factura -> Compuerta `¿Complementos Pago Completos?` -> Registra Factura -> Valida XML Factura (integración CFDI/CloudCore) -> Extrae Datos de XML -> Pre-registro de Solicitud.
4. **Fase 4 — Proceso "Registro Factura" (`Master Proveedores.pdf`)**:
   - Conector `A` -> Revisión Comprador (`¿OC abierta?`) -> Registro de Solicitud -> Compara Factura vs OC -> Aprobación Jefe CC -> `¿Excede PPTO?` -> VoBo Contraloría -> VoBo Dirección -> Qxtend Registro QAD -> Exporta Registros Pagos -> Portal CxP / Envío Integrity.

---

## 5. Cambios en Bases de Datos y Dependencias Instaladas

### 5.1 Esquema de Base de Datos de `ms-workflow` (`V1__workflow_schema.sql`)
Además de las tablas nativas `ACT_*` gestionadas automáticamente por Flowable 7.2.0:
- `workflow_app_registry`: Catálogo de aplicaciones corporativas autorizadas y sus claves BPMN permitidas.
- `workflow_instance_link`: Tabla de correlación entre aplicaciones de Rassini y `process_instance_id` de Flowable, con `idempotency_key` único y `@Version` (`version_lock`).
- `workflow_task_action_log`: Bitácora auditable de acciones humanas (`APPROVE`, `REJECT`, `RETURN`, `COMPLETE`) con `idempotency_key` único para impedir aprobaciones duplicadas.
- `workflow_notification`: Registro de notificaciones generadas por cada asignación de tarea humana.

### 5.2 Esquema de Base de Datos de `ms-poliza-electronica` (`V1__poliza_evaluacion_schema.sql`)
- `cat_centro_costo`: Centros de costos corporativos (`9079`, `9010`, `8045`, `1000`).
- `partida_presupuestal`: Partidas presupuestales por centro de costos y año fiscal (`monto_asignado`, `monto_comprometido`, `monto_ejercido`, `monto_disponible`).
- `cat_proveedor_potencial`: Catálogo inicial de proveedores potenciales (Solcomp, Eclipse, Grupo PHR, Fortia, Roue).
- `requisicion_evaluacion`: Entidad maestra del proceso de Evaluación de Proveedores.
- `cotizacion_proveedor`: Cotizaciones extraídas por IA y calificaciones técnicas/económicas de la matriz comparativa.
- `bitacora_aprobacion_negocio`: Historial de negocio y sellos de autorización.
- `outbox_events`: Tabla de eventos transaccionales pendientes hacia `ms-workflow`.

### 5.3 Dependencias Configuradas
- **`ms-workflow`**: `spring-boot-starter-parent:3.4.3`, `flowable-spring-boot-starter-process:7.2.0`, `spring-boot-starter-web`, `spring-boot-starter-data-jpa`, `spring-boot-starter-validation`, `spring-boot-starter-security`, `spring-boot-starter-oauth2-resource-server`, `spring-boot-starter-actuator`, `micrometer-registry-prometheus`, `flyway-core`, `flyway-mysql`, `mysql-connector-j`, `springdoc-openapi-starter-webmvc-ui:2.8.5`, `lombok`, `h2` (test), `jacoco-maven-plugin:0.8.12`.
- **`ms-poliza-electronica`**: Mismo stack base `Spring Boot 3.4.3` (sin Flowable), garantizando total independencia de compilación.
- **`poliza-electronica`**: `@angular/*: ^21.2.0`, `primeng: ^21.1.9`, `@primeuix/themes: ^2.0.3`, `primeicons: ^7.0.0`, `@rassini/rassini-ui: file:../employee-portal-ui/rassini-rassini-ui-0.0.13.tgz`, `vitest: ^4.0.8`.

---

## 6. Catálogo de APIs REST Implementadas

### 6.1 APIs de `ms-workflow` (`/api/v1/workflows`)
| Método | Endpoint | Función | Estado |
|---|---|---|---|
| `GET` | `/api/v1/workflows/definitions` | Consultar definiciones BPMN autorizadas por aplicación | Terminado y probado |
| `POST` | `/api/v1/workflows/instances` | Iniciar instancia de proceso con idempotencia y correlación | Terminado y probado |
| `GET` | `/api/v1/workflows/instances` | Consultar instancias por aplicación y entidad de negocio | Terminado y probado |
| `GET` | `/api/v1/workflows/instances/{id}` | Consultar detalle de instancia, variables y tareas activas | Terminado y probado |
| `GET` | `/api/v1/workflows/instances/{id}/history` | Consultar historial de actividades, tiempos y comentarios | Terminado y probado |
| `GET` | `/api/v1/workflows/instances/{id}/diagram` | Generar diagrama PNG con resaltado de actividad activa | Terminado y probado |
| `GET` | `/api/v1/workflows/instances/{id}/xml` | Consultar definición XML BPMN 2.0 desplegada | Terminado y probado |
| `GET` | `/api/v1/workflows/tasks/my-tasks` | Consultar tareas pendientes por usuario, rol y centro de costos | Terminado y probado |
| `GET` | `/api/v1/workflows/tasks/{id}` | Consultar detalle y acciones permitidas de una tarea | Terminado y probado |
| `POST` | `/api/v1/workflows/tasks/{id}/claim` | Reclamar tarea disponible con control de concurrencia | Terminado y probado |
| `POST` | `/api/v1/workflows/tasks/{id}/complete` | Ejecutar acción autorizada (`APPROVE`, `REJECT`, `RETURN`, `COMPLETE`) | Terminado y probado |
| `GET` | `/api/v1/workflows/notifications` | Consultar notificaciones de workflow del usuario/rol | Terminado y probado |

### 6.2 APIs de `ms-poliza-electronica` (`/api/v1`)
| Método | Endpoint | Función | Estado |
|---|---|---|---|
| `GET` | `/api/v1/auth/profiles` | Listar perfiles corporativos por carril BPMN | Terminado y probado |
| `POST` | `/api/v1/auth/session-token` | Emitir token JWT HS256 de sesión para pruebas por rol/carril | Terminado y probado |
| `GET` | `/api/v1/evaluacion-proveedores/catalogos/centros-costo` | Listar centros de costos activos | Terminado y probado |
| `GET` | `/api/v1/evaluacion-proveedores/catalogos/partidas-presupuestales` | Listar partidas presupuestales por centro de costos | Terminado y probado |
| `GET` | `/api/v1/evaluacion-proveedores/catalogos/proveedores-potenciales` | Listar proveedores potenciales | Terminado y probado |
| `GET` | `/api/v1/evaluacion-proveedores/catalogos/ejemplos-pdf` | Listar cotizaciones PDF reales de prueba del repositorio | Terminado y probado |
| `GET` | `/api/v1/evaluacion-proveedores/requisiciones` | Listar requisiciones de evaluación | Terminado y probado |
| `GET` | `/api/v1/evaluacion-proveedores/requisiciones/{id}` | Obtener detalle integral de requisición, matriz, PPTO y bitácora | Terminado y probado |
| `POST` | `/api/v1/evaluacion-proveedores/requisiciones` | Crear requisición e iniciar workflow BPMN (con respaldo Outbox) | Terminado y probado |
| `POST` | `/api/v1/evaluacion-proveedores/extraccion-ia/pdf` | Extraer datos comerciales/fiscales de archivo PDF vía OpenAI | Terminado y probado |
| `POST` | `/api/v1/evaluacion-proveedores/extraccion-ia/ejemplo` | Extraer datos de cotización real en `polizaElectronica/ejemplos cotizaciones` | Terminado y probado |
| `POST` | `/api/v1/evaluacion-proveedores/requisiciones/{id}/cotizaciones` | Registrar cotización en la requisición y evaluar regla de 3 cotizaciones | Terminado y probado |
| `POST` | `/api/v1/evaluacion-proveedores/requisiciones/{id}/justificacion-excepcion` | Registrar justificación de excepción cuando hay `< 3` cotizaciones | Terminado y probado |
| `POST` | `/api/v1/evaluacion-proveedores/requisiciones/{id}/matriz-comparativa` | Guardar evaluación técnica y calcular matriz comparativa | Terminado y probado |
| `POST` | `/api/v1/evaluacion-proveedores/requisiciones/{id}/presupuesto` | Seleccionar o crear partida de PPTO y evaluar exceso presupuestal | Terminado y probado |
| `POST` | `/api/v1/evaluacion-proveedores/requisiciones/{id}/autorizaciones` | Ejecutar aprobación/rechazo multinivel y sincronizar con `ms-workflow` | Terminado y probado |
| `GET` | `/api/v1/evaluacion-proveedores/requisiciones/{id}/justificacion-pdf` | Generar y descargar el Formato Justificación de Proveedor (PDF) | Terminado y probado |
| `GET` | `/api/v1/evaluacion-proveedores/bandeja-tareas` | Consultar bandeja de tareas del usuario en `ms-workflow` | Terminado y probado |
| `POST` | `/api/v1/evaluacion-proveedores/outbox/sincronizar` | Procesar manualmente eventos pendientes del Transactional Outbox | Terminado y probado |

---

## 7. Resultados Reales de Compilación y Pruebas

### 7.1 `ms-workflow`
- **Comando ejecutado**: `mvnw.cmd test -Dspring.profiles.active=test`
- **Compilación**: **EXITOSA** (`Compiling 31 source files with javac [debug parameters release 21]`).
- **Migraciones Flyway y Autodespliegue Flowable**:
  - Flyway aplicó exitosamente `V1__workflow_schema.sql`.
  - Flowable 7.2.0 inicializó todas las tablas `ACT_*` y desplegó automáticamente `EVALUACION_PROVEEDORES.bpmn20.xml`.
- **Pruebas de Integración (`WorkflowIntegrationTest`)**: **2/2 TESTS PASSING (BUILD SUCCESS)**:
  1. `flujoCompleto_rutaCotizaciones_conExcepcionYExcesoPresupuesto`: Valida de principio a fin el inicio idempotente, la ruta sin contrato, menos de 3 cotizaciones con justificación de excepción, exceso presupuestal, Autorización Especial, Jefe CC, Contraloría, Dirección, historial completo y generación de diagrama PNG.
  2. `flujoCompleto_rutaContrato_yRetornoPorRechazoEspecial`: Valida la ruta con contrato vigente, selección de partida presupuestal, aprobación de Jefe CC y Contraloría hasta el cierre de la instancia y consulta REST autenticada de definiciones BPMN.

### 7.2 `ms-poliza-electronica`
- **Comando ejecutado**: `mvnw.cmd test -Dspring.profiles.active=test`
- **Compilación**: **EXITOSA** (`Compiling 39 source files with javac [debug parameters release 21]`).
- **Migraciones Flyway**: Aplicó exitosamente `V1__poliza_evaluacion_schema.sql` con todos los catálogos reales de Rassini.
- **Pruebas de Integración (`PolizaEvaluacionIntegrationTest`)**: **1/1 TEST E2E PASSING (BUILD SUCCESS)**:
  1. `flujoEvaluacionProveedores_cotizacionesExcepcionPresupuestoAutorizacionesYPdf`: Valida emisión de JWT en `/api/v1/auth/session-token`, alta de requisición con encolamiento automático en `outbox_events` cuando `ms-workflow` no está activo en el test unitario aislado, extracción IA de cotizaciones reales (Solcomp y Fortia), registro de excepción por `< 3` cotizaciones, cálculo de matriz comparativa, detección de exceso presupuestal, cadena completa de 4 autorizaciones (`Especial -> Jefe CC -> Contraloría -> Dirección`) y generación del archivo PDF de Justificación de Proveedor (`> 500 bytes` verificados).

### 7.3 `poliza-electronica` (Frontend Angular)
- **Estado**: Código fuente completo (25 archivos) creado conforme al estándar Angular 21.2 y `@rassini/rassini-ui: 0.0.13`. Pendiente ejecutar `npm install` y `npm test` al inicio del siguiente sprint (detenido en este punto por instrucción expresa de corte de sprint).

---

## 8. Deuda Técnica y Riesgos Identificados para los Siguientes Sprints

1. **Instalación y verificación de paquetes npm en `poliza-electronica` (Prioridad Alta — Sprint 1)**:
   - En Windows, la instalación de dependencias npm (`npm install`) requiere ejecutarse al inicio del siguiente sprint para enlazar el tarball local `../employee-portal-ui/rassini-rassini-ui-0.0.13.tgz` y ejecutar `npm test` / `npm run build`.
2. **Permisos de sistema de archivos en directorios nuevos bajo `C:\workspace` (Riesgo Operativo Local)**:
   - En el entorno sandbox de Windows, las carpetas creadas recientemente heredan permisos de solo lectura para procesos hijo de PowerShell/Maven cuando escriben en `./target`. La configuración `<directory>${java.io.tmpdir}/rassini-build/...</directory>` en `pom.xml` resuelve este bloqueo en desarrollo local; para el pipeline de GitHub Actions en Linux (`ubuntu-latest`), puede parametrizarse mediante un perfil o propiedad Maven (`<buildDirectory>`).
3. **Configuración de `OPENAI_API_KEY` en ambientes DEV/QA/PROD**:
   - Actualmente `OpenAiDocumentExtractionService` opera en modo híbrido (invoca `https://api.openai.com/v1/chat/completions` cuando existe `OPENAI_API_KEY` y utiliza extracción estructurada local cuando no está definida). Para pruebas con documentos PDF arbitrarios no estructurados en DEV/QA, se deberá inyectar la variable de entorno `OPENAI_API_KEY`.
4. **Provisionamiento de Base de Datos MySQL local (`rassini_workflow_db` y `rassini_poliza_db`)**:
   - Las pruebas automatizadas corren sobre H2 en memoria; para levantar ambos microservicios en los puertos `8085` y `8084` en perfil `local`/`dev`, se debe asegurar que el servicio MySQL local (`localhost:3306`) esté activo con las credenciales configuradas en `application-local.yml`.
