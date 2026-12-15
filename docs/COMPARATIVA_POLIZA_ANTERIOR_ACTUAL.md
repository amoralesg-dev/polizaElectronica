# Comparativa: Desarrollo Anterior (`EntregaRaul`) vs. Implementación Actual

**Fecha:** 2026-11-18  
**Alcance:** Comparativa de arquitectura, seguridad, flujo BPMN y datos entre `C:\workspace\EntregaRaul` y la implementación vigente (`ms-poliza-electronica`, `ms-workflow`, `poliza-electronica`).

---

## Matriz Comparativa

| Funcionalidad | Implementación Anterior (`EntregaRaul`) | Implementación Actual (Sprint 01) | Información Reutilizable | Estado | Sprint | Observaciones |
|---|---|---|---|---|---|---|
| **Autenticación y SSO** | `app-flow` recibe `?token=` por URL (HS384); `POLIZA-ELECTRONICA-BACKEND` sin Spring Security | OAuth2/OIDC + PKCE con `employee-portal`, JWT RS256 + JWKS y validación `issuer`/`audience` | Ninguna (superada por estándar corporativo) | **Completado** | Sprint 1 | Cumple estándar `ROC_PortalCxP` / `employee-portal` |
| **Motor BPMN (Flowable)** | `ms_flowNew` inicia instancia pero `transicionar()` solo actualiza MySQL sin `TaskService.complete` | `ms-workflow` ejecuta Flowable 7.2.0 real (`EVALUACION_PROVEEDORES.bpmn20.xml`) como autoridad de transiciones | Catálogo de situaciones/rutas (`cat_situacion`, `cat_ruta`) como referencia | **Completado (base)** | Sprint 1 | Desacoplamiento avanzado continúa en Sprint 2 |
| **Autorización y Segregación (SoD)** | Sin validación de permisos por etapa; `BandejaComponent` lista todo | `@PreAuthorize` en endpoints, validación de propietario/CC, bloqueo de autoaprobación | Ninguna | **Completado** | Sprint 1 | Pendiente definición formal de asignaciones CC/BU |
| **Centros de Costos y Unidades de Negocio** | `centros_costo` con `empresa_id = NULL`, `responsable_id = NULL`; `empresas` con 3 registros mock | `businessUnits` en IAM; `centroCostoClave` en `RequisicionEvaluacion` | `Cencos.csv` (19 CC reales) y `Empresas.csv` (23 empresas) | **Parcial (bloqueado por negocio)** | Sprint 1 / 2 | Ningún proyecto corporativo tiene tabla de CC aún |
| **Evaluación de Proveedores** | No implementada en `EntregaRaul` | Flujo completo de requisición, cotizaciones, matriz y formato PDF | N/A | **Base Sprint 1** | Sprint 1–3 | UI y reglas completas en Sprints 2–3 |
| **Validación CFDI (CloudCore)** | Implementada en `FacturaXmlServiceImpl` -> `CloudCoreApiClient` | Diferida a sprints posteriores | Cliente `CloudCoreApiClient` y parseo XML sin XXE | **Reutilizable** | Sprint 3+ | No pertenece al Sprint 1 |
| **Prorrateo, Anticipos y Presupuestos** | Tablas vacías en `poliza` (`presupuestos`, `anticipos`, etc.) sin lógica | `PartidaPresupuestal` base para evaluación | Esquema conceptual de tablas | **Diferido** | Sprint 3+ | Fuera de alcance Sprint 1 |
| **Extracción Documental IA** | No implementada | Contrato DTO/Schema v1.5 listo; OpenAI remoto desactivado | N/A | **Diferido a Copilot Studio** | Sprint 4 | Decisión corporativa: Microsoft Copilot Studio |
