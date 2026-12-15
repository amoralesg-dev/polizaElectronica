# Resumen de Inventario y Recuperación Documental de Catálogos — Póliza Electrónica Rassini

- **Fecha de extracción documental:** 2026-12-04
- **Modalidad:** Análisis estrictamente de **solo lectura** (sin modificaciones en código, repositorios, Flyway, IAM, BPMN ni bases de datos).
- **Entregable Excel:** `C:\workspace\polizaElectronica\docs\catalogos\INVENTARIO_RECUPERACION_CATALOGOS_RASSINI.xlsx`

---

## 1. Indicadores Generales

| Métrica | Cantidad |
|---|---:|
| **Total de catálogos analizados** | **26** (`CAT-01` a `CAT-26`) |
| **Total de hojas en el Excel** | **30** (`00_RESUMEN_GENERAL`, 26 catálogos individuales, `90_INFORMACION_POR_SOLICITAR`, `91_MAPEO_ORIGEN_DESTINO`, `92_HALLAZGOS_Y_BRECHAS`) |
| **Catálogos implementados** | **2** (`Centros de Costos`, `Proveedores` vía `ms-pagos`) |
| **Catálogos parciales** | **2** (`Empresas`, `Partidas Presupuestales`) |
| **Catálogos hardcodeados** | **3** (`Tipos de Solicitud`, `Formas de Pago`, `Estados de Solicitud`) |
| **Catálogos pendientes** | **17** |
| **Catálogos no aplica / descartados** | **2** (`Bancos` duplicado con `ms-pagos`; `Rutas/Situaciones ms-flow` reemplazadas por Flowable BPMN en `ms-workflow`) |
| **Total de registros recuperados** | **620** (`26` Empresas [23 CSV + 3 SQL], `19` Centros de Costos 2026, `59` Conceptos de Gasto, `55` Proyectos, `361` Equivalencias AMEX, `10` valores hardcodeados UI, `90` referencias históricas `ms-flow`) |

---

## 2. Catálogos Ya Implementados
1. **Centros de Costos (`CAT-02`)**: `19` registros oficiales 2026 reconciliados en `ms-poliza-electronica` (`V3__cat_centro_costo_oficial_2026.sql` y `V4__reconciliar_centros_costo_2026.sql`, con `1000` y `8045` demo desactivados). Pendiente únicamente asignar `responsable_pe2026_id` (usuario IAM) y confirmar mapeo `codigo_qad`.
2. **Proveedores (`CAT-06`)**: Integración activa mediante `GET /ms-pagos/api/suppliers` (`ms-pagos` / ERP QAD). No se duplica tabla maestra local ni se exportan datos bancarios sensibles.

---

## 3. Catálogos Pendientes y Hardcodeados Principales
- **Con datos recuperables de `EntregaRaul` pendientes de validación ERP/Finanzas e integración**:
  - `Empresas` (`23` filas en `Empresas.csv` con 4 claves repetidas por clasificación `D`/`W`, más `3` en respaldo SQL).
  - `Conceptos de Gasto` (`59` registros en `Congas.csv`).
  - `Proyectos` (`55` registros en `Proyectos.csv`).
  - `Equivalencias AMEX` (`361` registros en `EquivAMEX.csv`, sin consumo en UI actual).
- **Hardcodeados en Angular (tablas BD vacías en `EntregaRaul`)**:
  - `Tipos de Solicitud` (`4`), `Formas de Pago` (`2`), `Estados de Solicitud` (`4`).
- **Tablas vacías (`0` registros) o inexistentes**:
  - `Monedas`, `Presupuestos`, `Partidas Presupuestales` (tabla existe en `V1` de `ms-poliza-electronica` sin semilla), `Periodos Presupuestales`, `Tipos/Estados de Anticipo`, `Tipos de Recibo`, `Tipos de Contrato`, `Categorías de Proveedores`, `Condiciones y Días de Crédito`, `Motivos de Rechazo y Devolución`, `Impuestos y Tasas`, `Unidades de Medida`, `Plantas y Localidades`, `Departamentos y Áreas`.

---

## 4. Brechas de Integración Destacadas
- **Sin fuente maestra confirmada de Empresas**: discrepancia entre `Empresas.csv` (23), respaldo SQL (3), IAM `BusinessUnit` y `ms-pagos`.
- **Responsables de Centros de Costos sin asignar**: `responsable_pe2026_id = NULL` en `cat_centro_costo`.
- **Valores hardcodeados en UI** que deben parametrizarse en `ms-poliza-electronica`.
- **Separación estricta de responsabilidades**:
  - **IAM (`employee-portal`)**: única fuente de usuarios, roles y permisos (descartar `usuarios.ts` mock y tabla `usuarios` vacía de Raúl).
  - **`ms-pagos`**: única fuente de Proveedores, Bancos y Cuentas Bancarias.
  - **`ms-workflow`**: libre de catálogos de negocio (no migrar `cat_ruta`/`cat_situacion` de `ms_flowNew`).

---

## 5. Información Prioritaria por Solicitar a Rassini (ver Hoja `90_INFORMACION_POR_SOLICITAR`)
1. **Prioridad Alta (Sprint 3)**:
   - Fuente maestra oficial de **Empresas** y aclaración de duplicados `D`/`W`.
   - Asignación de usuarios IAM responsables para los **19 Centros de Costos 2026** (`responsable_pe2026_id`).
   - Validación 2026 de **Conceptos de Gasto (59)** y cuentas contables en QAD.
   - Carga inicial de **Partidas Presupuestales y Presupuestos 2026**.
   - Catálogo definitivo de **Tipos de Solicitud**, **Formas de Pago** y **Motivos de Rechazo/Devolución**.
2. **Prioridad Media (Sprint 3–4)**:
   - Validación de **Proyectos (55)** activos 2026, **Categorías de Proveedores**, **Condiciones y Días de Crédito**, **Monedas**, **Impuestos y Tasas**, **Plantas/Localidades** y **Departamentos/Áreas**.
3. **Prioridad Baja (Sprint 4+)**:
   - **Equivalencias AMEX (361)**, **Tipos/Estados de Anticipo**, **Tipos de Recibo**, **Tipos de Contrato** y **Unidades de Medida**.
