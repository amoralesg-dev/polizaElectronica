# 02 — Diseño Funcional y Propuesta Visual de `P-02 — Carga de Presupuesto Mensual`

**Proyecto:** Póliza Electrónica — Rassini  
**Referencia UX:** `C:\workspace\polizaElectronica\prototipo_poliza_electronica_v3.html` (vistas `TR-06` y `TR-04`)  
**Librería UI corporativa:** `@rassini/rassini-ui` (Angular 17)  
**Estado:** Diseño funcional y visual (sin componentes Angular de producción todavía)

---

## 1. Diseño funcional de `P-02`

`P-02 — Carga de Presupuesto Mensual` es una vista administrativa fuera de los 4 procesos BPMN de operación diaria, restringida al perfil responsable de presupuesto (permiso IAM dedicado por autorizar, p. ej. `POLIZA_PRESUPUESTO_CARGAR`). Su salida alimenta la consulta de disponibilidad presupuestal (`TR-04` / `EV-05` / `RF-03`).

### Sección A — Selección de archivo y parámetros de carga
- **Instrucción visible obligatoria en la parte superior de la pantalla:**
  > *"Antes de cargar su presupuesto, abra la plantilla corporativa en Excel, actualice sus datos, ejecute los cálculos y utilice el botón Export para generar el archivo de carga."*
- **Selector de archivo** (drag & drop + botón examinar): acepta únicamente **`.xlsx`** (archivo definitivo generado por `Export_Click`, sin macros ni recálculo de fórmulas en Póliza Electrónica). Si el usuario selecciona un `.xlsm`, se muestra aviso claro indicando ejecutar el botón **Export** en Excel.
- **Metadatos mostrados inmediatamente**: nombre del archivo, tamaño en KB/MB, tipo MIME y verificación de huella (`SHA-256` en backend).
- **Parámetros obligatorios del lote**:
  - `Ejercicio fiscal` (ej. `2026`).
  - `Tope aprobado del CC` (opcional/captura independiente; **no** se asume presente en el archivo `.xlsx` exportado).
  - `Comentarios / motivo de carga` (ej. *"Presupuesto inicial 2026 CC 9060"*).
- **Validación estructural temprana**: verifica las 8 columnas exactas producidas por `Export_Click` (`Company`, `Cost Center`, `Account`, `Supplier`, `Desc`, `Month`, `Currency`, `$`, normalizando `\u00A0`). Rechaza archivos de gastos de viaje (`Carga TE`) o layouts distintos.

### Sección B — Validación de registros
El backend (Java 21 + Apache POI) lee únicamente los **valores planos** del archivo `.xlsx` exportado (sin ejecutar VBA, sin recalcular fórmulas y sin convertir monedas), clasificando cada línea en:
- **`VALID`**: cumple formato, obligatoriedad y referencias confirmadas.
- **`WARNING`**: válida estructuralmente, pero presenta alerta (clave compuesta repetida en el lote, importe `<= 0`, presencia de hoja `Carga TE` omitida, o referencia externa pendiente de validación oficial).
- **`INVALID`**: error bloqueante de formato, campo obligatorio vacío, periodo fuera de ejercicio, moneda no soportada o importe no numérico.

### Sección C — Previsualización interactiva
- **Tarjetas de resumen (KPIs)** arriba de la tabla:
  - Total de filas leídas (`159` en el 9060 real).
  - Válidas (`verde`), Con advertencias (`ámbar`), Con errores (`rojo`).
  - Totales agrupados **por moneda original** (`MXN`, `USD`) — sin mezclar ni convertir a MXN.
- **Filtros rápidos**:
  - Estado de validación: `Todos` | `Válidos` | `Advertencias` | `Inválidos`.
  - Filtros secundarios: `Empresa`, `Centro de Costos`, `Periodo (YYYYMM)`, `Moneda`, búsqueda por `Cuenta / Concepto / Proveedor`.
- **Columnas de la tabla de previsualización**:
  1. `Fila origen` (`#`)
  2. `Empresa`
  3. `Centro de costos`
  4. `Cuenta`
  5. `Concepto` (código + descripción si existe)
  6. `Proveedor`
  7. `Periodo (YYYYMM)`
  8. `Moneda`
  9. `Importe original` (formateado en su moneda)
  10. `Estado` (badge `Válido` / `Advertencia` / `Error`)
  11. `Detalle de errores / advertencias`

### Sección D — Confirmación de carga
- **Regla de habilitación**: el botón **Confirmar carga** solo se habilita cuando `invalidCount == 0` y `validCount + warningCount > 0`.
- **Diálogo modal de confirmación** obligatorio que muestra:
  - `cargaId` (UUID único del lote en borrador).
  - Archivo y `SHA-256` (confirmando que no es un archivo repetido ya publicado).
  - Resumen de registros a publicar y totales por moneda original.
  - Aviso explícito si existen `WARNING` (por ejemplo, claves repetidas que se conservarán sin agrupar).
  - Campo de confirmación/observaciones del responsable.
- **Trazabilidad**: registra `usuarioResponsable` (desde JWT `sub`), `fechaCarga`, estado final (`CONFIRMED` / `CANCELLED`), y permite descargar el acuse/resumen o el reporte CSV de errores.

---

## 2. Propuesta visual de las 5 pantallas

Coherente con la estética limpia de `prototipo_poliza_electronica_v3.html` y construida con componentes estándar de `@rassini/rassini-ui` (encabezado de módulo, stepper, tarjetas KPI, tabla paginada, badges de estado, modales y toasts).

### Pantalla 1 — Carga de archivo (`P-02 / Paso 1`)
```text
+----------------------------------------------------------------------------------+
| Presupuesto > Carga de Presupuesto Mensual (P-02)        [Ver histórico de cargas]|
| [1. Seleccionar archivo] -> [2. Validar y previsualizar] -> [3. Confirmar]       |
+----------------------------------------------------------------------------------+
| [i] Antes de cargar su presupuesto, abra la plantilla corporativa en Excel,      |
|     actualice sus datos, ejecute los cálculos y utilice el botón Export para     |
|     generar el archivo de carga.                                                 |
|     (Formato esperado: .xlsx de 8 columnas de gastos. Viajes en alcance aparte.) |
|                                                                                  |
| Ejercicio fiscal: [ 2026 v ]    Observaciones: [ Presupuesto inicial CC 9060   ] |
|                                                                                  |
| +------------------------------------------------------------------------------+ |
| |        Arrastra aquí tu archivo .xlsx exportado desde Excel (Export)         | |
| |                     [ Seleccionar archivo .xlsx ]                            | |
| |  Archivo seleccionado: NewExpenses16122026.xlsx (28 KB)                      | |
| +------------------------------------------------------------------------------+ |
|                                                [Cancelar]  [Validar archivo ->]  |
+----------------------------------------------------------------------------------+
```

### Pantalla 2 — Validación y previsualización (`P-02 / Paso 2`)
```text
+----------------------------------------------------------------------------------+
| Lote: #BGT-2026-0042 | Archivo: Template - 9060 Macro.xlsm | Estado: VALIDATED   |
+----------------------------------------------------------------------------------+
| [Total: 159]  [Válidos: 141]  [Advertencias: 18]  [Errores: 0]                   |
| Totales en moneda original:  MXN $3,038,439.00  |  USD $1,000.00                 |
+----------------------------------------------------------------------------------+
| [!] Advertencias del archivo:                                                    |
|  - 18 filas comparten clave compuesta (se conservan sin agrupar).                |
|  - Se detectó hoja "Carga TE (No mover)" con 7 filas (omitida en esta fase).     |
+----------------------------------------------------------------------------------+
| Estado: [Todos v]  Periodo: [Todos v]  Moneda: [Todas v]  Buscar: [___________]  |
|----------------------------------------------------------------------------------|
| Fila | Empresa  | CC   | Cuenta | Concepto | Proveedor | Periodo | Mon | Importe |
| 2    | EASL     | 9060 | 1434   | GS0094   | EM2328    | 202601  | MXN | 231,120 |
| 3    | EAMARASA | 9060 | 1462   | GS0016   | COIDC     | 202605  | USD |   1,000 |
| ...                                                                              |
+----------------------------------------------------------------------------------+
| [<- Cambiar archivo]  [Exportar errores/avisos CSV]       [Confirmar carga ->]   |
+----------------------------------------------------------------------------------+
```

### Pantalla 3 — Confirmación de carga (Modal sobre Paso 2)
```text
+--------------------------------------------------------------+
| Confirmar publicación de presupuesto mensual             [X] |
+--------------------------------------------------------------+
| Lote:        BGT-2026-0042                                   |
| Ejercicio:   2026                                            |
| Archivo:     Template - 9060 Macro.xlsm (SHA-256: 9f3a...1c) |
| Registros:   159 filas (141 válidas, 18 advertencias, 0 err) |
| Totales:     MXN $3,038,439.00 | USD $1,000.00               |
|                                                              |
| [!] Esta acción registrará el presupuesto mensual y dejará   |
|     evidencia de auditoría a nombre de: amoralesg            |
|                                                              |
| Comentario final (opcional):                                 |
| [__________________________________________________________] |
|                                                              |
|                       [Cancelar]   [Confirmar publicación]   |
+--------------------------------------------------------------+
```

### Pantalla 4 — Resultado y resumen (`P-02 / Paso 3`)
```text
+----------------------------------------------------------------------------------+
| [OK] Presupuesto mensual publicado correctamente                                 |
+----------------------------------------------------------------------------------+
| Folio de carga:  BGT-2026-0042          Estado:        CONFIRMED                 |
| Responsable:     amoralesg              Fecha/Hora:    2026-12-16 16:45:10       |
| Registros:       159 publicados         Empresas:      EASL, EAMARASA, EARASSOC  |
| Totales origen:  MXN $3,038,439.00      USD $1,000.00                            |
+----------------------------------------------------------------------------------+
| [Ir a Control Presupuestal (TR-04)]  [Ver detalle de auditoría]  [Nueva carga]   |
+----------------------------------------------------------------------------------+
```

### Pantalla 5 — Consulta de errores, histórico y auditoría (`P-02 / Histórico`)
```text
+----------------------------------------------------------------------------------+
| Histórico de Cargas de Presupuesto Mensual                     [+ Nueva carga]   |
+----------------------------------------------------------------------------------+
| Ejercicio: [2026 v]   Estado: [Todos v]   Usuario: [__________]   [Buscar]       |
|----------------------------------------------------------------------------------|
| Folio         | Fecha      | Usuario   | Archivo             | Filas | Estado    |
| BGT-2026-0042 | 2026-12-16 | amoralesg | Template - 9060...  | 159   | CONFIRMED |
| BGT-2026-0041 | 2026-12-15 | amoralesg | Presupuesto_v1.xlsx | 159   | REJECTED  |
|----------------------------------------------------------------------------------|
| Acciones por fila: [Ver previsualización] [Ver errores/avisos] [Descargar CSV]   |
+----------------------------------------------------------------------------------+
```

### Componentes `@rassini/rassini-ui` a reutilizar
- Layout estándar de página con breadcrumb y stepper de 3 pasos.
- Tarjetas de métricas/KPI (`stats` / `metric`).
- Tabla corporativa con paginación, ordenamiento y filtros reactivos.
- Badges semánticos (`success`, `warning`, `danger`, `info`).
- Banners de alerta/aviso (`notice`) y modal de confirmación con motivo.
