# Checklist Maestro de Aceptación — Sprint 01 (40 Criterios)

**Fecha:** 18-nov-2026  
**Estado general:** **PENDIENTE DE REMEDIACIÓN / BLOQUEADO POR DEPENDENCIAS EXTERNAS** *(Sprint 1 NO cerrado; Sprint 2 NO iniciado)*.

## Resumen de Cumplimiento (40 Criterios)
- **Aprobado con evidencia:** **29 / 40** (**72.5%**)
- **Parcial / Pendiente:** **7 / 40** (`A07`, `B08`, `C09`, `E01`, `E02`, `E03`, `E06`)
- **Bloqueado por dependencias externas (IAM / Negocio / Sprint 4):** **4 / 40** (`A08` Client Credentials en IAM, `B07` aislamiento S2S completo, `D07` aislamiento de registros por CC/BU, `E05` repositorios Git locales por inicializar)

---

## A. Infraestructura y Arquitectura (8 criterios)
| ID | Criterio | Estado | Evidencia |
|---|---|---|---|
| A01 | Bases de datos independientes (`rassini_poliza_db`, `rassini_workflow_db`) | **Aprobado con evidencia** | MySQL `8.0.45` (`rasinniDB`) |
| A02 | Usuarios MySQL independientes (`poliza_app`, `workflow_app`) | **Aprobado con evidencia** | `SHOW GRANTS` en `rasinniDB` |
| A03 | Migraciones Flyway exitosas (`V1` en Póliza; `V1`+`V2` en Workflow) | **Aprobado con evidencia** | `flyway_schema_history` (`success=1`) |
| A04 | Arranque independiente y separación arquitectónica | **Aprobado con evidencia** | Puertos `8084` y `8085`, cero dependencias cruzadas |
| A05 | Actuator Health validado en ambos servicios | **Aprobado con evidencia** | `/actuator/health` -> `HTTP 200` |
| A06 | Swagger y OpenAPI validados en ambos servicios | **Aprobado con evidencia** | `/swagger-ui/index.html` -> `HTTP 200` |
| A07 | Métricas Prometheus y dashboards Grafana | **Parcial** | `/actuator/prometheus` `HTTP 200`; falta importación en Grafana |
| A08 | Comunicación segura S2S e idempotencia | **Bloqueado** | `X-Service-Api-Key` transitorio; falta cliente `client_credentials` en IAM |

## B. Integración Corporativa (8 criterios)
| ID | Criterio | Estado | Evidencia |
|---|---|---|---|
| B01 | Registro en IAM (`POLIZA_ELECTRONICA`, `MS_WORKFLOW`, `poliza-electronica-client`) | **Aprobado con evidencia** | [iam_poliza_evidencia.txt](file:///C:/workspace/polizaElectronica/evidencias/iam_poliza_evidencia.txt) |
| B02 | Roles y permisos corporativos (`12` roles, `39` `POLIZA_*`, `4` `WORKFLOW_*`) | **Aprobado con evidencia** | [MATRIZ_ROLES_PERMISOS_POLIZA.md](file:///C:/workspace/polizaElectronica/docs/MATRIZ_ROLES_PERMISOS_POLIZA.md) |
| B03 | Login corporativo OAuth2/OIDC con PKCE | **Aprobado con evidencia** | Logs `employee-portal` (`/oauth2/authorize`, `/oauth2/token`) |
| B04 | Menús dinámicos por permisos | **Aprobado con evidencia** | [iam_poliza_menus.txt](file:///C:/workspace/polizaElectronica/evidencias/iam_poliza_menus.txt) |
| B05 | Single Sign-On | **Aprobado con evidencia** | Navegación `4205` -> `4206` con `test_demo` |
| B06 | Identidad real del usuario | **Aprobado con evidencia** | `AuthenticationService` en `BandejaWorkflowComponent` |
| B07 | Permisos funcionales y separación humana/técnica | **Aprobado con evidencia** | `@PreAuthorize` + `WorkflowSecurityIntegrationTest` |
| B08 | Restricciones por BU y Centro de Costos | **Bloqueado** | `iam` no administra centros de costos; pendiente definición de negocio |

## C. Frontend y Estándares Visuales (10 criterios)
| ID | Criterio | Estado | Evidencia |
|---|---|---|---|
| C01 | Logo corporativo | **Aprobado con evidencia** | `RassiniShell` |
| C02 | Sidebar corporativo | **Aprobado con evidencia** | `RassiniShell` + `NavigationService` |
| C03 | Topbar corporativo | **Aprobado con evidencia** | `RassiniShell` |
| C04 | Dashboard | **Aprobado con evidencia** | `DashboardComponent` |
| C05 | Bandeja de tareas | **Aprobado con evidencia** | `BandejaWorkflowComponent` |
| C06 | Evaluación de proveedores (estructura) | **Aprobado con evidencia** | `EvaluacionWizardComponent` |
| C07 | Presupuesto y catálogos | **Aprobado con evidencia** | `PresupuestoCatalogosComponent` |
| C08 | Eliminación de identidades simuladas | **Aprobado con evidencia** | Eliminados `AuthSessionController`, `AuthTokenService`, `ROLE_SOLICITANTE` |
| C09 | Alineación Copilot Studio (sin OpenAI activo) | **Parcial** | Simulación aislada; integración real corresponde a Sprint 4 |
| C10 | Navegación, i18n y subcontextos IIS | **Aprobado con evidencia** | `@ngx-translate/core`, `web.config`, `ng build` OK |

## D. Seguridad (8 criterios)
| ID | Criterio | Estado | Evidencia |
|---|---|---|---|
| D01 | Logout correcto | **Aprobado con evidencia** | `LogoutComponent` + `<rui-session-closed>` |
| D02 | Protección Atrás y BFCache | **Aprobado con evidencia** | `SessionBootstrapService` (`@rassini/rassini-ui`) |
| D03 | Protección Adelante | **Aprobado con evidencia** | `rassiniAuthGuard` |
| D04 | Acceso directo sin autenticación (`401` / redirección SSO) | **Aprobado con evidencia** | `rassiniAuthGuard` + `PolizaSecurityIntegrationTest` |
| D05 | Cambio de usuario y restauración de sesión | **Aprobado con evidencia** | `polizaPermissionGuard` con `restoreSession()` |
| D06 | Expiración y renovación de tokens | **Aprobado con evidencia** | `PolizaSecurityIntegrationTest.tokenExpirado_debeRetornar401` |
| D07 | Rechazo de operaciones no autorizadas (`403`) | **Aprobado con evidencia** | `polizaPermissionGuard` + `@PreAuthorize` + `PolizaSecurityIntegrationTest` |
| D08 | Validación criptográfica JWT RS256 + JWKS + issuer | **Aprobado con evidencia** | `PolizaSecurityIntegrationTest` (9/9 con servidor JWKS real) |

## E. Cierre Técnico (6 criterios)
| ID | Criterio | Estado | Evidencia |
|---|---|---|---|
| E01 | Pruebas automatizadas completas (`10` Póliza + `5` Workflow + `2` Frontend) | **Aprobado con evidencia** | `17/17` pruebas en verde |
| E02 | Revisión de consola, logs y trazabilidad | **Aprobado con evidencia** | `CorrelationIdFilter`, `GlobalExceptionHandler` |
| E03 | Scripts reproducibles y artefactos (`ng build` + `mvn`) | **Aprobado con evidencia** | `polizaElectronica/scripts/01..04*.ps1` |
| E04 | Documentación y matrices actualizadas | **Aprobado con evidencia** | `polizaElectronica/docs/` |
| E05 | Git status sin cambios en proyectos corporativos | **Parcial** | Proyectos corporativos intactos; repos nuevos sin `.git` local |
| E06 | Aceptación formal del Sprint 1 | **Pendiente** | Requiere aprobación del responsable del proyecto |
