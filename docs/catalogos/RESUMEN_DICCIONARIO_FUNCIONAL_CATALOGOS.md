# Resumen del Diccionario Funcional, Técnico y de Trazabilidad de Catálogos — Póliza Electrónica Rassini

- **Fecha de análisis:** 2026-12-04
- **Modalidad:** Exclusivamente de **solo lectura** (sin cambios en código, repositorios, Flyway, IAM, BPMN, ni modificación de `INVENTARIO_RECUPERACION_CATALOGOS_RASSINI.xlsx`).
- **Libro Excel generado (10 hojas):** `C:\workspace\polizaElectronica\docs\catalogos\DICCIONARIO_FUNCIONAL_TECNICO_CATALOGOS_RASSINI.xlsx`

---

## 1. ¿Qué catálogos realmente necesitamos?

De los **26 catálogos** analizados:
- **2 ya operan en la arquitectura actual** (`CAT-02 Centros de Costos` en `ms-poliza-electronica` y `CAT-06 Proveedores` vía `ms-pagos`).
- **2 se descartan por duplicidad arquitectónica** (`CAT-25 Bancos` — sin necesidad de tabla local frente a `ms-pagos`/Graphite; `CAT-26 Rutas/Situaciones ms-flow` — reemplazadas por Flowable BPMN en `ms-workflow`).
- **10 son prioritarios para Sprint 3** (`Empresas`, `Conceptos de Gasto`, `Proyectos`, `Tipos de Solicitud`, `Formas de Pago`, `Estados de Solicitud`, `Partidas Presupuestales`/`Presupuestos`, `Motivos de Rechazo`, `Categorías de Proveedores` y `Condiciones de Crédito`).
- **12 son de prioridad Media/Baja o pendientes de confirmación funcional** (`Monedas`, `Periodos Presupuestales`, `Impuestos y Tasas`, `Plantas/Localidades`, `Departamentos/Áreas`, `Equivalencias AMEX`, `Tipos/Estados de Anticipo`, `Tipos de Recibo`, `Tipos de Contrato`, `Unidades de Medida`).

---

## 2. ¿Cuáles utilizó Raúl y para qué?

- **Con consumo real en BD + REST + Angular (solo lectura, sin CRUD):**
  - `Empresas` (`EmpresaController`, `empresa.service.ts`, `solicitud-pago.ts`), `Centros de Costos` (`CentrosCostoController`, `centro-costo.service.ts`), `Conceptos de Gasto` (`ConceptosGastoController`, `concepto-gasto.service.ts`) y `Proyectos` (`ProyectoController`, `proyecto.service.ts`) — usados en el formulario de solicitud de pago y prorrateo.
- **Con datos en BD + REST pero SIN consumo en UI:**
  - `Equivalencias AMEX` (`EquivalenciasAmexController`, 361 registros, sin pantalla consumidora).
- **Consumido externamente desde `ms-pagos`:**
  - `Proveedores` (`supplier.service.ts` → `GET /ms-pagos/api/suppliers`).
- **Hardcodeados en Angular (tablas BD con `0` registros):**
  - `Tipos de Solicitud` (4 valores en `solicitud-pago.ts`), `Formas de Pago` (2 valores en `solicitud-pago.ts`), `Estados de Solicitud` (4 valores en `consultas.ts`).
- **Simulado / Mock descartado:**
  - `Usuarios y Roles` (`usuarios.ts` con `localStorage`, reemplazado por IAM corporativo).
- **Tablas vacías (`0` registros) sin consumo:**
  - `monedas`, `bancos`, `beneficiarios`, `cuentas_bancarias`, `presupuestos`, `periodos_presupuestales`, `tipos_anticipo`, `estados_anticipo`, `tipos_recibo`.

---

## 3. ¿Cuáles estamos utilizando actualmente (AGY)?

1. **`CAT-02 Centros de Costos`** (`ms-poliza-electronica`): `CentroCosto.java`, `CentroCostoRepository.java`, `CentroCostoController.java`, tabla `cat_centro_costo` con **19 registros oficiales 2026** (`V3`/`V4`). Pendiente asignar `responsable_pe2026_id` (IAM).
2. **`CAT-15 Partidas Presupuestales`** (`ms-poliza-electronica`): `PartidaPresupuestal.java`, `PartidaPresupuestalRepository.java`, `SeleccionarPartidaPptoRequest.java`, tabla `partida_presupuestal` (`V1`), **sin datos semilla oficiales** cargados.
3. **`CAT-06 Proveedores`**: integración corporativa vía `ms-pagos` (`GET /ms-pagos/api/suppliers`), más `ProveedorPotencial.java` para candidatos en evaluación.
4. **Identidad y permisos**: IAM corporativo (`employee-portal`, OAuth2 RS256).
5. **Orquestación de aprobaciones**: `ms-workflow` (Flowable 7.2.0), manteniendo el motor genérico libre de catálogos comerciales.

---

## 4. ¿Cuáles necesitaremos en los próximos sprints?

- **Sprint 3 (Prioridad Alta):** `Empresas`, `Conceptos de Gasto`, `Proyectos`, `Tipos de Solicitud`, `Formas de Pago`, `Estados de Solicitud`, `Partidas Presupuestales`/`Presupuestos`, `Motivos de Rechazo y Devolución`, asignación de `responsable_pe2026_id` en `Centros de Costos`.
- **Sprint 3–4 (Prioridad Media):** `Monedas`, `Periodos Presupuestales`, `Categorías de Proveedores`, `Condiciones y Días de Crédito`, `Impuestos y Tasas`, `Plantas/Localidades`, `Departamentos/Áreas`.
- **Sprint 4+ (Prioridad Baja / Pendiente de alcance):** `Equivalencias AMEX`, `Tipos/Estados de Anticipo`, `Tipos de Recibo`, `Tipos de Contrato`, `Unidades de Medida`.

---

## 5. ¿Qué datos ya podemos recuperar?

De los archivos locales verificados en `EntregaRaul` y `ms-poliza-electronica`:
- **19 Centros de Costos oficiales 2026** (ya reconciliados en `V3`/`V4`).
- **26 registros de Empresas** (`23` en `Empresas.csv` con 4 claves repetidas `D`/`W` + `3` en `poliza_backup.sql`) — *requieren validación ERP*.
- **59 Conceptos de Gasto** (`Congas.csv`) — *requieren validación Contabilidad/QAD*.
- **55 Proyectos** (`Proyectos.csv`) — *requieren validación Finanzas/PMO*.
- **361 Equivalencias AMEX** (`EquivAMEX.csv`) — *requieren validación Tesorería*.
- **10 valores hardcodeados en UI** (`4` Tipos de Solicitud, `2` Formas de Pago, `4` Estados de Solicitud).

---

## 6. ¿Cuáles debemos solicitar a Rassini y quién debe validar cada fuente?

Ver detalle accionable en la hoja **`07_SOLICITUDES_A_NEGOCIO`** del Excel (`SOL-01` a `SOL-11`):
- **Finanzas / ERP QAD / TI:** Fuente maestra de `Empresas` (resolver duplicados `D`/`W`), asignación de `responsable_pe2026_id` en los 19 `Centros de Costos` y confirmación de `codigo_qad`.
- **Contabilidad / ERP QAD:** Validación 2026 de los `59 Conceptos de Gasto` y `Tipos de Solicitud`.
- **Planeación Financiera:** Catálogo inicial de `Partidas Presupuestales`, `Periodos` y techos de `Presupuestos 2026`.
- **Compras / Contraloría:** `Motivos de Rechazo y Devolución`, `Categorías de Proveedores`, `Condiciones y Días de Crédito`.
- **Tesorería / Gerencia Fiscal:** `Formas de Pago`, `Monedas`, `Impuestos y Tasas`, y vigencia de `Equivalencias AMEX`.
- **TI / Recursos Humanos:** Confirmar si `IAM BusinessUnit` y `cat_centro_costo` cubren `Plantas/Localidades` y `Departamentos/Áreas`.

---

## 7. ¿Qué catálogos podemos evitar desarrollar porque ya existe una integración?

1. **Proveedores (`CAT-06`)**: ya existe en `ms-pagos` (`GET /ms-pagos/api/suppliers`, sincronizado con Graphite/ERP). No duplicar tabla maestra ni cuentas bancarias.
2. **Bancos (`CAT-25`)**: no crear tabla local; `ms-pagos` gestiona la relación proveedor–cuentas bancarias sincronizada desde Graphite. Solo se justificaría un catálogo independiente si existiera un caso de negocio ajeno a cuentas de proveedor (actualmente **NO CONFIRMADO — REQUIERE VALIDACIÓN**).
3. **Usuarios y Roles (`CAT-10`)**: ya resuelto por **IAM (`employee-portal`)**.
4. **Rutas y Flujos de Aprobación (`CAT-26`)**: ya resuelto por **`ms-workflow` (Flowable 7.2.0 BPMN)**; `ms-workflow` solo recibe variables de decisión (`monto`, `centroCosto`, `aprobado`, etc.) desde `ms-poliza-electronica`.
5. **Empresas / Plantas (`CAT-01` / `CAT-23`)**: potencialmente reutilizables desde **IAM `BusinessUnit` / `ms-pagos`** (pendiente confirmación de negocio).
