# Auditoría Técnica del Desarrollo Anterior del Proveedor (`EntregaRaul`)

**Fecha:** 2026-11-18  
**Alcance:** Inspección en modo solo lectura de `C:\workspace\EntregaRaul`  
**Estado:** Investigación completada sin modificar archivos ni ejecutar scripts.

---

## 1. Arquitectura General Encontrada

En `C:\workspace\EntregaRaul` coexisten **dos sistemas independientes** (sin integración entre sí):

1. **Sistema de Aprobaciones Dinámico (Motor BPM Flowable)**:
   - `ms_flowNew/ms-flow` (Spring Boot 3.4.3, Java 21, Flowable 7.2.0, MySQL `sistema_aprobaciones`, Flyway, JWT `HS384`, puerto `8085`).
   - `ms-flow` (versión anterior sobre PostgreSQL, puerto `8080`).
   - `app-flow` (Angular 21.2.0, PrimeNG 21.1.9, `@rassini/rassini-ui` v0.0.6, recibe token por query param `?token=...`).
2. **Póliza Electrónica**:
   - `POLIZA-ELECTRONICA-BACKEND` (Spring Boot 3.5.13, Java 21, Hibernate `ddl-auto: update`, MySQL `poliza`, sin Spring Security).
   - `POLIZA-ELECTRONICA` (Angular 21.2.0, PrimeNG 21.1.9, `rassini-ui` v0.0.1).

> Aunque `POLIZA-ELECTRONICA/documentos/documento_tecnico_poliza_electronica_comite_ti_v5.pdf` describe una arquitectura de 7 microservicios con Kong, Keycloak, Redis y RabbitMQ, el código real son **dos monolitos Spring Boot separados** sin API Gateway ni integración entre ellos.

---

## 2. Diagrama Entidad-Relación (Modelo Existente en `EntregaRaul`)

```mermaid
erDiagram
    CAT_RUTA ||--o{ RUTA_TRANSICION : "define"
    CAT_RUTA ||--o{ SOLICITUD : "rige"
    CAT_SITUACION ||--o{ SOLICITUD : "estado_actual"
    SOLICITUD ||--o{ SOLICITUD_HISTORIAL : "registra"
    CAT_RUTA ||--o{ PASSWORD_CONFIG : "configura"

    EMPRESAS ||--o{ CENTROS_COSTO : "agrupa"
    CENTROS_COSTO ||--o{ PRESUPUESTOS : "asigna"
    SOLICITUDES_PAGO ||--o{ SOLICITUDES_DETALLE : "contiene"
    SOLICITUDES_PAGO ||--o{ SOLICITUDES_DOCUMENTOS : "adjunta"
    SOLICITUDES_PAGO ||--o{ CFDI_SOLICITUD_DETALLE : "asocia"
```

---

## 3. Hallazgos Clave por Módulo

### A. Motor BPM (`ms_flowNew\ms-flow`)
- **Completado**: Catálogos `cat_situacion` (32 códigos) y `cat_ruta` (57 rutas), CRUD de rutas (`RutaAdminController`), administración BPM (`BpmAdminController`), y configuración de password por transición (`AdminController`).
- **Incompleto / Riesgos**:
  - `SolicitudServiceImpl.transicionar` actualiza únicamente MySQL (`solicitud` y `solicitud_historial`) **sin completar tareas en Flowable (`TaskService.complete`)**.
  - `BpmnGeneratorServiceImpl.generarYDesplegarProceso` conecta `start` siempre a la primera transición (`sit_20`), sin gateways condicionales ni `candidateGroups`.
  - `FolioGeneratorServiceImpl.generarFolio` usa `AtomicInteger` en memoria reiniciado en cada arranque.

### B. Póliza Electrónica (`POLIZA-ELECTRONICA-BACKEND` + `POLIZA-ELECTRONICA`)
- **Completado**:
  - Catálogos de solo lectura (`EmpresaController`, `CentrosCostoController`, `ConceptosGastoController`, `ProyectoController`, `EquivalenciasAmexController`).
  - Validación de CFDI XML contra CloudCore API (`FacturaXmlServiceImpl` -> `CloudCoreApiClient`) y alta de solicitudes (`SolicitudesPagoController`).
- **Incompleto / Stubs**:
  - De 32 tablas en `poliza`, solo 7 tienen Controller. Tablas como `presupuestos`, `ejecucion_presupuestal`, `aprobaciones`, `flujos_aprobacion`, `niveles_aprobacion`, `anticipos`, `logs_integracion_qad` están vacías y sin lógica.
  - **Sin Spring Security**: `POLIZA-ELECTRONICA-BACKEND` no incluye `spring-boot-starter-security`; `SolicitudesPagoServiceImpl` asigna `solicitanteId = 1L` por defecto.
  - En `POLIZA-ELECTRONICA`, `ConsultasComponent` ejecuta `console.log(...)` y `UsuariosComponent` usa `localStorage`.

---

## 4. Origen de Centros de Costo, Unidades de Negocio y Responsables

- **Centros de Costo (`centros_costo` / `archivos/Cencos.csv`)**: 19 registros reales año 2026 (`9000`–`9079`), pero en BD tienen `empresa_id = NULL`, `responsable_id = NULL`, `codigo_qad = NULL` y `sincronizado_qad = 0`.
- **Unidades de Negocio (`empresas` / `archivos/Empresas.csv`)**: 23 empresas reales en CSV, pero en BD `DataSeederConfig.java` solo carga 3 empresas ficticias (`EMP01`, `EMP02`, `EMP03`).
- **Responsables / Aprobadores**: No existe catálogo estructurado; solo aparecen como texto legado en `cat_ruta.descripcion` (ej. `SCISNEROS-IOLANO`, `JSANCHEZ`).
- **QAD / OpenEdge**: No existe ninguna integración implementada; solo campos placeholder (`codigo_qad`, `logs_integracion_qad`).

---

## 5. Datos Reales vs. Datos Simulados

- **Reales**: `cat_situacion` (32), `cat_ruta` (57), `ruta_transicion` (1,123), `Cencos.csv` (19), `Congas.csv` (59), `Proyectos.csv` (55), `EquivAMEX.csv` (361), `Empresas.csv` (23) y CFDIs reales en `cfdi_validados`.
- **Simulados**: `DataSeederConfig.java` (`EMP01..03`, `SP-MX-23-0001..0003`), `UsuariosComponent` (`localStorage`), ruta hardcoded `RUTA1` en `SolicitudPago`, y usuario `admin.mock` en el backup SQL de `ms_flowNew`.
