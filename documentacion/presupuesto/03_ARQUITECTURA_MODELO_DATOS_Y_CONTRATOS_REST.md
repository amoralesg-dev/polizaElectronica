# 03 — Modelo de Datos Mensual, Contratos REST, Auditoría y Riesgos (`P-02`)

**Proyecto:** Póliza Electrónica — Rassini  
**Microservicio destino (propuesto):** `ms-poliza-electronica` (Java 21 / Spring Boot / MySQL 8 / Flyway)  
**Estado:** Propuesta arquitectónica y técnica actualizada — **ingesta exclusiva de `.xlsx` procesado en Excel (`Export_Click`), sin ejecución VBA ni recálculo de fórmulas en Java** (sin tablas creadas, sin Flyway `V6`, sin endpoints implementados)

---

## 0. Principio arquitectónico de ingesta (confirmado)

- **Responsabilidad de Excel (`Template - 9060 Macro.xlsm`):** captura de datos, resolución de fórmulas `VLOOKUP`/`XLOOKUP`, cálculo de `Tope CC`, conversión referencial a MXN y generación del `.xlsx` definitivo mediante `Export_Click`.
- **Responsabilidad de `ms-poliza-electronica` (Java 21 + Apache POI):** leer únicamente los **valores planos** de las 8 columnas del `.xlsx` exportado, validar reglas confirmadas, previsualizar, confirmar con idempotencia y persistir importes en **moneda original**. **No reproduce `Export_Click` ni ejecuta VBA ni fórmulas.**

---

## 1. Modelo de datos mensual propuesto (Entregable 6)

### 1.1 Evaluación de reutilización de `PartidaPresupuestal`
Actualmente existe la entidad `PartidaPresupuestal` (`partida_presupuestal`), diseñada con granularidad **anual por centro de costos y clave de partida** (`clave_partida`, `centro_costo_clave`, `anio_fiscal`, `moneda`, `monto_asignado`, `monto_comprometido`, `monto_ejercido`, `monto_disponible`).

**Decisión arquitectónica recomendada:**
- **Conservar intacta `partida_presupuestal`** para no romper `S03-01` / `S03-02` ni el flujo actual de Evaluación de Proveedores (`EV-05`).
- **Introducir 3 tablas nuevas** (en una futura migración Flyway asignada mediante el registro compartido D1/D2, **NO creada todavía**) para el módulo de Presupuesto Mensual `P-02`:

#### A. `presupuesto_carga` (cabecera de lote, idempotencia y auditoría)
| Columna | Tipo SQL | Restricciones | Propósito |
|---|---|---|---|
| `id` | `BIGINT` | PK, AI | Identificador interno |
| `carga_uuid` | `CHAR(36)` | UNIQUE, NOT NULL | Identificador público único del lote |
| `ejercicio_fiscal` | `INT` | NOT NULL | Año fiscal del lote (ej. `2026`) |
| `nombre_archivo` | `VARCHAR(255)` | NOT NULL | Nombre original del archivo |
| `sha256_hash` | `CHAR(64)` | NOT NULL, INDEX | Huella para control de archivo repetido |
| `tamano_bytes` | `BIGINT` | NOT NULL | Tamaño del archivo |
| `estado` | `VARCHAR(30)` | NOT NULL | `UPLOADED`, `VALIDATING`, `VALIDATED_OK`, `VALIDATED_WITH_WARNINGS`, `VALIDATED_WITH_ERRORS`, `CONFIRMED`, `CANCELLED`, `FAILED` |
| `total_filas` | `INT` | NOT NULL | Total de filas leídas |
| `filas_validas` | `INT` | NOT NULL | Filas `VALID` |
| `filas_advertencia` | `INT` | NOT NULL | Filas `WARNING` |
| `filas_error` | `INT` | NOT NULL | Filas `INVALID` |
| `observaciones` | `VARCHAR(500)` | NULL | Comentarios del responsable |
| `usuario_responsable` | `VARCHAR(120)` | NOT NULL | `sub` del JWT OAuth2 |
| `confirmado_por` | `VARCHAR(120)` | NULL | Usuario que confirmó la publicación |
| `confirmado_at` | `DATETIME` | NULL | Timestamp de confirmación |
| `created_at` | `DATETIME` | NOT NULL | Fecha de creación |

#### B. `presupuesto_mensual_linea` (detalle mensual en moneda original)
| Columna | Tipo SQL | Restricciones | Propósito |
|---|---|---|---|
| `id` | `BIGINT` | PK, AI | Identificador de línea |
| `carga_id` | `BIGINT` | FK -> `presupuesto_carga.id`, NOT NULL | Lote de origen |
| `fila_origen` | `INT` | NOT NULL | Número de fila en `Carga Expenses (No mover)` |
| `empresa_codigo` | `VARCHAR(30)` | NOT NULL | `EASL`, `EAMARASA`, `EARASSOC` |
| `centro_costo_clave` | `VARCHAR(30)` | NOT NULL | Ej. `9060` |
| `cuenta_contable` | `VARCHAR(30)` | NOT NULL | Ej. `1434`, `1462` |
| `concepto_codigo` | `VARCHAR(30)` | NOT NULL | Ej. `GS0094` |
| `concepto_descripcion` | `VARCHAR(255)` | NULL | Opcional (el `.xlsx` exportado solo trae `concepto_codigo`; se completa desde catálogo interno si aplica) |
| `supplier_code_ref` | `VARCHAR(60)` | NOT NULL | Referencia a `suppliers` (`graphite-client`) o código de proveedor del layout |
| `periodo_yyyymm` | `CHAR(6)` | NOT NULL | `YYYYMM` (ej. `202601`) |
| `moneda` | `VARCHAR(10)` | NOT NULL | Moneda original (`MXN`, `USD`) |
| `monto_presupuestado_origen` | `DECIMAL(18,2)` | NOT NULL | Importe en moneda original (sin conversión a MXN) |
| `estado_validacion` | `VARCHAR(20)` | NOT NULL | `VALID`, `WARNING`, `INVALID` |
| `mensajes_validacion_json` | `TEXT` | NULL | Lista JSON de códigos y mensajes de error/advertencia |
| `activo` | `BOOLEAN` | NOT NULL, DEFAULT FALSE | `TRUE` solo cuando el lote pasa a `CONFIRMED` |

> **Índices recomendados:** `(carga_id, estado_validacion)`, `(empresa_codigo, centro_costo_clave, periodo_yyyymm, activo)`, `(cuenta_contable, concepto_codigo)`.

#### C. `presupuesto_tope_cc` (tope aprobado por CC y ejercicio, sin cálculos derivados)
| Columna | Tipo SQL | Restricciones | Propósito |
|---|---|---|---|
| `id` | `BIGINT` | PK, AI | Identificador |
| `empresa_codigo` | `VARCHAR(30)` | NULL | Opcional si el tope es consolidado por CC |
| `centro_costo_clave` | `VARCHAR(30)` | NOT NULL | Ej. `9060` |
| `ejercicio_fiscal` | `INT` | NOT NULL | Ej. `2026` |
| `moneda` | `VARCHAR(10)` | NOT NULL | Moneda del tope aprobado |
| `monto_tope_aprobado` | `DECIMAL(18,2)` | NOT NULL | Captura administrativa independiente por CC/ejercicio (no se asume presente en el `.xlsx` exportado). **NO** se persisten `Presupuestado` ni `Diferencia`. |
| `carga_id` | `BIGINT` | FK -> `presupuesto_carga.id`, NULL | Lote que registró/actualizó el tope |
| `updated_by` / `updated_at` | `VARCHAR(120)` / `DATETIME` | NOT NULL | Auditoría |

---

## 2. Contratos REST propuestos (Entregable 7 — solo diseño)

Base path propuesto: `/api/v1/presupuesto/cargas`  
Seguridad: JWT OAuth2 RS256 (IAM corporativo) + permiso específico por autorizar (propuesta: `POLIZA_PRESUPUESTO_CARGAR` para escritura y `POLIZA_PRESUPUESTO_VER` para consulta).

| # | Método y Ruta | Propósito | Request / Query | Response y Códigos HTTP |
|---|---|---|---|---|
| 1 | `POST /api/v1/presupuesto/cargas` | Iniciar carga y validar archivo `.xlsx` exportado por `Export_Click` (lectura de valores planos con Apache POI) | `multipart/form-data`: `file` (`.xlsx`), `ejercicioFiscal`, `observaciones`, `topeAprobado` (opt). Header opcional `Idempotency-Key`. | `201 Created`: `PresupuestoCargaResumenDTO` (`cargaUuid`, `estado`, contadores, `totalesPorMoneda`, `advertenciasArchivo`).<br>`400 Bad Request` (extensión `.xlsm`/no `.xlsx` o layout distinto a 8 columnas).<br>`409 Conflict` (archivo `sha256Hash` ya confirmado previamente).<br>`413 Payload Too Large`. |
| 2 | `GET /api/v1/presupuesto/cargas/{cargaUuid}` | Consultar cabecera y resumen de una carga | Path `cargaUuid` | `200 OK`: `PresupuestoCargaResumenDTO`. `404 Not Found`. |
| 3 | `GET /api/v1/presupuesto/cargas/{cargaUuid}/preview` | Consultar previsualización paginada y filtrable | Query: `estadoValidacion` (`VALID`/`WARNING`/`INVALID`), `empresaCodigo`, `centroCostoClave`, `periodoYyyymm`, `moneda`, `q`, `page`, `size` | `200 OK`: `Page<PresupuestoLineaPreviewDTO>`. `404 Not Found`. |
| 4 | `GET /api/v1/presupuesto/cargas/{cargaUuid}/errores` | Consultar o exportar únicamente errores y advertencias | Query: `format=json\|csv` | `200 OK`: lista de incidencias (`filaOrigen`, `codigoRegla`, `severidad`, `campo`, `mensaje`) o `text/csv`. |
| 5 | `POST /api/v1/presupuesto/cargas/{cargaUuid}/confirmar` | Confirmar y publicar el lote (idempotente) | Body: `{ "observacionesConfirmacion": "..." }`. Header `Idempotency-Key`. | `200 OK`: `PresupuestoCargaResumenDTO` (`estado=CONFIRMED`).<br>`409 Conflict` (ya confirmada/cancelada o tiene errores `filasError > 0`).<br>`422 Unprocessable Entity` (regla de negocio bloqueante). |
| 6 | `POST /api/v1/presupuesto/cargas/{cargaUuid}/cancelar` | Cancelar una carga en borrador/validada | Body: `{ "motivo": "..." }` | `200 OK`: `PresupuestoCargaResumenDTO` (`estado=CANCELLED`). `409 Conflict` si ya fue `CONFIRMED`. |
| 7 | `GET /api/v1/presupuesto/cargas` | Recuperar histórico de cargas y auditoría | Query: `ejercicioFiscal`, `estado`, `usuarioResponsable`, `page`, `size` | `200 OK`: `Page<PresupuestoCargaResumenDTO>`. |

---

## 3. Estrategia de cargas duplicadas, auditoría y recuperación (Entregable 8)

1. **Control de archivo repetido (`SHA-256`)**: al subir el archivo se calcula `sha256_hash` en streaming. Si existe una carga previa con el mismo `sha256_hash` y `estado = CONFIRMED` para el mismo `ejercicio_fiscal`, el backend responde `409 Conflict` indicando el `cargaUuid` original.
2. **Idempotencia en confirmación**: `POST /confirmar` valida transición de estado (`VALIDATED_OK` / `VALIDATED_WITH_WARNINGS` → `CONFIRMED`) dentro de una única transacción `@Transactional` con bloqueo optimista (`@Version`). Reintentos con el mismo `Idempotency-Key` devuelven el resultado ya confirmado sin duplicar líneas activas.
3. **Separación staging vs. publicado**: las líneas nacen con `activo = false`. Solo al confirmar pasan a `activo = true`, evitando que una carga abandonada o fallida contamine la disponibilidad presupuestal.
4. **Auditoría integral**: cada evento (`UPLOAD`, `VALIDATE`, `CONFIRM`, `CANCEL`, `REJECT`) queda trazado con `usuario_responsable`, timestamp, `carga_uuid`, `sha256_hash`, contadores y observaciones.
5. **Recuperación ante fallos**: si ocurre un error técnico durante el parseo, la carga queda en `FAILED` sin activar ninguna línea y el usuario puede corregir y volver a cargar sin intervención manual en BD.

---

## 4. Dependencias con IAM, catálogos y Finanzas (Entregable 9)

| Área / Sistema | Dependencia concreta | Restricción arquitectónica |
|---|---|---|
| **IAM (`employee-portal`)** | Definir y autorizar permisos dedicados (`POLIZA_PRESUPUESTO_CARGAR`, `POLIZA_PRESUPUESTO_VER`) y asignarlos a los roles de Finanzas/Contraloría. | No modificar IAM sin autorización explícita. |
| **Catálogo de Proveedores (`graphite-client`)** | Si Finanzas exige validar `supplierCodeRef` contra proveedores existentes, consumir la tabla/API interna de `suppliers` de `graphite-client` mediante cliente S2S autorizado. | **No conectarse directamente a Graphite** ni duplicar el catálogo maestro. |
| **Catálogos internos (`ms-poliza-electronica`)** | Reutilizar `CentroCosto` existente; definir origen oficial de Empresas (`EASL`/`EAMARASA`/`EARASSOC`), Cuentas Contables y Conceptos (`GS*`). | No inventar equivalencias de códigos. |
| **Finanzas (Negocio)** | Resolver las 6 definiciones pendientes (`PEND-FIN-01` a `PEND-FIN-06` del documento `01`). | Marcar reglas no confirmadas como advertencia hasta recibir definición oficial. |
| **Coordinación Flyway (D1 / D2)** | Reservar número de migración único en el registro compartido antes de crear la migración de `presupuesto_*`. | No habilitar `outOfOrder`, `clean` ni `repair`. |

---

## 5. Riesgos, decisiones pendientes y estimación de implementación (Entregable 10)

### Riesgos principales
1. **Mezcla de empresas en un mismo archivo 9060** (`EASL`, `EAMARASA`, `EARASSOC`): si los permisos IAM se restringen por empresa, la validación debe verificar autorización sobre todas las empresas presentes en el archivo.
2. **Códigos de empleado (`EM2328`) en la columna `Supplier`**: una validación ingenua contra `suppliers` rechazaría filas válidas del 9060 real si Finanzas no aclara `PEND-FIN-02`.
3. **Claves compuestas repetidas legítimas**: aplicar un `UNIQUE KEY` sobre `(empresa, cc, cuenta, proveedor, concepto, mes, moneda)` rompería la carga del archivo 9060 real.
4. **Conversión a MXN sin fuente oficial de TC**: mezclar `MXN` y `USD` con un tipo de cambio hardcodeado (`19.5`) distorsionaría el control presupuestal.

### Estimación de implementación (referencial — sin alterar las horas oficiales del Sprint 03)
| Fase | Alcance | Estimación |
|---|---|---|
| **Fase 1 — Migración y Parser Backend** | Migración Flyway (versión asignada en registro compartido), entidades, repositorios, parser Apache POI (`Carga Expenses (No mover)` sin macros) y motor de validaciones confirmadas. | 10 h |
| **Fase 2 — API REST e Idempotencia** | Controlador `/api/v1/presupuesto/cargas`, preview paginado, confirmación/cancelación transaccional, exportación CSV de errores y pruebas de integración. | 10 h |
| **Fase 3 — Frontend Angular (`P-02`)** | 5 pantallas con `@rassini/rassini-ui`, filtros, modal de confirmación, manejo de errores/advertencias y pruebas unitarias. | 12 h |
| **Fase 4 — Integración catálogos y cierre Finanzas** | Incorporar reglas que confirme Finanzas (`PEND-FIN-01..05`) e integración S2S opcional con `graphite-client/suppliers`. | 6 h |
| **Total referencial** | **Implementación completa de P-02** | **38 h** |
