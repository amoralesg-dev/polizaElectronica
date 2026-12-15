# Plan de Colaboración — AGY y Segundo Desarrollador BPMN

## 1. División Clara de Responsabilidades

| Rol | Responsabilidad Principal | Qué NO Debe Hacer |
|---|---|---|
| **AGY (Arquitectura y Motor)** | Mantener `ms-workflow` genérico, seguridad OAuth2/IAM, `ms-poliza-electronica` (integración de negocio), revisión de PRs BPMN y pruebas de no regresión. | No duplicar el modelado de los flujos verdes asignados al Desarrollador BPMN. |
| **Desarrollador 2 (Modelado BPMN)** | Modelar los flujos verdes de `Master Proveedores.pdf` (`GENERACION_OC`, `CARGA_FACTURA`, `REGISTRO_FACTURA`, etc.) en `ms-workflow/src/main/resources/processes/`, agregar migración de registro en `workflow_app_registry` y pruebas de integración JUnit. | No modificar `WorkflowEngineServiceImpl`, no crear microservicios nuevos, no alterar `EVALUACION_PROVEEDORES.bpmn20.xml` ni roles IAM sin autorización. |

---

## 2. Flujo de Trabajo Propuesto por Proceso BPMN
1. **Alineación funcional (Negocio):** resolver las preguntas aplicables en `PREGUNTAS_PENDIENTES_NEGOCIO.xlsx` antes de codificar compuertas con reglas no definidas.
2. **Diseño y revisión de contrato:** validar con AGY la lista de `taskDefinitionKey`, `candidateGroups` (permisos IAM) y variables de compuerta (`lastAction` + variables de negocio provistas por `ms-poliza-electronica`).
3. **Implementación por Desarrollador 2:**
   - Crear `<PROCESO>.bpmn20.xml` con BPMN-DI siguiendo `CONTRATO_TECNICO_DESARROLLO_BPMN.md`.
   - Agregar migración Flyway idempotente `V<N>__register_<proceso>.sql`.
   - Crear `<Proceso>IntegrationTest.java` cubriendo `APPROVE`, `REJECT`, `RETURN`, seguridad y diagrama PNG.
4. **Revisión y aceptación (AGY):**
   - Ejecutar `mvn test` completo (0 fallos, no regresión de `EVALUACION_PROVEEDORES` ni `DEMO_SOLICITUD_DOS_PASOS`).
   - Verificar ausencia de lógica específica en `WorkflowEngineServiceImpl`.
   - Validar colección Postman del nuevo proceso en LOCAL.

---

## 3. Secuencia Recomendada de Incorporación
1. **Semana 1 (Onboarding):** revisar `DEMO_SOLICITUD_DOS_PASOS.bpmn20.xml` y `DemoSolicitudDosPasosIntegrationTest.java` como plantilla de referencia ejecutable.
2. **Semana 2:** modelar el primer flujo verde priorizado (una vez cerradas sus preguntas de negocio de `PREGUNTAS_PENDIENTES_NEGOCIO.xlsx`).
3. **Semanas siguientes:** iterar los flujos restantes en paralelo al desarrollo de pantallas e integraciones en `ms-poliza-electronica`.
