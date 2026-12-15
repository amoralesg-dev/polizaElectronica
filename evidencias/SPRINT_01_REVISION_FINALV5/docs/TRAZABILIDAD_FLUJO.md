# Matriz de Trazabilidad del Proceso BPMN — Evaluación de Proveedores

**Proyecto:** Póliza Electrónica (Fase 1) y Plataforma Corporativa de Workflows (`ms-workflow`)  
**Fuente Oficial del Proceso:** `Master Proveedores.pdf` — Diagrama "Evaluación de Proveedores"  
**Clave de Definición BPMN (`processDefinitionKey`):** `EVALUACION_PROVEEDORES`  
**Código de Aplicación (`applicationCode`):** `POLIZA_ELECTRONICA`  
**Tipo de Entidad de Negocio (`businessEntityType`):** `REQUISICION`  

---

## 1. Descripción General del Proceso Oficial (`Master Proveedores.pdf`)

El diagrama oficial del proceso **"Evaluación de Proveedores"** consta de **dos carriles (lanes)** principales:

1. **Carril 1 — Solicitante**: Actividades ejecutadas por el usuario solicitante y los niveles de autorización cuando el flujo proviene de un **Contrato vigente** (`Existe Contrato = Yes`), así como las tareas de captura y selección de partida presupuestal.
2. **Carril 2 — Portal Proveedores**: Actividades automatizadas del sistema/portal (creación de registro en CC asignado, extracción de información de cotizaciones mediante IA, generación de matriz comparativa, generación de formato PDF de justificación de proveedor) y las autorizaciones correspondientes a la ruta de **Cotizaciones** (`Existe Contrato = No`).

Adicionalmente, el diagrama define el conector de enlace **`A`**, el cual conecta la salida de la actividad `Crea Requisición` con el inicio de los procesos posteriores (`Registro Factura` / `Generación de OC`), dejando la arquitectura preparada para las Fases 2, 3 y 4 sin modificar el proceso de la Fase 1.

---

## 2. Matriz de Trazabilidad Completa (Diagrama Original vs BPMN 2.0)

| # | Actividad / Elemento del Diagrama Original | Tipo BPMN 2.0 | Identificador BPMN (`id`) | Carril / Responsable (`Role / Candidate Group`) | Condición de Entrada | Condición de Salida / Transiciones |
|---|---|---|---|---|---|---|
| 1 | **Inicio del Proceso** | `startEvent` | `start_evaluacion_proveedores` | `SOLICITANTE` (Iniciador) | Solicitud de inicio de evaluación de proveedores en Póliza Electrónica. | Flujo directo hacia `ut_identifica_necesidad` (o auto-completado al crear requisición). |
| 2 | **Identifica Necesidad** | `userTask` | `ut_identifica_necesidad` | Carril Solicitante (`ROLE_SOLICITANTE`) | Inicio del proceso o retorno por rechazo desde `Autorización Especial` (vía Contrato o vía Cotizaciones). | Necesidad documentada (`descripcionNecesidad`) -> avanza a `ut_define_alcance`. |
| 3 | **Define Alcance** | `userTask` | `ut_define_alcance` | Carril Solicitante (`ROLE_SOLICITANTE`) | `ut_identifica_necesidad` completada. | Alcance técnico/funcional definido (`alcance`) -> avanza a `ut_crea_requisicion`. |
| 4 | **Crea Requisición** *(con enlace a Conector A)* | `userTask` | `ut_crea_requisicion` | Carril Solicitante (`ROLE_SOLICITANTE`) | `ut_define_alcance` completada. | Requisición formalizada con centro de costos del usuario y monto estimado -> avanza a `st_crea_registro_cc`. |
| 5 | **Crea Registro en CC asignado a Usuario** | `serviceTask` | `st_crea_registro_cc` | Carril Portal Proveedores (`SYSTEM` / Automática) | `ut_crea_requisicion` completada. | Vincula formalmente el registro al Centro de Costos (`costCenterCode`) asignado al usuario -> avanza a compuerta `gw_existe_contrato`. |
| 6 | **¿Existe Contrato?** | `exclusiveGateway` | `gw_existe_contrato` | Carril Solicitante (`SYSTEM` evaluación variable `existeContrato`) | Registro en CC creado. | - **`Yes`** (`${existeContrato == true}`): avanza a `st_extrae_info_contrato` (Ruta A: Con Contrato).<br>- **`No`** (`${existeContrato == false}`): avanza a `ut_identifica_proveedores` (Ruta B: Sin Contrato / Cotizaciones). |
| 7 | **Extrae información de Contrato** *(Precio, Condiciones Comerciales, Días Crédito, Monto IVA)* | `serviceTask` | `st_extrae_info_contrato` | Carril Solicitante (`SYSTEM` / OpenAI Extraction) | `gw_existe_contrato == Yes` y documento de contrato adjunto. | Datos del contrato extraídos (`precio`, `condicionesComerciales`, `diasCredito`, `montoIva`) -> avanza a `ut_selecciona_partida_ppto_contrato`. |
| 8 | **Selecciona Partida de PPTO** *(Ruta Contrato)* | `userTask` | `ut_selecciona_partida_ppto_contrato` | Carril Solicitante (`ROLE_SOLICITANTE`) | `st_extrae_info_contrato` completada. | Partida presupuestal existente seleccionada o necesidad de nueva partida indicada -> avanza a `ut_selecciona_crea_partida_ppto`. |
| 9 | **Selecciona o Crea Partida de PPTO** *(Ruta Contrato)* | `userTask` | `ut_selecciona_crea_partida_ppto` | Carril Solicitante (`ROLE_SOLICITANTE`) | `ut_selecciona_partida_ppto_contrato` completada. | Partida presupuestal asignada/creada y evaluación de suficiencia presupuestal (`excedePpto`) calculada -> avanza a `gw_excede_ppto_contrato`. |
| 10 | **¿Excede PPTO?** *(Ruta Contrato)* | `exclusiveGateway` | `gw_excede_ppto_contrato` | Carril Solicitante (`SYSTEM` evaluación variable `excedePpto`) | Partida de presupuesto verificada contra el monto del contrato. | - **`Yes`** (`${excedePpto == true}`): avanza a `ut_autorizacion_especial_contrato`.<br>- **`No`** (`${excedePpto == false}`): avanza directo a `ut_autorizacion_jefe_cc_contrato`. |
| 11 | **Autorización Especial** *(Ruta Contrato)* | `userTask` | `ut_autorizacion_especial_contrato` | Carril Solicitante (`ROLE_ESPECIAL` / `ROLE_DIRECCION`) | `gw_excede_ppto_contrato == Yes` (El contrato excede el presupuesto disponible). | Decisión registrada en `aprobadoEspecialContrato` -> avanza a compuerta `gw_aprobado_especial_contrato`. |
| 12 | **¿Aprobado?** *(Autorización Especial Ruta Contrato)* | `exclusiveGateway` | `gw_aprobado_especial_contrato` | Carril Solicitante (`SYSTEM` evaluación `aprobadoEspecialContrato`) | `ut_autorizacion_especial_contrato` completada. | - **`Yes`** (`${aprobadoEspecialContrato == true}`): avanza a `ut_autorizacion_jefe_cc_contrato`.<br>- **`No`** (`${aprobadoEspecialContrato == false}`): retorna en bucle (flecha roja) a `ut_identifica_necesidad`. |
| 13 | **Autorización Jefe CC** *(Ruta Contrato)* | `userTask` | `ut_autorizacion_jefe_cc_contrato` | Carril Solicitante (`ROLE_JEFE_CC` + Centro de Costos) | `gw_excede_ppto_contrato == No` **o** `gw_aprobado_especial_contrato == Yes`, o retorno por ajuste desde `ut_autorizacion_contraloria_contrato`. | - **Aprueba** (`${aprobadoJefeCcContrato == true}`): avanza a `ut_autorizacion_contraloria_contrato`.<br>- **Rechaza / Devuelve** (`${aprobadoJefeCcContrato == false}`): retorna a `ut_selecciona_crea_partida_ppto`. |
| 14 | **Autorización Contraloría** *(Ruta Contrato)* | `userTask` | `ut_autorizacion_contraloria_contrato` | Carril Solicitante (`ROLE_CONTRALORIA`) | `ut_autorizacion_jefe_cc_contrato` aprobada. | - **Aprueba** (`${aprobadoContraloriaContrato == true}`): avanza a `end_proceso_contrato` (Fin del flujo de contrato).<br>- **Rechaza / Devuelve** (`${aprobadoContraloriaContrato == false}`): retorna a `ut_autorizacion_jefe_cc_contrato`. |
| 15 | **Fin Evaluación por Contrato** | `endEvent` | `end_proceso_contrato` | Carril Solicitante | `ut_autorizacion_contraloria_contrato` aprobada (`Yes`). | Instancia de proceso finalizada en estado `COMPLETED` (habilita Conector `A`). |
| 16 | **Identifica Proveedores Potenciales** | `userTask` | `ut_identifica_proveedores` | Carril Solicitante (`ROLE_SOLICITANTE`) | `gw_existe_contrato == No` (No existe contrato vigente). | Lista de proveedores potenciales identificada -> avanza a `ut_solicita_cotizaciones`. |
| 17 | **Solicita Cotizaciones** | `userTask` | `ut_solicita_cotizaciones` | Carril Solicitante (`ROLE_SOLICITANTE`) | `ut_identifica_proveedores` completada. | Solicitudes de cotización enviadas a proveedores -> avanza a `ut_carga_cotizaciones`. |
| 18 | **Carga Cotizaciones** | `userTask` | `ut_carga_cotizaciones` | Carril Solicitante (`ROLE_SOLICITANTE`) | `ut_solicita_cotizaciones` completada. | Archivos PDF de cotizaciones adjuntados y conteo de cotizaciones (`cantidadCotizaciones`) determinado -> avanza a `gw_existen_3_cotizaciones`. |
| 19 | **¿Existen 3 cotizaciones?** | `exclusiveGateway` | `gw_existen_3_cotizaciones` | Carril Portal Proveedores (`SYSTEM` evaluación `existenTresCotizaciones`) | `ut_carga_cotizaciones` completada. | - **`Yes`** (`${existenTresCotizaciones == true}`, `cantidadCotizaciones >= 3`): avanza directo a `st_extrae_info_cotizacion`.<br>- **`No`** (`${existenTresCotizaciones == false}`, `cantidadCotizaciones < 3`): avanza a `ut_genera_justificacion_excepcion`. |
| 20 | **Genera Justificación Excepción** | `userTask` | `ut_genera_justificacion_excepcion` | Carril Portal Proveedores (`ROLE_SOLICITANTE`) | `gw_existen_3_cotizaciones == No` (Menos de 3 cotizaciones cargadas). | Justificación de excepción por proveedor único/urgencia registrada (`justificacionExcepcion`) -> converge hacia `st_extrae_info_cotizacion`. |
| 21 | **Extrae información de Cotización** *(RFC, Precio, Tiempo de Entrega, Condiciones Comerciales, Días Crédito, Monto IVA, Cumplimiento Fiscal y Legal)* | `serviceTask` | `st_extrae_info_cotizacion` | Carril Portal Proveedores (`SYSTEM` / OpenAI Extraction) | `gw_existen_3_cotizaciones == Yes` **o** `ut_genera_justificacion_excepcion` completada. | Datos comerciales y fiscales extraídos de cada cotización PDF -> avanza a `ut_completa_datos_evaluacion`. |
| 22 | **Completa Datos** *(Calidad Técnica, Capacidad Operativa, Experiencia, Garantía)* | `userTask` | `ut_completa_datos_evaluacion` | Carril Solicitante (`ROLE_SOLICITANTE`) | `st_extrae_info_cotizacion` completada. | Calificaciones cualitativas/técnicas capturadas para cada proveedor cotizado -> avanza a `st_genera_matriz_comparativa`. |
| 23 | **Genera Matriz Comparativa** | `serviceTask` | `st_genera_matriz_comparativa` | Carril Portal Proveedores (`SYSTEM` / Automática) | `ut_completa_datos_evaluacion` completada. | Matriz comparativa económica y técnica consolidada y proveedor recomendado/seleccionado determinado -> avanza a `ut_selecciona_partida_ppto_cotizacion`. |
| 24 | **Selecciona Partida de PPTO** *(Ruta Cotizaciones)* | `userTask` | `ut_selecciona_partida_ppto_cotizacion` | Carril Solicitante (`ROLE_SOLICITANTE`) | `st_genera_matriz_comparativa` completada, o retorno por rechazo en `gw_aprobado_cotizaciones == No`. | Partida presupuestal vinculada y validación presupuestal (`excedeONoExistePpto`) calculada -> avanza a `gw_excede_no_existe_ppto`. |
| 25 | **¿Excede o NO existe PPTO?** | `exclusiveGateway` | `gw_excede_no_existe_ppto` | Carril Portal Proveedores (`SYSTEM` evaluación `excedeONoExistePpto`) | `ut_selecciona_partida_ppto_cotizacion` completada. | - **`Yes`** (`${excedeONoExistePpto == true}`): avanza a `ut_autorizacion_especial_cotizacion`.<br>- **`No`** (`${excedeONoExistePpto == false}`): avanza directo a `ut_autorizacion_jefe_cc_cotizacion`. |
| 26 | **Autorización Especial** *(Ruta Cotizaciones)* | `userTask` | `ut_autorizacion_especial_cotizacion` | Carril Portal Proveedores (`ROLE_ESPECIAL` / `ROLE_DIRECCION`) | `gw_excede_no_existe_ppto == Yes` (El monto excede el presupuesto o no existe partida presupuestada). | Decisión registrada en `aprobadoEspecialCotizacion` -> avanza a compuerta `gw_aprobado_especial_cotizacion`. |
| 27 | **¿Aprobado?** *(Autorización Especial Ruta Cotizaciones)* | `exclusiveGateway` | `gw_aprobado_especial_cotizacion` | Carril Portal Proveedores (`SYSTEM` evaluación `aprobadoEspecialCotizacion`) | `ut_autorizacion_especial_cotizacion` completada. | - **`Yes`** (`${aprobadoEspecialCotizacion == true}`): avanza a `ut_autorizacion_jefe_cc_cotizacion`.<br>- **`No`** (`${aprobadoEspecialCotizacion == false}`): retorna en bucle (flecha roja inferior) a `ut_identifica_necesidad`. |
| 28 | **Autorización Jefe CC** *(Ruta Cotizaciones)* | `userTask` | `ut_autorizacion_jefe_cc_cotizacion` | Carril Portal Proveedores (`ROLE_JEFE_CC` + Centro de Costos) | `gw_excede_no_existe_ppto == No` **o** `gw_aprobado_especial_cotizacion == Yes`. | Decisión registrada -> avanza a `ut_autorizacion_contraloria_cotizacion` (o si rechaza, encamina a `gw_aprobado_cotizaciones`). |
| 29 | **Autorización Contraloría** *(Ruta Cotizaciones)* | `userTask` | `ut_autorizacion_contraloria_cotizacion` | Carril Portal Proveedores (`ROLE_CONTRALORIA`) | `ut_autorizacion_jefe_cc_cotizacion` completada. | Decisión registrada -> avanza a `ut_autorizacion_direccion_cotizacion`. |
| 30 | **Autorización Dirección** *(Ruta Cotizaciones)* | `userTask` | `ut_autorizacion_direccion_cotizacion` | Carril Portal Proveedores (`ROLE_DIRECCION`) | `ut_autorizacion_contraloria_cotizacion` completada. | Decisión consolidada en `aprobadoCadenaCotizacion` -> avanza a compuerta `gw_aprobado_cotizaciones`. |
| 31 | **Compuerta de Decisión de Autorizaciones** *(Yes / No tras cadena Jefe CC -> Contraloría -> Dirección)* | `exclusiveGateway` | `gw_aprobado_cotizaciones` | Carril Portal Proveedores (`SYSTEM` evaluación `aprobadoCadenaCotizacion`) | Evaluación del resultado de la cadena de autorización (`Jefe CC`, `Contraloría`, `Dirección`). | - **`Yes`** (`${aprobadoCadenaCotizacion == true}`): avanza a `st_genera_formato_justificacion_pdf`.<br>- **`No`** (`${aprobadoCadenaCotizacion == false}`): retorna (flecha roja superior) a `ut_selecciona_partida_ppto_cotizacion`. |
| 32 | **Genera Formato Justificación de Proveedor (PDF)** | `serviceTask` | `st_genera_formato_justificacion_pdf` | Carril Portal Proveedores (`SYSTEM` / Generador PDF) | `gw_aprobado_cotizaciones == Yes`. | Documento oficial `Formato Justificación de Proveedor.pdf` generado y registrado en la requisición -> avanza a `end_evaluacion_proveedores`. |
| 33 | **Fin Evaluación de Proveedores** | `endEvent` | `end_evaluacion_proveedores` | Carril Portal Proveedores | `st_genera_formato_justificacion_pdf` completada. | Instancia de proceso finalizada en estado `COMPLETED` (lista para `Recepción Formato Justificación de Proveedor` en Fase 2: `Generación de OC`). |

---

## 3. Diagrama Mermaid Equivalente al Flujo Oficial

```mermaid
flowchart TD
    Start((Inicio)) --> A1[1. Identifica Necesidad<br/>ut_identifica_necesidad]
    A1 --> A2[2. Define Alcance<br/>ut_define_alcance]
    A2 --> A3[3. Crea Requisición<br/>ut_crea_requisicion]
    A3 --> A4[4. Crea Registro en CC asignado a Usuario<br/>st_crea_registro_cc]
    A4 --> GW1{5. ¿Existe Contrato?<br/>gw_existe_contrato}

    %% RUTA A: EXISTE CONTRATO (YES)
    GW1 -- Yes --> C1[6. Extrae información de Contrato<br/>st_extrae_info_contrato]
    C1 --> C2[7. Selecciona Partida de PPTO<br/>ut_selecciona_partida_ppto_contrato]
    C2 --> C3[8. Selecciona o Crea Partida de PPTO<br/>ut_selecciona_crea_partida_ppto]
    C3 --> GW_C1{9. ¿Excede PPTO?<br/>gw_excede_ppto_contrato}
    GW_C1 -- Yes --> C4[10. Autorización Especial<br/>ut_autorizacion_especial_contrato]
    C4 --> GW_C2{11. ¿Aprobado?<br/>gw_aprobado_especial_contrato}
    GW_C2 -- No --> A1
    GW_C2 -- Yes --> C5[12. Autorización Jefe CC<br/>ut_autorizacion_jefe_cc_contrato]
    GW_C1 -- No --> C5
    C5 -- No --> C3
    C5 -- Yes --> C6[13. Autorización Contraloría<br/>ut_autorizacion_contraloria_contrato]
    C6 -- No --> C5
    C6 -- Yes --> EndC((Fin Contrato<br/>end_proceso_contrato))

    %% RUTA B: NO EXISTE CONTRATO -> COTIZACIONES (NO)
    GW1 -- No --> Q1[14. Identifica Proveedores Potenciales<br/>ut_identifica_proveedores]
    Q1 --> Q2[15. Solicita Cotizaciones<br/>ut_solicita_cotizaciones]
    Q2 --> Q3[16. Carga Cotizaciones<br/>ut_carga_cotizaciones]
    Q3 --> GW_Q1{17. ¿Existen 3 cotizaciones?<br/>gw_existen_3_cotizaciones}
    GW_Q1 -- No --> Q4[18. Genera Justificación Excepción<br/>ut_genera_justificacion_excepcion]
    GW_Q1 -- Yes --> Q5[19. Extrae información de Cotización<br/>st_extrae_info_cotizacion]
    Q4 --> Q5
    Q5 --> Q6[20. Completa Datos Técnicos<br/>ut_completa_datos_evaluacion]
    Q6 --> Q7[21. Genera Matriz Comparativa<br/>st_genera_matriz_comparativa]
    Q7 --> Q8[22. Selecciona Partida de PPTO<br/>ut_selecciona_partida_ppto_cotizacion]
    Q8 --> GW_Q2{23. ¿Excede o NO existe PPTO?<br/>gw_excede_no_existe_ppto}
    GW_Q2 -- Yes --> Q9[24. Autorización Especial<br/>ut_autorizacion_especial_cotizacion]
    Q9 --> GW_Q3{25. ¿Aprobado?<br/>gw_aprobado_especial_cotizacion}
    GW_Q3 -- No --> A1
    GW_Q3 -- Yes --> Q10[26. Autorización Jefe CC<br/>ut_autorizacion_jefe_cc_cotizacion]
    GW_Q2 -- No --> Q10
    Q10 --> Q11[27. Autorización Contraloría<br/>ut_autorizacion_contraloria_cotizacion]
    Q11 --> Q12[28. Autorización Dirección<br/>ut_autorizacion_direccion_cotizacion]
    Q12 --> GW_Q4{29. ¿Aprobado?<br/>gw_aprobado_cotizaciones}
    GW_Q4 -- No --> Q8
    GW_Q4 -- Yes --> Q13[30. Genera Formato Justificación de Proveedor PDF<br/>st_genera_formato_justificacion_pdf]
    Q13 --> EndQ((Fin Evaluación<br/>end_evaluacion_proveedores))
```

---

## 4. Variables de Control del Proceso en `ms-workflow`

Para mantener a `ms-workflow` 100% genérico y desacoplado de las entidades de negocio de Póliza Electrónica, las compuertas del BPMN evalúan únicamente variables primitivas enviadas por la aplicación autorizada al completar cada tarea:

| Variable de Proceso | Tipo | Compuerta que la evalúa | Significado |
|---|---|---|---|
| `existeContrato` | `Boolean` | `gw_existe_contrato` | `true` si existe contrato vigente para la necesidad; `false` si requiere cotizaciones. |
| `excedePpto` | `Boolean` | `gw_excede_ppto_contrato` | `true` si el monto del contrato supera el presupuesto disponible de la partida seleccionada. |
| `aprobadoEspecialContrato` | `Boolean` | `gw_aprobado_especial_contrato` | `true` si la Autorización Especial aprueba el exceso presupuestal en ruta de contrato; `false` si rechaza y devuelve a `Identifica Necesidad`. |
| `aprobadoJefeCcContrato` | `Boolean` | Flujo de salida de `ut_autorizacion_jefe_cc_contrato` | `true` si Jefe de CC aprueba; `false` si devuelve a `Selecciona o Crea Partida de PPTO`. |
| `aprobadoContraloriaContrato` | `Boolean` | Flujo de salida de `ut_autorizacion_contraloria_contrato` | `true` si Contraloría aprueba y finaliza; `false` si devuelve a `Autorización Jefe CC`. |
| `existenTresCotizaciones` | `Boolean` | `gw_existen_3_cotizaciones` | `true` si se cargaron al menos 3 cotizaciones; `false` si se cargaron menos de 3 y requiere justificación de excepción. |
| `excedeONoExistePpto` | `Boolean` | `gw_excede_no_existe_ppto` | `true` si la cotización seleccionada excede el presupuesto o no existe partida presupuestal. |
| `aprobadoEspecialCotizacion` | `Boolean` | `gw_aprobado_especial_cotizacion` | `true` si la Autorización Especial aprueba el exceso o falta de presupuesto; `false` si rechaza y devuelve a `Identifica Necesidad`. |
| `aprobadoCadenaCotizacion` | `Boolean` | `gw_aprobado_cotizaciones` | `true` si la cadena `Jefe CC -> Contraloría -> Dirección` aprueba; `false` si se rechaza/devuelve a `Selecciona Partida de PPTO`. |
| `costCenterCode` | `String` | Asignación de tareas | Código del centro de costos asignado al usuario para filtrar tareas por centro de costos (`candidateGroups` / `costCenterCode`). |
| `requestedBy` | `String` | Asignación de tareas de Solicitante | Username del solicitante dueño de la requisición (`${requestedBy}`). |
