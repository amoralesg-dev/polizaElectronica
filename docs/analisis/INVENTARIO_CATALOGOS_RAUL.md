# Inventario Técnico de Catálogos — Solución Póliza Electrónica (Proveedor Raúl)

> **Modo de ejecución**: Análisis estrictamente de **SOLO LECTURA** sobre los artefactos locales en `C:\workspace\EntregaRaul`. No se modificó ningún archivo del proveedor ni se accedió a ambientes externos.

---

## 1. Artefactos Locales Inspeccionados

| Subproyecto / Carpeta | Ruta Local | Tipo | Hallazgos Clave |
| :--- | :--- | :--- | :--- |
| **POLIZA-ELECTRONICA** | `C:\workspace\EntregaRaul\POLIZA-ELECTRONICA` | Frontend Angular + PrimeNG + `rassini-ui-0.0.1.tgz` | Páginas `dashboard`, `solicitud-pago`, `consultas`, `usuarios`, `configuracion` (stub vacío). Servicios REST hacia `:8080` y `ms-pagos` (`:8082`). |
| **POLIZA-ELECTRONICA-BACKEND** | `C:\workspace\EntregaRaul\POLIZA-ELECTRONICA-BACKEND` | Backend Spring Boot (`ms-poliza`, MySQL `poliza`) | 7 controladores REST, 38 entidades JPA, 38 repositorios, `DataSeederConfig.java`, backup SQL `backups/poliza_backup_20261001_112033.sql` (39 tablas), 5 archivos CSV en `archivos/` y `catalogo_tablas_poliza_electronica.xlsx`. |
| **ms_flowNew / ms-flow / app-flow** | `C:\workspace\EntregaRaul\ms_flowNew\ms-flow` | Motor de aprobaciones Flowable | Migraciones Flyway `V1__schema.sql`, `V2__data_catalogos.sql`, `V3__drop_local_identity.sql` y backup `sistema_aprobaciones_20261001_120031.sql`. No consumido aún por `POLIZA-ELECTRONICA`. |

---

## 2. Catálogos Encontrados por Categoría y Origen

### 2.1 Catálogos Dinámicos en BD con API REST (Solo Lectura, Sin CRUD)
Todos exponen únicamente `GET /activas` o `GET /activos` en `POLIZA-ELECTRONICA-BACKEND`:
1. **Empresas (`empresas` + `empresa_clasificacion`)**: `EmpresaController` (`GET /api/empresas/activas`), consumido por `empresa.service.ts`. Backup SQL tiene **3 registros** sembrados por `DataSeederConfig`, mientras `archivos/Empresas.csv` tiene **23 empresas**.
2. **Centros de Costos (`centros_costo`)**: `CentrosCostoController` (`GET /api/centros-costo/activos`), consumido por `centro-costo.service.ts`. **19 registros** en BD y `Cencos.csv` (vigencia 2026, incluye campos `codigo_qad`, `sincronizado_qad`).
3. **Conceptos de Gasto (`conceptos_gasto`)**: `ConceptosGastoController` (`GET /api/conceptos-gasto/activos`), consumido por `concepto-gasto.service.ts`. **59 registros** en BD y `Congas.csv` (vigencia 2026, `tipo`: `GO`/`SU`, `cuenta_contable`).
4. **Proyectos (`proyectos`)**: `ProyectoController` (`GET /api/proyectos/activos`), consumido por `proyecto.service.ts`. **55 registros** en BD y `Proyectos.csv`.
5. **Equivalencias AMEX (`equivalencias_amex`)**: `EquivalenciasAmexController` (`GET /api/equivalencias-amex/activas`). **361 registros** en BD y `EquivAMEX.csv`. **No consumido** por el frontend.

### 2.2 Catálogo Consumido de Microservicio Corporativo Externo
6. **Proveedores / Beneficiarios y Cuentas Bancarias**: Consumido en frontend por `supplier.service.ts` desde `GET http://localhost:8082/ms-pagos/api/suppliers`. Usado en `solicitud-pago.ts` para beneficiarios, bancos, cuentas y moneda (`bankCurrency`).

### 2.3 Catálogos con Tabla Vacía (`0` registros) y Hardcodeados / Mock en Frontend
7. **Tipos de Solicitud (`tipos_solicitud`)**: Tabla vacía (`0` registros), sin controller. Hardcodeado en `solicitud-pago.ts` (4 valores: `CFDI`, `CFDI_EXT`, `SIN_COMPROBANTE`, `HONORARIOS`).
8. **Formas de Pago (`formas_pago`)**: Tabla vacía (`0` registros), sin controller. Hardcodeado en `solicitud-pago.ts` (`Transferencia Electrónica` / `Cheque`).
9. **Estados de Solicitud (`estados_solicitud`)**: Tabla vacía (`0` registros), sin controller. Hardcodeado en `consultas.ts` (4 valores: `Todos`, `Pagado`, `Prog. Pago`, `Con Compras`).
10. **Usuarios y Roles (`usuarios`)**: Tabla vacía (`0` registros), sin controller. Mock en `localStorage` (`'rassini-usuarios'`) en `usuarios.ts` con 2 usuarios y roles hardcodeados (`['ADMIN', 'USER']`) en `usuario-form.ts`.
11. **Rutas / Flujos de Aprobación (`flujos_aprobacion`, `niveles_aprobacion`, `delegaciones_aprobacion`)**: Tablas vacías (`0` registros) en `poliza`. Hardcodeado en `solicitud-pago.ts` (`RUTA1` — `GASTOS ESPECIALES - S.Cisneros`).

### 2.4 Tablas de Catálogo en BD (`poliza`) Vacías (`0` registros) y Sin Consumo
12. `bancos`, `beneficiarios`, `cuentas_bancarias`, `monedas`, `tipos_anticipo`, `estados_anticipo`, `tipos_recibo`, `periodos_presupuestales`, `presupuestos` (todas existen como Entity + Repository en `POLIZA-ELECTRONICA-BACKEND` pero con `0` registros y sin endpoints REST).

### 2.5 Catálogos en `ms_flowNew/ms-flow` (`V2__data_catalogos.sql`)
13. **`cat_situacion`**: **31 situaciones/estados** de flujos `COMPROBACIONES` y `FOLIOS`.
14. **`cat_ruta`**: **59 rutas de aprobación** corporativas + **`ruta_transicion`** (matriz de transiciones).

### 2.6 Catálogos Solicitados que NO Existen en la Solución de Raúl
No se encontró tabla, archivo ni constante para: **Plantas/Localidades**, **Departamentos/Áreas**, **Roles/Permisos (BD)**, **Categorías de Proveedores**, **Condiciones/Días de Crédito**, **Partidas Presupuestales**, **Motivos de Rechazo/Devolución**, **Tipos de Contrato**, **Impuestos/Tasas** ni **Unidades de Medida**.
