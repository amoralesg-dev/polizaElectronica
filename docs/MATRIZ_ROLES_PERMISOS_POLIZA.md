# Matriz de Roles y Permisos — Póliza Electrónica

**Aplicación:** `POLIZA_ELECTRONICA` · **Cliente OIDC:** `poliza-electronica-client`
**Fuente de verdad:** base de datos `iam` del Portal de Empleados (sin catálogo propio en Póliza ni en ms-workflow).
**Scripts:** [V2026_11_17_01__registro_poliza_electronica.sql](file:///C:/workspace/docs/sql/V2026_11_17_01__registro_poliza_electronica.sql) · [rollback](file:///C:/workspace/docs/sql/V2026_11_17_01__registro_poliza_electronica_ROLLBACK.sql)

---

## 1. Criterios de diseño

1. **Rol = perfil funcional** (agrupa permisos). **Permiso = operación concreta** que el backend valida. El backend autoriza **siempre por permiso**, nunca por rol.
2. Como `roles` es global y `permissions.code` es único global ([ARQUITECTURA_SEGURIDAD_CORPORATIVA.md §2](file:///C:/workspace/docs/ARQUITECTURA_SEGURIDAD_CORPORATIVA.md)), todos los códigos llevan prefijo `POLIZA_` (mismo patrón que `CXP_USER` / `CXP_ACCESS`).
3. Los roles **no** llevan `ROLE_` (Spring Security lo antepone).
4. Los permisos de aprobación son los que se usan como **grupos candidatos en el BPMN** (ver [INTEGRACION_SEGURIDAD_WORKFLOW.md](file:///C:/workspace/docs/INTEGRACION_SEGURIDAD_WORKFLOW.md)).
5. Longitudes: `roles.code` ≤ 50 y `permissions.code` ≤ 100 caracteres. Todos los códigos propuestos cumplen.

---

## 2. Roles (perfiles funcionales)

| Código de rol | Nombre | Perfil solicitado | Tipo |
|---|---|---|---|
| `POLIZA_SOLICITANTE` | Póliza – Solicitante | Solicitante | Negocio |
| `POLIZA_COMPRADOR` | Póliza – Comprador | Comprador | Negocio |
| `POLIZA_EVALUADOR` | Póliza – Evaluador técnico | Evaluador | Negocio |
| `POLIZA_JEFE_CC` | Póliza – Jefe de Centro de Costos | Jefe de centro de costos | Aprobador |
| `POLIZA_CONTRALORIA` | Póliza – Contraloría | Contraloría | Aprobador |
| `POLIZA_DIRECCION` | Póliza – Dirección | Dirección | Aprobador |
| `POLIZA_AUTORIZADOR_ESPECIAL` | Póliza – Autorizador especial | Autorizador especial | Aprobador |
| `POLIZA_CXP` | Póliza – Cuentas por pagar | Cuentas por pagar | Negocio |
| `POLIZA_TESORERIA` | Póliza – Tesorería | Tesorería | Consulta |
| `POLIZA_AUDITOR` | Póliza – Auditor | Auditor | Consulta |
| `POLIZA_ADMIN_APP` | Póliza – Administrador de aplicación | Administrador | Administración funcional |
| `WORKFLOW_ADMIN_TECNICO` | Workflow – Administrador técnico | Admin. técnico de workflows | Administración técnica (app `MS_WORKFLOW`) |

> [!NOTE]
> **El proveedor externo** (carril *Proveedor* del proceso Carga Factura) no se registra como rol interno: es usuario del Portal de Proveedores, que tiene su propio canal de identidad. Queda fuera del alcance de este script. **Decisión pendiente** de negocio.

> [!NOTE]
> El rol `ROLE_SOLICITANTE` y los demás `ROLE_*` que usan hoy el BPMN y `AuthSessionController` **no se registran en `iam`**: se sustituyen por los códigos de esta matriz.

---

## 3. Catálogo de permisos

### 3.1 Transversales

| Permiso | Descripción |
|---|---|
| `POLIZA_ACCESS` | Acceso a la aplicación (menú raíz) |
| `POLIZA_DASHBOARD_VER` | Ver el tablero |
| `POLIZA_BANDEJA_VER` | Ver la bandeja de tareas propias |
| `POLIZA_REPORTES_VER` | Ver reportes |
| `POLIZA_AUDITORIA_VER` | Consultar bitácoras e historial de cualquier expediente (solo lectura) |
| `POLIZA_CATALOGOS_ADMIN` | Administrar catálogos funcionales (CC, partidas, proveedores potenciales) |
| `POLIZA_CONFIG_ADMIN` | Parámetros de la aplicación (umbrales, plantillas) |

### 3.2 Proceso 1 — Evaluación de proveedores (`EV`)

| Permiso | Etapa BPMN | Descripción |
|---|---|---|
| `POLIZA_EV_REQUISICION_CREAR` | Identifica necesidad / Define alcance / Crea requisición | Crear y editar la requisición propia |
| `POLIZA_EV_REQUISICION_VER_PROPIAS` | — | Ver requisiciones propias |
| `POLIZA_EV_REQUISICION_VER_CC` | — | Ver requisiciones de los CC donde el usuario es responsable |
| `POLIZA_EV_REQUISICION_VER_TODAS` | — | Ver todas (consulta) |
| `POLIZA_EV_PROVEEDORES_IDENTIFICAR` | Identifica proveedores potenciales / Solicita cotizaciones | |
| `POLIZA_EV_COTIZACION_CARGAR` | Carga cotizaciones (y extracción por IA) | |
| `POLIZA_EV_JUSTIFICACION_EXCEPCION` | Genera justificación de excepción | |
| `POLIZA_EV_DATOS_TECNICOS_CAPTURAR` | Completa datos (calidad, capacidad, experiencia, garantía) | |
| `POLIZA_EV_PARTIDA_SELECCIONAR` | Selecciona partida de PPTO | |
| `POLIZA_EV_PARTIDA_CREAR` | Selecciona **o crea** partida de PPTO (ruta contrato) | |
| `POLIZA_EV_AUT_ESPECIAL` | Autorización especial (contrato y cotizaciones) | **Grupo candidato** |
| `POLIZA_EV_AUT_JEFE_CC` | Autorización Jefe CC | **Grupo candidato** + validación de CC |
| `POLIZA_EV_AUT_CONTRALORIA` | Autorización Contraloría | **Grupo candidato** |
| `POLIZA_EV_AUT_DIRECCION` | Autorización Dirección (ruta cotizaciones) | **Grupo candidato** |
| `POLIZA_EV_PDF_DESCARGAR` | Descargar el formato de justificación de proveedor | |

### 3.3 Proceso 2 — Generación de OC (`OC`)

| Permiso | Etapa | |
|---|---|---|
| `POLIZA_OC_VER` | Consulta | |
| `POLIZA_OC_RECIBIR_JUSTIFICACION` | Recepción formato justificación | **Grupo candidato** |
| `POLIZA_OC_ALTA_PROVEEDOR_SOLICITAR` | Aviso para alta de proveedor (Graphite) | |
| `POLIZA_OC_GENERAR` | Generar OC y notificar | **Grupo candidato** |

### 3.4 Proceso 3 — Carga de factura (`CF`), lado interno

| Permiso | Etapa | |
|---|---|---|
| `POLIZA_CF_VER` | Consulta de facturas cargadas | |
| `POLIZA_CF_GESTIONAR` | Atender excepciones de validación XML / complementos | **Grupo candidato** |

### 3.5 Proceso 4 — Registro de factura (`RF`)

| Permiso | Etapa | |
|---|---|---|
| `POLIZA_RF_VER` | Consulta | |
| `POLIZA_RF_REVISION_COMPRADOR` | Revisión comprador / ¿OC abierta? | **Grupo candidato** |
| `POLIZA_RF_REGISTRAR_SOLICITUD` | Registro de solicitud / Compara factura vs OC | **Grupo candidato** |
| `POLIZA_RF_ROL_ESPECIAL` | Marca de "Rol especial" (omite la comparación vs OC). **Permiso sensible.** | |
| `POLIZA_RF_PARTIDA_SELECCIONAR` | Selecciona o crea partida presupuestada | |
| `POLIZA_RF_AUT_JEFE_CC` | Aprobación Jefe CC | **Grupo candidato** + CC |
| `POLIZA_RF_AUT_ESPECIAL` | Autorización especial | **Grupo candidato** |
| `POLIZA_RF_VOBO_CONTRALORIA` | VoBo Contraloría | **Grupo candidato** |
| `POLIZA_RF_VOBO_DIRECCION` | VoBo Dirección | **Grupo candidato** |
| `POLIZA_RF_REGISTRO_QAD` | Registro QAD (Qxtend) / reintentos | **Grupo candidato** |
| `POLIZA_RF_EXPORTAR_PAGOS` | Exporta registros a Portal CxP | |

### 3.6 Aplicación `MS_WORKFLOW` (administración técnica, sin negocio)

| Permiso | Descripción |
|---|---|
| `WORKFLOW_ACCESS` | Acceso a la consola técnica |
| `WORKFLOW_MONITOREO_VER` | Ver definiciones, instancias, incidentes y métricas |
| `WORKFLOW_DEFINICIONES_ADMIN` | Desplegar o versionar definiciones BPMN |
| `WORKFLOW_INSTANCIAS_ADMIN` | Suspender, reactivar, reintentar jobs, migrar versión. **No incluye completar tareas de usuario.** |

---

## 4. Matriz rol × permiso

Leyenda: ● otorgado · ◐ otorgado con restricción de datos (CC/propias) · vacío = no otorgado

| Permiso \ Rol | SOLIC | COMPR | EVAL | JEFE_CC | CONTR | DIR | AUT_ESP | CXP | TES | AUDIT | ADMIN_APP |
|---|---|---|---|---|---|---|---|---|---|---|---|
| POLIZA_ACCESS | ● | ● | ● | ● | ● | ● | ● | ● | ● | ● | ● |
| POLIZA_DASHBOARD_VER | ● | ● | ● | ● | ● | ● | ● | ● | ● | ● | ● |
| POLIZA_BANDEJA_VER | ● | ● | ● | ● | ● | ● | ● | ● | | | |
| POLIZA_REPORTES_VER | | ● | | ● | ● | ● | | ● | ● | ● | ● |
| POLIZA_AUDITORIA_VER | | | | | ● | | | | | ● | |
| POLIZA_CATALOGOS_ADMIN | | | | | | | | | | | ● |
| POLIZA_CONFIG_ADMIN | | | | | | | | | | | ● |
| EV_REQUISICION_CREAR | ● | | | | | | | | | | |
| EV_REQUISICION_VER_PROPIAS | ● | | ● | | | | | | | | |
| EV_REQUISICION_VER_CC | | | | ◐ | | | | | | | |
| EV_REQUISICION_VER_TODAS | | ● | | | ● | ● | ● | | | ● | |
| EV_PROVEEDORES_IDENTIFICAR | ● | ● | | | | | | | | | |
| EV_COTIZACION_CARGAR | ● | ● | | | | | | | | | |
| EV_JUSTIFICACION_EXCEPCION | ● | | | | | | | | | | |
| EV_DATOS_TECNICOS_CAPTURAR | ● | | ● | | | | | | | | |
| EV_PARTIDA_SELECCIONAR | ● | | | | | | | | | | |
| EV_PARTIDA_CREAR | ● | | | | | | | | | | |
| EV_AUT_ESPECIAL | | | | | | | ● | | | | |
| EV_AUT_JEFE_CC | | | | ◐ | | | | | | | |
| EV_AUT_CONTRALORIA | | | | | ● | | | | | | |
| EV_AUT_DIRECCION | | | | | | ● | | | | | |
| EV_PDF_DESCARGAR | ● | ● | | ● | ● | ● | ● | | | ● | |
| OC_VER | ● | ● | | ● | ● | | | ● | | ● | |
| OC_RECIBIR_JUSTIFICACION | | ● | | | | | | | | | |
| OC_ALTA_PROVEEDOR_SOLICITAR | | ● | | | | | | | | | |
| OC_GENERAR | | ● | | | | | | | | | |
| CF_VER | | ● | | | ● | | | ● | ● | ● | |
| CF_GESTIONAR | | | | | | | | ● | | | |
| RF_VER | ◐ | ● | | ◐ | ● | ● | ● | ● | ● | ● | |
| RF_REVISION_COMPRADOR | | ● | | | | | | | | | |
| RF_REGISTRAR_SOLICITUD | | | | | | | | ● | | | |
| RF_ROL_ESPECIAL | *asignación nominal, ver §5.4* | | | | | | | | | | |
| RF_PARTIDA_SELECCIONAR | | | | | | | | ● | | | |
| RF_AUT_JEFE_CC | | | | ◐ | | | | | | | |
| RF_AUT_ESPECIAL | | | | | | | ● | | | | |
| RF_VOBO_CONTRALORIA | | | | | ● | | | | | | |
| RF_VOBO_DIRECCION | | | | | | ● | | | | | |
| RF_REGISTRO_QAD | | | | | | | | ● | | | |
| RF_EXPORTAR_PAGOS | | | | | | | | ● | | | |

`WORKFLOW_ADMIN_TECNICO` → `WORKFLOW_ACCESS`, `WORKFLOW_MONITOREO_VER`, `WORKFLOW_DEFINICIONES_ADMIN`, `WORKFLOW_INSTANCIAS_ADMIN`. **Ningún permiso `POLIZA_*`.**

> [!WARNING]
> **Pendiente de validar con negocio:** (a) si el Comprador puede cargar cotizaciones en nombre del Solicitante; (b) si Contraloría debe tener `POLIZA_AUDITORIA_VER`; (c) quién ejecuta "Registro de solicitud" en el proceso 4 (CxP o Comprador); (d) qué hace Tesorería dentro de Póliza (la selección de pago vive en Portal CxP).

---

## 5. Restricciones que no se expresan con permisos (las aplica el backend)

### 5.1 Centro de costos

El IAM **no tiene centros de costo**; solo `businessUnits`. Por eso:
- `◐` Jefe CC: el backend exige el permiso **y además** que `cat_centro_costo.responsable_username = jwt.sub` para el CC de la requisición (dato de negocio de Póliza).
- Además, la BU de la requisición debe estar en `jwt.businessUnits` o `hasAllBusinessUnits = true`.
- **Decisión pendiente:** si los CC deben gestionarse en el IAM. Hacerlo requeriría cambiar el Portal de Empleados, que está **fuera de alcance**.

### 5.2 Segregación de funciones (SoD)

| Regla | Dónde se aplica |
|---|---|
| El solicitante no puede aprobar su propia requisición o factura en ninguna etapa | ms-poliza **y** ms-workflow (`requestedBy ≠ actor`) |
| Un mismo usuario no puede aprobar dos niveles distintos de la misma instancia | ms-workflow (historial de `workflow_task_action_log`) |
| `POLIZA_ADMIN_APP`, `WORKFLOW_ADMIN_TECNICO`, `ADMIN` e `IAM_ADMIN` **no** otorgan aprobaciones | No se asignan permisos `*_AUT_*` ni `*_VOBO_*`; el backend no usa comodines |
| La identidad técnica de un microservicio nunca completa tareas de usuario | ms-workflow (§4 de la integración) |
| Comprador ≠ Jefe CC aprobador en la misma OC | ms-poliza |

### 5.3 Identidades diferenciadas

| Identidad | Cómo se representa | Puede aprobar negocio |
|---|---|---|
| Administrador de aplicación | Rol `POLIZA_ADMIN_APP` | No |
| Administrador técnico de workflows | Rol `WORKFLOW_ADMIN_TECNICO` (app `MS_WORKFLOW`) | No |
| Usuario solicitante | Rol `POLIZA_SOLICITANTE` | No |
| Usuario aprobador | `POLIZA_JEFE_CC` / `CONTRALORIA` / `DIRECCION` / `AUTORIZADOR_ESPECIAL` | Solo su etapa |
| Identidad técnica de microservicio | Credencial de servicio (ver integración §3); **no es usuario de `iam.users`** | Nunca |

### 5.4 Permiso sensible `POLIZA_RF_ROL_ESPECIAL`

Se registra sin asignarlo a ningún rol. Se asignará con un rol nominal aprobado por Contraloría.

---

## 6. Menús propuestos (`menus` + `permission_menu`)

| Código de menú | Ruta | Permiso que lo habilita |
|---|---|---|
| `POLIZA_ROOT` | `/dashboard` | `POLIZA_ACCESS` |
| `POLIZA_DASHBOARD` | `/dashboard` | `POLIZA_DASHBOARD_VER` |
| `POLIZA_BANDEJA` | `/bandeja` | `POLIZA_BANDEJA_VER` |
| `POLIZA_EVALUACION` | `/evaluacion` | `POLIZA_EV_REQUISICION_CREAR`, `POLIZA_EV_REQUISICION_VER_PROPIAS`, `POLIZA_EV_REQUISICION_VER_CC`, `POLIZA_EV_REQUISICION_VER_TODAS` |
| `POLIZA_PRESUPUESTO` | `/presupuesto` | `POLIZA_EV_PARTIDA_SELECCIONAR`, `POLIZA_CATALOGOS_ADMIN` |
| `POLIZA_AUDITORIA` | `/auditoria` | `POLIZA_AUDITORIA_VER` |

Los menús de OC, Carga de factura y Registro de factura se darán de alta en los sprints correspondientes; sus permisos sí quedan registrados desde ahora.
