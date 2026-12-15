# Análisis de Brechas de Catálogos — Póliza Electrónica

Clasificación de los catálogos identificados en la solución de Raúl frente a la arquitectura corporativa actual (**IAM `employee-portal`**, **`ms-pagos`**, **`ms-workflow`** y **`ms-poliza-electronica`**).

---

## Clasificación A — Existe y Puede Reutilizarse
- **Centros de Costos (`CAT-02`)**: Ya existe reconciliado y con migraciones Flyway `V3`/`V4` en `ms-poliza-electronica` (`cat_centro_costo`) y pantalla CRUD/consulta en `poliza-electronica`.
- **Proveedores y Cuentas Bancarias (`CAT-06`)**: Ya existe en `ms-pagos` (`/api/suppliers`). Debe consumirse siempre por integración (sin permitir acceso de proveedores externos a Póliza Electrónica).

## Clasificación B — Existe, pero Requiere Integración
- **Empresas (`CAT-01`)**: Existen `23` empresas en `Empresas.csv` y Business Units en IAM / empresas en `ms-pagos`. Requiere definir integración con el maestro corporativo/ERP.
- **Conceptos de Gasto (`CAT-03`)**, **Proyectos (`CAT-04`)** y **Equivalencias AMEX (`CAT-05`)**: Existen poblados en el backup SQL y CSV de Raúl (`59`, `55` y `361` registros), pero sin CRUD ni integración con `ms-poliza-electronica`.
- **Monedas (`CAT-12`)** y **Formas de Pago (`CAT-08`)**: Deben alinearse con `ms-pagos`/ERP en lugar de mantenerse vacías o hardcodeadas.
- **Presupuestos / Partidas Presupuestales (`CAT-14`)**: `ms-poliza-electronica` ya posee `PartidaPresupuestal`; requiere unificación con las necesidades de periodos presupuestales.

## Clasificación C — Existe, pero Está Hardcodeado y Requiere Parametrización
- **Tipos de Solicitud (`CAT-07`)**: Hardcodeado en `solicitud-pago.ts` (`CFDI`, `CFDI_EXT`, `SIN_COMPROBANTE`, `HONORARIOS`).
- **Estados de Solicitud (`CAT-09`)**: Hardcodeado en `consultas.ts`.

## Clasificación D — No Existe y Deberá Desarrollarse (o Integrarse desde ERP)
- **Motivos de Rechazo o Devolución**: No existe catálogo (actualmente texto libre en `comment` de `ms-workflow`).
- **Tipos de Contrato**, **Categorías de Proveedores**, **Condiciones/Días de Crédito**, **Impuestos/Tasas** y **Unidades de Medida**: No existen como catálogos en la solución de Raúl.
- **Plantas / Localidades** y **Departamentos / Áreas**: No existen tablas propias (pendiente confirmar si se cubren vía `BusinessUnit` de IAM + `cat_centro_costo`).

## Clasificación E — Existe Duplicado y Requiere Definir Sistema Dueño (Descartar Duplicados)
- **Usuarios y Roles (`CAT-10`)**: Tabla `usuarios` vacía + mock `localStorage` en Raúl -> **Descartar**. El único sistema dueño es **IAM Corporativo (`employee-portal`)**.
- **Rutas y Flujos de Aprobación (`CAT-11`)**: `flujos_aprobacion` vacío + `cat_ruta`/`cat_situacion` en `ms-flow` -> **Descartar duplicación**. El motor corporativo oficial es **`ms-workflow` (Flowable 7.2.0)**.
- **Bancos / Beneficiarios / Cuentas Bancarias locales (`CAT-13`)**: Tablas vacías en `poliza` duplicadas con `ms-pagos` -> **Descartar** y consumir exclusivamente desde `ms-pagos` / ERP.
