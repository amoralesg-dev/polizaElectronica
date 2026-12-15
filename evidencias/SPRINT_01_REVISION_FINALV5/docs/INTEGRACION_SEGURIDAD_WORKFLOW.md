# Integración de Seguridad — ms-poliza-electronica ↔ ms-workflow ↔ IAM corporativo

**Estado:** propuesta para revisión. **No se ha modificado código.**
Contexto: [ARQUITECTURA_SEGURIDAD_CORPORATIVA.md](file:///C:/workspace/docs/ARQUITECTURA_SEGURIDAD_CORPORATIVA.md) · [MATRIZ_ROLES_PERMISOS_POLIZA.md](file:///C:/workspace/docs/MATRIZ_ROLES_PERMISOS_POLIZA.md)

---

## 1. Principios

1. **Una sola fuente de identidad y privilegios:** el IAM del Portal de Empleados (`iam`). Ni Póliza ni ms-workflow emiten tokens, crean usuarios ni asignan roles.
2. **Un solo tipo de token de usuario:** access token RS256 del issuer `…/employee-portal`, validado contra `/oauth2/jwks`.
3. **Dos identidades independientes en cada llamada S2S:** *quién llama* (servicio consumidor) y *en nombre de quién* (JWT del usuario). Ninguna sustituye a la otra.
4. **Nada de comodines:** ningún `ROLE_ADMIN`, `IAM_ADMIN` ni `ROLE_SERVICE` evade una validación de negocio.
5. **ms-workflow no conoce Póliza:** no tiene ningún código de rol ni de permiso de aplicación en su código fuente.

---

## 2. ms-poliza-electronica (resource server)

| Cambio | Hoy | Propuesto |
|---|---|---|
| Decodificador JWT | HS256 con secreto local ([SecurityConfig.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/config/SecurityConfig.java#L83-L89)) | `spring.security.oauth2.resourceserver.jwt.issuer-uri=${IAM_ISSUER_URI}` (RS256 + JWKS). En el perfil `test` se usa un JWKS de prueba local con llave RSA de test, nunca un emisor HTTP. |
| Emisión de tokens | `AuthSessionController` (`/api/v1/auth/session-token`) | **Se elimina.** En `local` se usa el Authorization Server local (`http://localhost:8083/employee-portal`) con usuarios de prueba dados de alta en el `iam` local. |
| Conversión de authorities | `roles`, `scope`, `costCenterCode` → `ROLE_*`, `CC_*` | Authorities = `permissions` del JWT **filtradas por el prefijo `POLIZA_`**. Los `roles` se exponen solo para mostrarlos, no para autorizar. `businessUnits` y `hasAllBusinessUnits` se exponen en un `RassiniPrincipal`. |
| Autorización por operación | Ninguna en `ejecutarAutorizacion` | `@PreAuthorize("hasAuthority('POLIZA_EV_COTIZACION_CARGAR')")`, etc., en cada endpoint según la matriz. |
| Autorización por etapa | — | Mapa **configurable** etapa → permiso requerido (`EtapaPermisoPolicy`), p. ej. `AUTORIZACION_JEFE_CC → POLIZA_EV_AUT_JEFE_CC`. |
| Autorización por CC/BU | — | `cat_centro_costo.responsable_username = sub` para Jefe CC; BU de la requisición ∈ `businessUnits` del token. |
| SoD | — | `solicitante_username ≠ sub` en toda aprobación; un usuario no aprueba dos niveles. |
| Llamada a ms-workflow | Headers `X-Acting-*` + `roles + ",ROLE_ADMIN"` ([EvaluacionProveedoresServiceImpl.java](file:///C:/workspace/ms-poliza-electronica/src/main/java/com/rassini/poliza/service/impl/EvaluacionProveedoresServiceImpl.java#L482)) | **Token relay**: reenvía `Authorization: Bearer <JWT del usuario>` sin modificarlo, más la credencial del servicio (§3). Se eliminan `X-Acting-User`, `X-Acting-Roles` y `X-Cost-Center`. |
| Outbox (sin usuario presente) | Reintenta con identidad sintética | El outbox **solo** reintenta operaciones de sistema (`startInstance`, señales de service tasks). Completar tareas de usuario es siempre síncrono con el JWT vigente; si ms-workflow no responde, se devuelve 503 y el usuario reintenta. |

---

## 3. Identidad del servicio consumidor

Hay dos opciones, ambas dentro de mecanismos que ya existen. **Se requiere una decisión.**

| Opción | Descripción | Evidencia de soporte | Riesgo |
|---|---|---|---|
| **A (recomendada a mediano plazo)** | Cliente OAuth2 confidencial `poliza-electronica-service` con `client_credentials` en `oauth_clients`. Póliza obtiene un token de servicio RS256 y lo envía en `X-Service-Authorization: Bearer …`. | [JpaRegisteredClientRepository.java](file:///C:/workspace/employee-portal/src/main/java/com/rassini/employeeportal/oauth2/service/JpaRegisteredClientRepository.java#L60-L77) interpreta `authorization_grant_types` y `client_authentication_methods` como texto separado por comas, sin una lista cerrada. | **PENDIENTE DE VERIFICAR:** cómo se codifica `client_secret` (el `PasswordEncoder` del AS) y que `RassiniOAuth2TokenCustomizer` tolere `sub` sin usuario en `users`. Sin cambiar el AS, se debe probar en local. |
| **B (transitoria, ya implementada)** | `X-Service-Api-Key` por aplicación, con comparación en tiempo constante ([ServiceApiKeyAuthenticationFilter.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/security/ServiceApiKeyAuthenticationFilter.java#L27-L81)), una llave distinta por consumidor guardada como hash en `workflow_app_registry`. | Existe en ms-workflow. | Rotación manual de llaves; no hay emisor central. |

En **ambas** opciones, la credencial del servicio **solo** identifica a la aplicación consumidora (`application_code`). Nunca aporta roles de usuario.

El script SQL incluye la opción A **comentada** para que no se ejecute hasta que se verifique.

---

## 4. ms-workflow: autorización genérica

### 4.1 Cambios en el registro de aplicaciones (`workflow_app_registry`, base propia de ms-workflow)

| Columna nueva | Ejemplo | Propósito |
|---|---|---|
| `permission_prefix` | `POLIZA_` | Los grupos candidatos de los procesos de esta app **deben** empezar con este prefijo |
| `service_client_id` | `poliza-electronica-service` | Cliente técnico autorizado (opción A) |
| `service_api_key_hash` | `{bcrypt}…` | Llave técnica (opción B) |
| `allowed_process_keys` | existente | Procesos que la app puede iniciar |

Esto **no** es un catálogo de usuarios, roles ni permisos: es el registro de qué aplicación es dueña de cada definición BPMN.

### 4.2 Grupos candidatos = códigos de permiso corporativos

En el BPMN:

```xml
<userTask id="ut_autorizacion_jefe_cc_cotizacion" name="Autorización Jefe CC"
          flowable:candidateGroups="POLIZA_EV_AUT_JEFE_CC">
  <extensionElements>
    <flowable:taskListener event="create" delegateExpression="${noop}"/>
    <!-- Reglas genéricas declarativas -->
    <flowable:field name="rassini.sod.excludeInitiator"><flowable:string>true</flowable:string></flowable:field>
    <flowable:field name="rassini.sod.distinctApproverPerInstance"><flowable:string>true</flowable:string></flowable:field>
    <flowable:field name="rassini.scope.businessUnitVariable"><flowable:string>businessUnitCode</flowable:string></flowable:field>
  </extensionElements>
</userTask>
```

- La relación **grupo candidato ↔ rol corporativo** se resuelve en el IAM: `rol → role_permissions → permiso` y `permiso = candidateGroup`. ms-workflow solo compara textos.
- Flowable **no** guarda membresías (`ACT_ID_*` no se usa como fuente de privilegios; se deshabilita el IDM engine o se deja vacío).

### 4.3 Algoritmo de autorización al reclamar o completar una tarea

```
1. Autenticar al consumidor (opción A u opción B)  -> appCode, o 401
2. Validar el JWT del usuario (RS256, iss, exp)     -> sub, permissions, businessUnits, o 401
3. La instancia pertenece a appCode (workflow_instance_link.application_code)?   si no: 403
4. Grupos candidatos de la tarea; cada uno empieza con registry.permission_prefix? si no: 500 (definición inválida, se rechaza al desplegar)
5. permissions(JWT) ∩ candidateGroups ≠ ∅, o assignee == sub?    si no: 403
6. Reglas SoD declaradas en la tarea (excludeInitiator, distinctApprover)       si no: 403
7. Alcance: si la tarea declara businessUnitVariable, su valor ∈ businessUnits o hasAllBusinessUnits.  si no: 403
8. Completar; guardar en workflow_task_action_log (sub, permiso usado, appCode, correlationId)
```

Se eliminan `isAdminOrService` ([WorkflowEngineServiceImpl.java](file:///C:/workspace/ms-workflow/src/main/java/com/rassini/workflow/service/impl/WorkflowEngineServiceImpl.java#L314-L327)) y la lectura de `X-Acting-Roles`.

### 4.4 Endpoints técnicos de ms-workflow

| Endpoint | Quién | Requisito |
|---|---|---|
| `POST /instances` (start) | Servicio consumidor | Credencial de servicio + proceso ∈ `allowed_process_keys`. El JWT del usuario es opcional (iniciador = `sub` si viene). |
| `GET /tasks`, `POST /tasks/{id}/complete` | Usuario vía consumidor | §4.3 completo |
| `GET /admin/**` (monitoreo) | Usuario técnico | `WORKFLOW_MONITOREO_VER` |
| `POST /admin/deployments` | Usuario técnico | `WORKFLOW_DEFINICIONES_ADMIN` + validación de prefijo (paso 4) |
| `POST /admin/instances/{id}/suspend` | Usuario técnico | `WORKFLOW_INSTANCIAS_ADMIN`. **No hay endpoint de "forzar completado"** |

### 4.5 Demostración: varias aplicaciones sin tocar el motor

| App (`workflow_app_registry`) | Prefijo | Ejemplo de grupo candidato en su BPMN |
|---|---|---|
| `POLIZA_ELECTRONICA` | `POLIZA_` | `POLIZA_EV_AUT_CONTRALORIA` |
| `CAPITAL_HUMANO` | `CH_` | `CH_VACACIONES_APROBAR_JEFE` |
| `PRESUPUESTOS_CORP` | `PPTO_` | `PPTO_AUTORIZAR_DIRECCION` |

Para incorporar una aplicación nueva: (1) se registran su app y sus permisos en `iam` desde el Portal, (2) se agrega una fila en `workflow_app_registry`, (3) se despliega su BPMN. **No se cambia el código del motor.** Caso de prueba propuesto: desplegar un BPMN de `CAPITAL_HUMANO` en el test de integración y comprobar que (a) un usuario con `CH_VACACIONES_APROBAR_JEFE` completa la tarea, (b) un usuario con `POLIZA_EV_AUT_JEFE_CC` recibe 403, (c) el servicio de Póliza no puede operar instancias de `CAPITAL_HUMANO` (403), (d) un BPMN de `CAPITAL_HUMANO` con un grupo `POLIZA_*` se rechaza al desplegarlo.

---

## 5. Frontend `poliza-electronica`

Se alinea con `SDK_DEMO` (sin cambiar la librería):
- `provideRassiniCorporate({ oidc: { issuer, clientId: 'poliza-electronica-client', applicationCode: 'POLIZA_ELECTRONICA', redirectUri, postLogoutRedirectUri, allowedApiOrigins: [ms-poliza, ms-workflow] } })`.
- Rutas con `rassiniAuthGuard` + `rassiniPermissionGuard` (`data.permission = 'POLIZA_…'`).
- Menú desde `NavigationService.loadNavigation('POLIZA_ELECTRONICA')`.
- Se eliminan `AuthTokenService`, el autologin demo, `switchDemoProfile` y el interceptor propio.
- La UI **nunca** decide aprobaciones; las directivas solo ocultan botones. Además, como `hasPermission` del SDK acepta `IAM_ADMIN`, el backend es la única barrera real.

---

## 6. Plan de pruebas de seguridad (para aprobar antes de implementar)

| # | Caso | Esperado |
|---|---|---|
| 1 | Token HS256 o firmado con otra llave | 401 en ambos servicios |
| 2 | Token sin `POLIZA_EV_AUT_JEFE_CC` intenta aprobar como Jefe CC | 403 en ms-poliza; y 403 en ms-workflow si se llama directo |
| 3 | Usuario con `ADMIN` / `IAM_ADMIN` / `POLIZA_ADMIN_APP` intenta aprobar | 403 |
| 4 | Jefe CC de otro centro de costos | 403 |
| 5 | El solicitante aprueba su propia requisición | 403 |
| 6 | Se llama a ms-workflow con la llave de servicio pero sin el JWT del usuario para completar una tarea | 401 |
| 7 | Se llama a ms-workflow con el JWT del usuario pero sin la credencial del servicio | 401 |
| 8 | Se envían headers `X-Acting-Roles: POLIZA_EV_AUT_DIRECCION` | Se ignoran (sin efecto) |
| 9 | Póliza intenta operar una instancia de `CAPITAL_HUMANO` | 403 |
| 10 | Existe `/api/v1/auth/session-token` | 404 en todos los perfiles |

---

## 7. Orden de implementación propuesto (requiere autorización)

1. Revisión y ejecución de [los scripts SQL](file:///C:/workspace/docs/sql/V2026_11_17_01__registro_poliza_electronica.sql) en el `iam` **local/dev** (la ejecución la hace el administrador del Portal).
2. ms-poliza: resource server RS256, quitar `AuthSessionController` y `ROLE_ADMIN`, políticas por permiso, etapa, CC y SoD.
3. ms-workflow: nueva migración del registry, autorización genérica §4.3 y eliminación de `isAdminOrService` y `X-Acting-*`.
4. BPMN: renombrar los grupos candidatos a los permisos `POLIZA_*`.
5. Frontend: `provideRassiniCorporate`.
6. Pruebas del §6 y prueba multi-aplicación del §4.5.
