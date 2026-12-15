# Inventario de Catálogos Corporativos Existentes

**Fecha:** 2026-11-18  
**Proyectos auditados (solo lectura):** `employee-portal`, `ms-pagos`, `graphite_client_ms`, `ROC_PortalCxP`, `ms-poliza-electronica`, `ms-workflow`.

---

## 1. Resumen de Brechas vs. Capacidades Existentes

| Concepto | Estado en Proyectos Corporativos | Ubicación |
|---|---|---|
| **Usuarios, Roles, Permisos** | **Existe** en IAM centralizado (`employee-portal`) | `iam.users`, `iam.roles`, `iam.permissions` |
| **Unidades de Negocio (BU)** | **Existe** en IAM centralizado (`employee-portal`) | `iam.business_units`, `iam.user_business_unit`, `has_all_business_units` |
| **Catálogos de Proveedores y QAD** | **Existe** (archivos XML/planos) | `graphite_client_ms` (`suppliers`, `catalog_manager`, `CesarQadRules.java`) |
| **Centros de Costos** | **NO existe** en ninguno de los 4 repositorios corporativos | Pendiente de definición organizacional |
| **Responsables de CC** | **NO existe** en ninguno de los 4 repositorios corporativos | Pendiente de definición organizacional |
| **Partidas Presupuestales** | **NO existe** en ninguno de los 4 repositorios corporativos | Administrado actualmente en `rassini_poliza_db` |
| **Progress OpenEdge JDBC/API** | **NO existe** conexión directa | Integración QAD actual vía XML/archivos planos |

---

## 2. Modelo Entidad-Relación Corporativo (`iam` + `pagos_db`)

```mermaid
erDiagram
    USERS ||--o{ USER_ROLES : "tiene"
    ROLES ||--o{ USER_ROLES : "asignado"
    ROLES ||--o{ ROLE_PERMISSIONS : "contiene"
    PERMISSIONS ||--o{ ROLE_PERMISSIONS : "otorga"
    APPLICATIONS ||--o{ PERMISSIONS : "define"
    APPLICATIONS ||--o{ MENUS : "expone"
    APPLICATIONS ||--o{ OAUTH_CLIENTS : "registra"
    USERS ||--o{ USER_BUSINESS_UNIT : "accede"
    BUSINESS_UNITS ||--o{ USER_BUSINESS_UNIT : "agrupa"
    BUSINESS_UNITS ||--o{ BUSINESS_UNITS : "parent_id"
```

---

## 3. Claims JWT Reales Emitidos por `employee-portal`

Según `C:\workspace\employee-portal\src\main\java\com\rassini\employeeportal\oauth2\service\RassiniOAuth2TokenCustomizer.java`:

- `sub`: `username`
- `userId`: `Long` (`user.getId()`)
- `employeeId`: `String` (`String.valueOf(user.getId())`)
- `email`: `String`
- `roles`: `List<String>` (códigos de rol sin prefijo `ROLE_`)
- `permissions`: `List<String>` (códigos de permiso)
- `businessUnits`: `List<Map<String, Object>>` con `{"id": Long, "code": String, "name": String}`
- `hasAllBusinessUnits`: `Boolean`
- `bu`: `String` (códigos separados por coma, ej. `"0111,1850"`)

> **Nota:** `employee-portal` **no emite** claims de centros de costos (`costCenters` / `cost_centers`).

---

## 4. Recomendaciones de Reutilización (Sin Modificaciones)

1. **No duplicar** usuarios, roles, permisos ni unidades de negocio: consumirlos desde `iam` / JWT emitido por `employee-portal`.
2. **Centros de Costos y Responsables**: Al no existir en `employee-portal`, `ms-pagos` ni `graphite_client_ms`, su asignación explícita deberá resolverse en `rassini_poliza_db` una vez autorizada la definición de negocio.
3. **Catálogos CSV de `EntregaRaul`**: Los catálogos reales `Cencos.csv` (19 centros), `Congas.csv` (59 conceptos), `Proyectos.csv` (55 proyectos) y `Empresas.csv` (23 empresas) pueden evaluarse como insumos de referencia para carga inicial en sprints posteriores.
