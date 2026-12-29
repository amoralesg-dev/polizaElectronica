# 01 — Análisis Real del Layout `Template - 9060 Macro.xlsm` y Diccionario de Datos

**Proyecto:** Póliza Electrónica — Rassini  
**Módulo:** Presupuesto (`P-02 — Carga de Presupuesto Mensual`)  
**Archivo fuente inspeccionado (solo lectura, sin ejecutar macros):** `C:\workspace\polizaElectronica\Template - 9060 Macro.xlsm` (128,341 bytes)  
**Fecha:** 2026-12-16  
**Estado:** Diseño y documentación actualizado — **Decisión de negocio confirmada: carga de archivo `.xlsx` previamente procesado en Excel (`Export_Click`)** (sin implementación ni migraciones Flyway)

---

## 0. Decisión de negocio confirmada: separación Plantilla `.xlsm` vs. Archivo Exportado `.xlsx`

- **`Template - 9060 Macro.xlsm`** permanece como **plantilla de trabajo local en Microsoft Excel**. Antes de cargar en Póliza Electrónica, el usuario debe actualizar sus datos, recalcular el libro y ejecutar el botón **Export** (`Export_Click`), el cual genera un archivo **`.xlsx` plano** (`NewExpenses<fechahora>.xlsx`) conteniendo exclusivamente la hoja `Carga Expenses (No mover)` con las **8 columnas de valores definitivos**.
- **Póliza Electrónica (`P-02`)** recibe únicamente ese archivo `.xlsx` ya procesado. El backend Java 21 (Apache POI) **solo lee valores**, sin ejecutar macros VBA, sin recalcular fórmulas de Excel, sin reproducir `Export_Click` y sin realizar conversiones de moneda.

### Qué contiene el archivo `.xlsx` exportado vs. qué permanece exclusivamente en la plantilla `.xlsm`

| Elemento | ¿En el `.xlsx` exportado (`Export_Click`)? | ¿Dónde permanece? |
|---|---|---|
| Hoja `Carga Expenses (No mover)` (8 columnas: `Company`, `Cost Center`, `Account`, `Supplier`, `Desc`, `Month`, `Currency`, `$`) | **Sí (valores planos)** | Insumo oficial que importa `P-02`. |
| Hoja `Expenses` (fórmulas `VLOOKUP`, `Sub-Account`, `Supplier Name`, `Description`, columna `Pesos` con TC `19.5`) | **No** | Exclusivo de la plantilla `.xlsm` en Excel. |
| Hoja `Tope CC` (`Aprobado`, `Presupuestado`, `Diferencia`) | **No** | Exclusivo de la plantilla `.xlsm` en Excel (no se asume presente en el `.xlsx` exportado). |
| Hojas `Catalogo` y `Catalogo1` (tablas de búsqueda y TC fijo `19.5`) | **No** | Exclusivo de la plantilla `.xlsm` en Excel. |
| Hojas de Gastos de Viaje (`Travel Expenses`, `Carga TE (No mover)`, `Catalogo GV`, `NewTE*.xlsx`) | **No** | Alcance separado, pendiente de confirmación de negocio. |

---

## 1. Inventario real de hojas y columnas (`Template - 9060 Macro.xlsm`)

La inspección directa de la estructura OpenXML del libro confirma **8 hojas** (3 visibles y 5 ocultas):

| # | Hoja | Estado | Filas con datos | Columnas principales | Rol en el libro y tratamiento en P-02 |
|---|---|---|---|---|---|
| 1 | `Carga Expenses (No mover)` | `hidden` | 160 (1 encabezado + 159 registros) | 8 cols (`A:H`): `Company`, `Cost Center` (`\u00A0`), `Account`, `Supplier`, `Desc`, `Month`, `Currency`, `$` | **Fuente primaria oficial para P-02.** Contiene los códigos normalizados listos para ingesta mensual en moneda original. |
| 2 | `Expenses` | `visible` | 160 (1 encabezado + 159 registros) | 13 cols (`A:M`): `Company`, `Cost Center`, `Account` (`VLOOKUP`), `Sub-Account`, `Supplier` (`VLOOKUP`), `Supplier Name`, `Desc` (`VLOOKUP`), `Description`, `Month`, `Currency`, `$`, `Pesos` (`SWITCH`/`XLOOKUP`), `Nota` | Hoja de captura humana con fórmulas de búsqueda contra `Catalogo` y conversión a MXN mediante TC fijo `19.5`. En P-02 puede usarse como respaldo para enriquecer descripciones (`conceptoDescripcion`, `Sub-Account`) **sin** recalcular ni persistir la columna `Pesos`. |
| 3 | `Carga TE (No mover)` | `hidden` | 8 (1 encabezado + 7 registros) | 8 cols (`A:H`): `Company`, `Cost Center`, `Employee`, `Travel Fee`, `Month`, `Days`, `Type of Transport`, `Transport at Destination` | **Fuera del alcance inicial de Evaluación de Proveedores / P-02.** Contiene gastos de viaje (ejemplo real con `Cost Center = 9079` distinto al `9060` de Expenses). Se registra como advertencia informativa si aparece con datos; requiere conciliación con Finanzas antes de integrarse. |
| 4 | `Travel Expenses` | `visible` | 8 | 18 cols (`A:R`) con `VLOOKUP`/`XLOOKUP` hacia `Catalogo GV` y `Catalogo` (presenta `#N/A` en filas incompletas) | **Fuera del alcance inicial.** No se importa automáticamente. |
| 5 | `Tope CC` | `visible` | 6 (`F5:I8`) | `F5`: Tope presupuesto; `F6`/`I6`: Aprobado (manual); `F7`/`I7`: Presupuestado (`=SUM(Expenses!$L$2:$L$1048576)+SUM('Travel Expenses'!$R$2:$R$7)`); `F8`/`I8`: Diferencia (`=+I6-I7`) | **Referencia de control presupuestal por CC y ejercicio.** En el archivo real `I6` viene vacío/0 y `I8` refleja `-3,057,939.00`. En el modelo de datos solo se persistirá el **tope aprobado** (`I6` o captura explícita); `Presupuestado` y `Diferencia` se calculan dinámicamente. |
| 6 | `Catalogo` | `hidden` | 289 | 7 tablas de referencia en bloques de columnas: `B:C` Empresas (`RASSINI->EASL`, `MARASA->EAMARASA`, `RASSOC->EARASSOC`), `E:F` Sub-account->Code, `H:I` Supplier->Code, `K:L` Description->Code, `N` Period (`202601..202612`), `P` Currency (`MXN`, `USD`), `R` Transportes, `T:U` Periodo->TC (`19.5`) | Catálogo embebido en el archivo. En P-02 sirve como referencia documental para validar nombres de conceptos/cuentas del lote, pero **no reemplaza** los catálogos corporativos oficiales ni el TC de mercado. |
| 7 | `Catalogo GV` | `hidden` | 56 | 10 cols (`A:J`): Ruta, Código (`VETCMBE`, `VETCMBO`...), Clase, Moneda, Hospedaje, Avión, Autobús, Comida, Renta Auto, Taxis | Exclusivo de Gastos de Viaje. **Fuera de alcance inicial.** |
| 8 | `Catalogo1` | `hidden` | 289 | 3 pares invertidos `Code -> Name`: `C:D` Sub-account, `F:G` Supplier, `I:J` Description | Espejo invertido de `Catalogo` usado por las macros/fórmulas del archivo. Solo lectura referencial. |

### Hallazgos técnicos críticos del archivo real
1. **Carácter invisible en encabezados:** `Cost Center` en `Carga Expenses (No mover)` y `Expenses` contiene un espacio de no separación (`\u00A0` / NBSP). El parser Java (Apache POI) debe normalizar `\u00A0` → espacio estándar y `trim()` antes de validar encabezados.
2. **Claves compuestas repetidas legítimas:** En los 159 registros reales de `Carga Expenses (No mover)` existen combinaciones repetidas de `(Company, Cost Center, Account, Supplier, Desc, Month, Currency)` —por ejemplo `EAMARASA|9060|1518|EM2328|GS0056|202601|MXN` con importes `500` y `2600`, o `1618|EM2328|GS0112|202603|MXN` con `4000` y `20000`—. **No se deben deduplicar ni agrupar automáticamente** sin confirmación de Finanzas; se conservan por número de fila origen y se marcan con advertencia.
3. **Sin ejecución de macros:** El archivo es `.xlsm` (contiene `vbaProject.bin`), pero Apache POI (`XSSFWorkbook`) lee únicamente las hojas XML. Jamás se ejecutan macros en servidor ni en cliente.
4. **Tipo de cambio fijo embebido (`19.5`):** `Catalogo!T2:U13` usa `19.5` MXN/USD para todo 2026. No debe aplicarse automáticamente como conversión oficial; se preserva siempre la **moneda original** (`MXN`, `USD`, etc.).

---

## 2. Diccionario de datos (`Carga Expenses (No mover)` → Dominio P-02)

| Col Excel | Encabezado real | Campo destino propuesto | Tipo Java / SQL | Obligatorio | Ejemplo real (9060) | Notas de mapeo |
|---|---|---|---|---|---|---|
| *(meta)* | Número de fila Excel | `filaOrigen` | `Integer` / `INT` | Sí | `2` .. `160` | Trazabilidad exacta a la fila del archivo fuente. |
| `A` | `Company` | `empresaCodigo` | `String(30)` / `VARCHAR(30)` | Sí | `EASL`, `EAMARASA`, `EARASSOC` | Código de sociedad/empresa en el layout 9060. |
| `B` | `Cost Center` | `centroCostoClave` | `String(30)` / `VARCHAR(30)` | Sí | `9060` | Clave de centro de costos. |
| `C` | `Account` | `cuentaContable` | `String(30)` / `VARCHAR(30)` | Sí | `1434`, `1462`, `1215`, `1518` | Subcuenta/cuenta contable de gasto. |
| `D` | `Supplier` | `supplierCodeRef` | `String(60)` / `VARCHAR(60)` | Sí* | `EM2328`, `COIDC`, `60000057`, `FRODM-9503` | Código de proveedor o empleado (`EM*`). *Pendiente confirmar con Finanzas si se admiten códigos genéricos/empleados en Póliza. |
| `E` | `Desc` | `conceptoCodigo` | `String(30)` / `VARCHAR(30)` | Sí | `GS0094`, `GS0016`, `GS0056` | Código de concepto de gasto. |
| *(opcional)* | *(no incluido en `.xlsx` exportado)* | `conceptoDescripcion` | `String(255)` / `VARCHAR(255)` | No | *(resuelto por catálogo corporativo si existe)* | El `.xlsx` exportado por `Export_Click` contiene solo el código `Desc` (`GS*`); la descripción se resuelve opcionalmente contra catálogo interno cuando Finanzas lo confirme. |
| `F` | `Month` | `periodoYyyymm` | `String(6)` / `CHAR(6)` | Sí | `202601` .. `202612` | Periodo mensual estricto `YYYYMM`. |
| `G` | `Currency` | `moneda` | `String(10)` / `VARCHAR(10)` | Sí | `MXN`, `USD` | Código ISO 4217 en moneda original. |
| `H` | `$` | `montoPresupuestadoOrigen` | `BigDecimal(18,2)` / `DECIMAL(18,2)` | Sí | `231120.00`, `1000.00` | Importe en moneda original. Sin conversión automática a MXN. |

---

## 3. Reglas de validación: confirmadas vs. pendientes de definición por Finanzas

### 3.1 Validaciones confirmadas (implementables en primera entrega)

| Código | Nivel | Regla | Acción |
|---|---|---|---|
| `VAL-EXT-01` | Archivo (`ERROR`) | Extensión obligatoria `.xlsx` (archivo generado por el botón **Export** / `Export_Click`), tamaño máximo configurado (ej. 10 MB), legible como OpenXML válido. Si el usuario sube `.xlsm`, se rechaza indicando que ejecute previamente el botón **Export** en Excel. | Rechaza el archivo antes de parsear. |
| `VAL-LAY-01` | Archivo (`ERROR`) | Existencia obligatoria de la hoja `Carga Expenses (No mover)` (o primera hoja con las 8 columnas exactas producidas por `Export_Click`, normalizando `\u00A0` y espacios). Rechaza archivos de viajes (`Carga TE (No mover)` / `NewTE*.xlsx`). | Rechaza el archivo. |
| `VAL-LAY-02` | Archivo (`ERROR`) | Al menos 1 fila de datos no vacía después del encabezado. | Rechaza el archivo. |
| `VAL-REQ-01` | Fila (`ERROR`) | Campos obligatorios no vacíos: `Company`, `Cost Center`, `Account`, `Supplier`, `Desc`, `Month`, `Currency`, `$`. | Marca fila `INVALID`. |
| `VAL-FMT-01` | Fila (`ERROR`) | `Month` cumple regex `^20\d{2}(0[1-9]|1[0-2])$` y corresponde al `ejercicioFiscal` seleccionado en pantalla. | Marca fila `INVALID`. |
| `VAL-FMT-02` | Fila (`ERROR`) | `Currency` pertenece al catálogo de monedas soportadas (`MXN`, `USD`; extensible por configuración). | Marca fila `INVALID`. |
| `VAL-FMT-03` | Fila (`ERROR`) | `$` es numérico válido con hasta 2 decimales y dentro de rango `DECIMAL(18,2)`. | Marca fila `INVALID`. |
| `VAL-DUP-01` | Archivo (`ERROR`) | Control de archivo repetido por `sha256Hash` exacto ya confirmado previamente para el mismo ejercicio/empresa. | Bloquea confirmación duplicada (salvo flujo explícito de nueva versión autorizada). |
| `VAL-WRN-01` | Fila (`WARNING`) | Combinación repetida `(empresaCodigo, centroCostoClave, cuentaContable, supplierCodeRef, conceptoCodigo, periodoYyyymm, moneda)` dentro del mismo archivo (como ocurre en el 9060 real). | Permite continuar; conserva todas las filas y exige revisión visual. |
| `VAL-WRN-02` | Fila (`WARNING`) | Importe `<= 0` (cero o negativo). | Marca advertencia para confirmar si corresponde a reclasificación/ajuste. |
| `VAL-WRN-03` | Archivo (`WARNING`) | Presencia de datos en `Carga TE (No mover)` / `Travel Expenses`. | Informa que los gastos de viaje no fueron incluidos en este lote. |

### 3.2 Validaciones pendientes de definición por Finanzas (NO implementar arbitrariamente)

| ID | Regla pendiente | Dependencia / Pregunta a Finanzas |
|---|---|---|
| `PEND-FIN-01` | **Equivalencia de códigos de empresa** (`EASL`, `EAMARASA`, `EARASSOC` vs. catálogo corporativo QAD/IAM). | Confirmar tabla oficial de empresas y si una carga puede mezclar múltiples empresas (el 9060 real mezcla 3 empresas). |
| `PEND-FIN-02` | **Validación estricta de `Supplier` vs. `graphite-client` (`suppliers`) y códigos de empleado (`EM2328`).** | Confirmar si códigos `EM*` son válidos en presupuesto de gastos generales o si todo proveedor debe existir en `suppliers` / QAD. |
| `PEND-FIN-03` | **Validación estricta de `Account` y `Desc` (`GS*`) contra catálogo maestro corporativo.** | Definir fuente oficial del plan de cuentas y catálogo de conceptos `GS*` (¿QAD o tabla administrada en `ms-poliza-electronica`?). |
| `PEND-FIN-04` | **Política de `Tope CC` (bloqueante vs. informativa) y conversión multimoneda.** | Confirmar si exceder el tope aprobado bloquea la publicación o solo alerta, y cuál es la fuente oficial del tipo de cambio para consolidar `USD` + `MXN`. |
| `PEND-FIN-05` | **Política de versionado / reemplazo de presupuesto mensual.** | Al subir una nueva versión del mismo `(ejercicio, empresa, CC)`, ¿reemplaza la versión anterior, crea una versión incremental o suma ajustes? ¿Qué pasa si ya existen compromisos/requisiciones ligadas? |
| `PEND-FIN-06` | **Integración de Gastos de Viaje (`Carga TE` / `Travel Expenses`).** | Confirmar si Gastos de Viaje entrará en Póliza Electrónica en un sprint posterior o permanece en otro proceso. |
