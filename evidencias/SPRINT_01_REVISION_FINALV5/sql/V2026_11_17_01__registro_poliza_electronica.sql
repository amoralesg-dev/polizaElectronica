-- =====================================================================================
-- V2026_11_17_01__registro_poliza_electronica.sql
-- Registro de la aplicación POLIZA_ELECTRONICA (y la consola técnica MS_WORKFLOW)
-- en la base de datos central IAM del Portal de Empleados.
--
-- ESTADO: PROPUESTA PARA REVISIÓN. NO EJECUTADO.
-- Motor: MySQL 8.x. Esquema: iam.
-- Modelo seguido: applications / oauth_clients / oauth_client_redirect_uris /
--   permissions / roles / role_permissions / menus / permission_menu
--   (ver employee-portal/SDK_DEMO_PROVISIONING_PLAN.md §9.1 y migrate_cxp_users.sql).
--
-- IDEMPOTENCIA: cada INSERT usa WHERE NOT EXISTS (o INSERT IGNORE en tablas puente
-- con PK compuesta). Se puede ejecutar varias veces sin duplicar ni sobrescribir.
-- NO asigna usuarios a roles (lo hace el administrador desde el Portal de Empleados).
-- NO asigna permisos de aprobación a roles administrativos ni técnicos.
-- =====================================================================================

USE iam;

START TRANSACTION;

-- -------------------------------------------------------------------------------------
-- 1. Aplicaciones
-- -------------------------------------------------------------------------------------
INSERT INTO applications (code, name, description, active, is_internal)
SELECT 'POLIZA_ELECTRONICA', 'Póliza Electrónica',
       'Evaluación de proveedores, OC, carga y registro de facturas', 1, 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM applications WHERE code = 'POLIZA_ELECTRONICA');

INSERT INTO applications (code, name, description, active, is_internal)
SELECT 'MS_WORKFLOW', 'Plataforma Corporativa de Workflows',
       'Consola técnica de administración del motor de workflows (sin funciones de negocio)', 1, 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM applications WHERE code = 'MS_WORKFLOW');

SET @app_poliza   = (SELECT id FROM applications WHERE code = 'POLIZA_ELECTRONICA');
SET @app_workflow = (SELECT id FROM applications WHERE code = 'MS_WORKFLOW');

-- -------------------------------------------------------------------------------------
-- 2. Cliente OIDC público (SPA + PKCE), igual que ms-pagos-client / sdk-demo-client
-- -------------------------------------------------------------------------------------
INSERT INTO oauth_clients (
    client_id, client_secret, client_name, application_id,
    client_authentication_methods, authorization_grant_types, scopes,
    require_proof_key, require_authorization_consent,
    access_token_time_to_live_seconds, refresh_token_time_to_live_seconds,
    reuse_refresh_tokens, enabled)
SELECT 'poliza-electronica-client', NULL, 'Póliza Electrónica Client (SPA)', @app_poliza,
       'none', 'authorization_code,refresh_token',
       'openid,profile,email,roles,permissions,business_units',
       1, 0, 3600, 86400, 0, 1
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM oauth_clients WHERE client_id = 'poliza-electronica-client');

SET @client_poliza = (SELECT id FROM oauth_clients WHERE client_id = 'poliza-electronica-client');

-- URIs: CONFIRMAR los hosts y el puerto local antes de ejecutar.
INSERT INTO oauth_client_redirect_uris (oauth_client_id, uri, uri_type)
SELECT @client_poliza, v.uri, v.uri_type
FROM (
    SELECT 'http://localhost:4206/callback' AS uri, 'REDIRECT' AS uri_type
    UNION ALL SELECT 'https://rss-cxp-dev.rassini.com/poliza-electronica/callback', 'REDIRECT'
    UNION ALL SELECT 'https://rss-cxp.rassini.com/poliza-electronica/callback', 'REDIRECT'
    UNION ALL SELECT 'http://localhost:4206/logout', 'POST_LOGOUT'
    UNION ALL SELECT 'https://rss-cxp-dev.rassini.com/poliza-electronica/logout', 'POST_LOGOUT'
    UNION ALL SELECT 'https://rss-cxp.rassini.com/poliza-electronica/logout', 'POST_LOGOUT'
) v
WHERE NOT EXISTS (
    SELECT 1 FROM oauth_client_redirect_uris r
    WHERE r.oauth_client_id = @client_poliza AND r.uri = v.uri AND r.uri_type = v.uri_type);

-- -------------------------------------------------------------------------------------
-- 2b. (OPCIONAL, COMENTADO) Cliente técnico confidencial para identidad de servicio.
--     PENDIENTE DE VERIFICAR: formato de client_secret según el PasswordEncoder del AS
--     y comportamiento de RassiniOAuth2TokenCustomizer con client_credentials.
-- -------------------------------------------------------------------------------------
-- INSERT INTO oauth_clients (client_id, client_secret, client_name, application_id,
--     client_authentication_methods, authorization_grant_types, scopes,
--     require_proof_key, require_authorization_consent,
--     access_token_time_to_live_seconds, refresh_token_time_to_live_seconds,
--     reuse_refresh_tokens, enabled)
-- SELECT 'poliza-electronica-service', '<SECRETO_CODIFICADO_FUERA_DEL_REPOSITORIO>',
--        'Póliza Electrónica Service (M2M)', @app_poliza,
--        'client_secret_basic', 'client_credentials', 'workflow.invoke',
--        0, 0, 900, 0, 0, 1
-- FROM DUAL
-- WHERE NOT EXISTS (SELECT 1 FROM oauth_clients WHERE client_id = 'poliza-electronica-service');

-- -------------------------------------------------------------------------------------
-- 3. Permisos (permissions.code es único global; todos llevan prefijo de aplicación)
-- -------------------------------------------------------------------------------------
INSERT INTO permissions (code, description, application_id)
SELECT v.code, v.description, @app_poliza
FROM (
              SELECT 'POLIZA_ACCESS' AS code, 'Acceso a Póliza Electrónica' AS description
    UNION ALL SELECT 'POLIZA_DASHBOARD_VER', 'Ver tablero'
    UNION ALL SELECT 'POLIZA_BANDEJA_VER', 'Ver bandeja de tareas propias'
    UNION ALL SELECT 'POLIZA_REPORTES_VER', 'Ver reportes'
    UNION ALL SELECT 'POLIZA_AUDITORIA_VER', 'Consultar bitácoras e historial (solo lectura)'
    UNION ALL SELECT 'POLIZA_CATALOGOS_ADMIN', 'Administrar catálogos funcionales'
    UNION ALL SELECT 'POLIZA_CONFIG_ADMIN', 'Administrar parámetros de la aplicación'
    -- Proceso 1: Evaluación de proveedores
    UNION ALL SELECT 'POLIZA_EV_REQUISICION_CREAR', 'Crear/editar requisición propia'
    UNION ALL SELECT 'POLIZA_EV_REQUISICION_VER_PROPIAS', 'Ver requisiciones propias'
    UNION ALL SELECT 'POLIZA_EV_REQUISICION_VER_CC', 'Ver requisiciones de CC a cargo'
    UNION ALL SELECT 'POLIZA_EV_REQUISICION_VER_TODAS', 'Ver todas las requisiciones'
    UNION ALL SELECT 'POLIZA_EV_PROVEEDORES_IDENTIFICAR', 'Identificar proveedores y solicitar cotizaciones'
    UNION ALL SELECT 'POLIZA_EV_COTIZACION_CARGAR', 'Cargar cotizaciones'
    UNION ALL SELECT 'POLIZA_EV_JUSTIFICACION_EXCEPCION', 'Registrar justificación de excepción'
    UNION ALL SELECT 'POLIZA_EV_DATOS_TECNICOS_CAPTURAR', 'Capturar evaluación técnica'
    UNION ALL SELECT 'POLIZA_EV_PARTIDA_SELECCIONAR', 'Seleccionar partida presupuestal'
    UNION ALL SELECT 'POLIZA_EV_PARTIDA_CREAR', 'Crear partida presupuestal (ruta contrato)'
    UNION ALL SELECT 'POLIZA_EV_AUT_ESPECIAL', 'Autorización especial (evaluación)'
    UNION ALL SELECT 'POLIZA_EV_AUT_JEFE_CC', 'Autorización Jefe CC (evaluación)'
    UNION ALL SELECT 'POLIZA_EV_AUT_CONTRALORIA', 'Autorización Contraloría (evaluación)'
    UNION ALL SELECT 'POLIZA_EV_AUT_DIRECCION', 'Autorización Dirección (evaluación)'
    UNION ALL SELECT 'POLIZA_EV_PDF_DESCARGAR', 'Descargar formato de justificación de proveedor'
    -- Proceso 2: Generación de OC
    UNION ALL SELECT 'POLIZA_OC_VER', 'Consultar órdenes de compra'
    UNION ALL SELECT 'POLIZA_OC_RECIBIR_JUSTIFICACION', 'Recibir formato de justificación'
    UNION ALL SELECT 'POLIZA_OC_ALTA_PROVEEDOR_SOLICITAR', 'Solicitar alta de proveedor en Graphite'
    UNION ALL SELECT 'POLIZA_OC_GENERAR', 'Generar OC y notificar'
    -- Proceso 3: Carga de factura (lado interno)
    UNION ALL SELECT 'POLIZA_CF_VER', 'Consultar facturas cargadas'
    UNION ALL SELECT 'POLIZA_CF_GESTIONAR', 'Atender excepciones de carga de factura'
    -- Proceso 4: Registro de factura
    UNION ALL SELECT 'POLIZA_RF_VER', 'Consultar registros de factura'
    UNION ALL SELECT 'POLIZA_RF_REVISION_COMPRADOR', 'Revisión comprador'
    UNION ALL SELECT 'POLIZA_RF_REGISTRAR_SOLICITUD', 'Registrar solicitud y comparar factura vs OC'
    UNION ALL SELECT 'POLIZA_RF_ROL_ESPECIAL', 'Rol especial: omite comparación vs OC (sensible)'
    UNION ALL SELECT 'POLIZA_RF_PARTIDA_SELECCIONAR', 'Seleccionar/crear partida presupuestada'
    UNION ALL SELECT 'POLIZA_RF_AUT_JEFE_CC', 'Aprobación Jefe CC (registro factura)'
    UNION ALL SELECT 'POLIZA_RF_AUT_ESPECIAL', 'Autorización especial (registro factura)'
    UNION ALL SELECT 'POLIZA_RF_VOBO_CONTRALORIA', 'VoBo Contraloría'
    UNION ALL SELECT 'POLIZA_RF_VOBO_DIRECCION', 'VoBo Dirección'
    UNION ALL SELECT 'POLIZA_RF_REGISTRO_QAD', 'Registro QAD (Qxtend)'
    UNION ALL SELECT 'POLIZA_RF_EXPORTAR_PAGOS', 'Exportar registros a Portal CxP'
) v
WHERE NOT EXISTS (SELECT 1 FROM permissions p WHERE p.code = v.code);

INSERT INTO permissions (code, description, application_id)
SELECT v.code, v.description, @app_workflow
FROM (
              SELECT 'WORKFLOW_ACCESS' AS code, 'Acceso a consola técnica de workflows' AS description
    UNION ALL SELECT 'WORKFLOW_MONITOREO_VER', 'Ver definiciones, instancias e incidentes'
    UNION ALL SELECT 'WORKFLOW_DEFINICIONES_ADMIN', 'Desplegar/versionar definiciones BPMN'
    UNION ALL SELECT 'WORKFLOW_INSTANCIAS_ADMIN', 'Suspender/reactivar/reintentar (no completa tareas)'
) v
WHERE NOT EXISTS (SELECT 1 FROM permissions p WHERE p.code = v.code);

-- Control: abortar lógicamente si algún código ya existía ligado a OTRA aplicación.
-- (Debe devolver 0 filas; si devuelve filas, hacer ROLLBACK y revisar.)
SELECT p.code, a.code AS app_actual
FROM permissions p JOIN applications a ON a.id = p.application_id
WHERE (p.code LIKE 'POLIZA\_%' AND a.code <> 'POLIZA_ELECTRONICA')
   OR (p.code LIKE 'WORKFLOW\_%' AND a.code <> 'MS_WORKFLOW');

-- -------------------------------------------------------------------------------------
-- 4. Roles (globales en iam; prefijo de app; sin 'ROLE_')
-- -------------------------------------------------------------------------------------
INSERT INTO roles (code, name, description)
SELECT v.code, v.name, v.description
FROM (
              SELECT 'POLIZA_SOLICITANTE' AS code, 'Póliza - Solicitante' AS name, 'Crea requisiciones y evalúa cotizaciones' AS description
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'Póliza - Comprador', 'Genera OC y revisa facturas'
    UNION ALL SELECT 'POLIZA_EVALUADOR', 'Póliza - Evaluador técnico', 'Captura evaluación técnica de proveedores'
    UNION ALL SELECT 'POLIZA_JEFE_CC', 'Póliza - Jefe de Centro de Costos', 'Aprueba en su centro de costos'
    UNION ALL SELECT 'POLIZA_CONTRALORIA', 'Póliza - Contraloría', 'Autoriza / VoBo Contraloría'
    UNION ALL SELECT 'POLIZA_DIRECCION', 'Póliza - Dirección', 'Autoriza / VoBo Dirección'
    UNION ALL SELECT 'POLIZA_AUTORIZADOR_ESPECIAL', 'Póliza - Autorizador especial', 'Autoriza excesos o ausencia de presupuesto'
    UNION ALL SELECT 'POLIZA_CXP', 'Póliza - Cuentas por pagar', 'Registro de factura, QAD y exportación a pagos'
    UNION ALL SELECT 'POLIZA_TESORERIA', 'Póliza - Tesorería', 'Consulta de facturas y registros'
    UNION ALL SELECT 'POLIZA_AUDITOR', 'Póliza - Auditor', 'Consulta y auditoría (solo lectura)'
    UNION ALL SELECT 'POLIZA_ADMIN_APP', 'Póliza - Administrador de aplicación', 'Catálogos y configuración; sin aprobaciones'
    UNION ALL SELECT 'WORKFLOW_ADMIN_TECNICO', 'Workflow - Administrador técnico', 'Operación del motor; sin aprobaciones de negocio'
) v
WHERE NOT EXISTS (SELECT 1 FROM roles r WHERE r.code = v.code);

-- -------------------------------------------------------------------------------------
-- 5. Rol -> permisos (matriz docs/MATRIZ_ROLES_PERMISOS_POLIZA.md §4)
-- -------------------------------------------------------------------------------------
INSERT IGNORE INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM (
    -- Transversales
              SELECT 'POLIZA_SOLICITANTE' AS role_code, 'POLIZA_ACCESS' AS perm_code
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_ACCESS'
    UNION ALL SELECT 'POLIZA_EVALUADOR', 'POLIZA_ACCESS'
    UNION ALL SELECT 'POLIZA_JEFE_CC', 'POLIZA_ACCESS'
    UNION ALL SELECT 'POLIZA_CONTRALORIA', 'POLIZA_ACCESS'
    UNION ALL SELECT 'POLIZA_DIRECCION', 'POLIZA_ACCESS'
    UNION ALL SELECT 'POLIZA_AUTORIZADOR_ESPECIAL', 'POLIZA_ACCESS'
    UNION ALL SELECT 'POLIZA_CXP', 'POLIZA_ACCESS'
    UNION ALL SELECT 'POLIZA_TESORERIA', 'POLIZA_ACCESS'
    UNION ALL SELECT 'POLIZA_AUDITOR', 'POLIZA_ACCESS'
    UNION ALL SELECT 'POLIZA_ADMIN_APP', 'POLIZA_ACCESS'
    UNION ALL SELECT 'POLIZA_SOLICITANTE', 'POLIZA_DASHBOARD_VER'
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_DASHBOARD_VER'
    UNION ALL SELECT 'POLIZA_EVALUADOR', 'POLIZA_DASHBOARD_VER'
    UNION ALL SELECT 'POLIZA_JEFE_CC', 'POLIZA_DASHBOARD_VER'
    UNION ALL SELECT 'POLIZA_CONTRALORIA', 'POLIZA_DASHBOARD_VER'
    UNION ALL SELECT 'POLIZA_DIRECCION', 'POLIZA_DASHBOARD_VER'
    UNION ALL SELECT 'POLIZA_AUTORIZADOR_ESPECIAL', 'POLIZA_DASHBOARD_VER'
    UNION ALL SELECT 'POLIZA_CXP', 'POLIZA_DASHBOARD_VER'
    UNION ALL SELECT 'POLIZA_TESORERIA', 'POLIZA_DASHBOARD_VER'
    UNION ALL SELECT 'POLIZA_AUDITOR', 'POLIZA_DASHBOARD_VER'
    UNION ALL SELECT 'POLIZA_ADMIN_APP', 'POLIZA_DASHBOARD_VER'
    UNION ALL SELECT 'POLIZA_SOLICITANTE', 'POLIZA_BANDEJA_VER'
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_BANDEJA_VER'
    UNION ALL SELECT 'POLIZA_EVALUADOR', 'POLIZA_BANDEJA_VER'
    UNION ALL SELECT 'POLIZA_JEFE_CC', 'POLIZA_BANDEJA_VER'
    UNION ALL SELECT 'POLIZA_CONTRALORIA', 'POLIZA_BANDEJA_VER'
    UNION ALL SELECT 'POLIZA_DIRECCION', 'POLIZA_BANDEJA_VER'
    UNION ALL SELECT 'POLIZA_AUTORIZADOR_ESPECIAL', 'POLIZA_BANDEJA_VER'
    UNION ALL SELECT 'POLIZA_CXP', 'POLIZA_BANDEJA_VER'
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_REPORTES_VER'
    UNION ALL SELECT 'POLIZA_JEFE_CC', 'POLIZA_REPORTES_VER'
    UNION ALL SELECT 'POLIZA_CONTRALORIA', 'POLIZA_REPORTES_VER'
    UNION ALL SELECT 'POLIZA_DIRECCION', 'POLIZA_REPORTES_VER'
    UNION ALL SELECT 'POLIZA_CXP', 'POLIZA_REPORTES_VER'
    UNION ALL SELECT 'POLIZA_TESORERIA', 'POLIZA_REPORTES_VER'
    UNION ALL SELECT 'POLIZA_AUDITOR', 'POLIZA_REPORTES_VER'
    UNION ALL SELECT 'POLIZA_ADMIN_APP', 'POLIZA_REPORTES_VER'
    UNION ALL SELECT 'POLIZA_CONTRALORIA', 'POLIZA_AUDITORIA_VER'
    UNION ALL SELECT 'POLIZA_AUDITOR', 'POLIZA_AUDITORIA_VER'
    UNION ALL SELECT 'POLIZA_ADMIN_APP', 'POLIZA_CATALOGOS_ADMIN'
    UNION ALL SELECT 'POLIZA_ADMIN_APP', 'POLIZA_CONFIG_ADMIN'
    -- Proceso 1
    UNION ALL SELECT 'POLIZA_SOLICITANTE', 'POLIZA_EV_REQUISICION_CREAR'
    UNION ALL SELECT 'POLIZA_SOLICITANTE', 'POLIZA_EV_REQUISICION_VER_PROPIAS'
    UNION ALL SELECT 'POLIZA_EVALUADOR', 'POLIZA_EV_REQUISICION_VER_PROPIAS'
    UNION ALL SELECT 'POLIZA_JEFE_CC', 'POLIZA_EV_REQUISICION_VER_CC'
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_EV_REQUISICION_VER_TODAS'
    UNION ALL SELECT 'POLIZA_CONTRALORIA', 'POLIZA_EV_REQUISICION_VER_TODAS'
    UNION ALL SELECT 'POLIZA_DIRECCION', 'POLIZA_EV_REQUISICION_VER_TODAS'
    UNION ALL SELECT 'POLIZA_AUTORIZADOR_ESPECIAL', 'POLIZA_EV_REQUISICION_VER_TODAS'
    UNION ALL SELECT 'POLIZA_AUDITOR', 'POLIZA_EV_REQUISICION_VER_TODAS'
    UNION ALL SELECT 'POLIZA_SOLICITANTE', 'POLIZA_EV_PROVEEDORES_IDENTIFICAR'
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_EV_PROVEEDORES_IDENTIFICAR'
    UNION ALL SELECT 'POLIZA_SOLICITANTE', 'POLIZA_EV_COTIZACION_CARGAR'
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_EV_COTIZACION_CARGAR'
    UNION ALL SELECT 'POLIZA_SOLICITANTE', 'POLIZA_EV_JUSTIFICACION_EXCEPCION'
    UNION ALL SELECT 'POLIZA_SOLICITANTE', 'POLIZA_EV_DATOS_TECNICOS_CAPTURAR'
    UNION ALL SELECT 'POLIZA_EVALUADOR', 'POLIZA_EV_DATOS_TECNICOS_CAPTURAR'
    UNION ALL SELECT 'POLIZA_SOLICITANTE', 'POLIZA_EV_PARTIDA_SELECCIONAR'
    UNION ALL SELECT 'POLIZA_SOLICITANTE', 'POLIZA_EV_PARTIDA_CREAR'
    UNION ALL SELECT 'POLIZA_AUTORIZADOR_ESPECIAL', 'POLIZA_EV_AUT_ESPECIAL'
    UNION ALL SELECT 'POLIZA_JEFE_CC', 'POLIZA_EV_AUT_JEFE_CC'
    UNION ALL SELECT 'POLIZA_CONTRALORIA', 'POLIZA_EV_AUT_CONTRALORIA'
    UNION ALL SELECT 'POLIZA_DIRECCION', 'POLIZA_EV_AUT_DIRECCION'
    UNION ALL SELECT 'POLIZA_SOLICITANTE', 'POLIZA_EV_PDF_DESCARGAR'
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_EV_PDF_DESCARGAR'
    UNION ALL SELECT 'POLIZA_JEFE_CC', 'POLIZA_EV_PDF_DESCARGAR'
    UNION ALL SELECT 'POLIZA_CONTRALORIA', 'POLIZA_EV_PDF_DESCARGAR'
    UNION ALL SELECT 'POLIZA_DIRECCION', 'POLIZA_EV_PDF_DESCARGAR'
    UNION ALL SELECT 'POLIZA_AUTORIZADOR_ESPECIAL', 'POLIZA_EV_PDF_DESCARGAR'
    UNION ALL SELECT 'POLIZA_AUDITOR', 'POLIZA_EV_PDF_DESCARGAR'
    -- Proceso 2
    UNION ALL SELECT 'POLIZA_SOLICITANTE', 'POLIZA_OC_VER'
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_OC_VER'
    UNION ALL SELECT 'POLIZA_JEFE_CC', 'POLIZA_OC_VER'
    UNION ALL SELECT 'POLIZA_CONTRALORIA', 'POLIZA_OC_VER'
    UNION ALL SELECT 'POLIZA_CXP', 'POLIZA_OC_VER'
    UNION ALL SELECT 'POLIZA_AUDITOR', 'POLIZA_OC_VER'
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_OC_RECIBIR_JUSTIFICACION'
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_OC_ALTA_PROVEEDOR_SOLICITAR'
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_OC_GENERAR'
    -- Proceso 3
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_CF_VER'
    UNION ALL SELECT 'POLIZA_CONTRALORIA', 'POLIZA_CF_VER'
    UNION ALL SELECT 'POLIZA_CXP', 'POLIZA_CF_VER'
    UNION ALL SELECT 'POLIZA_TESORERIA', 'POLIZA_CF_VER'
    UNION ALL SELECT 'POLIZA_AUDITOR', 'POLIZA_CF_VER'
    UNION ALL SELECT 'POLIZA_CXP', 'POLIZA_CF_GESTIONAR'
    -- Proceso 4 (POLIZA_RF_ROL_ESPECIAL se deja sin asignar intencionalmente)
    UNION ALL SELECT 'POLIZA_SOLICITANTE', 'POLIZA_RF_VER'
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_RF_VER'
    UNION ALL SELECT 'POLIZA_JEFE_CC', 'POLIZA_RF_VER'
    UNION ALL SELECT 'POLIZA_CONTRALORIA', 'POLIZA_RF_VER'
    UNION ALL SELECT 'POLIZA_DIRECCION', 'POLIZA_RF_VER'
    UNION ALL SELECT 'POLIZA_AUTORIZADOR_ESPECIAL', 'POLIZA_RF_VER'
    UNION ALL SELECT 'POLIZA_CXP', 'POLIZA_RF_VER'
    UNION ALL SELECT 'POLIZA_TESORERIA', 'POLIZA_RF_VER'
    UNION ALL SELECT 'POLIZA_AUDITOR', 'POLIZA_RF_VER'
    UNION ALL SELECT 'POLIZA_COMPRADOR', 'POLIZA_RF_REVISION_COMPRADOR'
    UNION ALL SELECT 'POLIZA_CXP', 'POLIZA_RF_REGISTRAR_SOLICITUD'
    UNION ALL SELECT 'POLIZA_CXP', 'POLIZA_RF_PARTIDA_SELECCIONAR'
    UNION ALL SELECT 'POLIZA_JEFE_CC', 'POLIZA_RF_AUT_JEFE_CC'
    UNION ALL SELECT 'POLIZA_AUTORIZADOR_ESPECIAL', 'POLIZA_RF_AUT_ESPECIAL'
    UNION ALL SELECT 'POLIZA_CONTRALORIA', 'POLIZA_RF_VOBO_CONTRALORIA'
    UNION ALL SELECT 'POLIZA_DIRECCION', 'POLIZA_RF_VOBO_DIRECCION'
    UNION ALL SELECT 'POLIZA_CXP', 'POLIZA_RF_REGISTRO_QAD'
    UNION ALL SELECT 'POLIZA_CXP', 'POLIZA_RF_EXPORTAR_PAGOS'
    -- Administración técnica de workflows (sin permisos POLIZA_*)
    UNION ALL SELECT 'WORKFLOW_ADMIN_TECNICO', 'WORKFLOW_ACCESS'
    UNION ALL SELECT 'WORKFLOW_ADMIN_TECNICO', 'WORKFLOW_MONITOREO_VER'
    UNION ALL SELECT 'WORKFLOW_ADMIN_TECNICO', 'WORKFLOW_DEFINICIONES_ADMIN'
    UNION ALL SELECT 'WORKFLOW_ADMIN_TECNICO', 'WORKFLOW_INSTANCIAS_ADMIN'
) m
JOIN roles r       ON r.code = m.role_code
JOIN permissions p ON p.code = m.perm_code;

-- -------------------------------------------------------------------------------------
-- 6. Menús de Póliza (sprint actual: evaluación de proveedores)
-- -------------------------------------------------------------------------------------
INSERT INTO menus (code, label, route, icon, order_index, target_type, open_in_new_tab, app_type, auth_type, application_id, parent_id)
SELECT 'POLIZA_ROOT', 'Póliza Electrónica', '/dashboard', 'pi pi-file-check', 20, 'INTERNO', 0, 'INTERNA', 'OIDC', @app_poliza, NULL
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM menus WHERE code = 'POLIZA_ROOT');

SET @menu_poliza_root = (SELECT id FROM menus WHERE code = 'POLIZA_ROOT');

INSERT INTO menus (code, label, route, icon, order_index, target_type, open_in_new_tab, app_type, auth_type, application_id, parent_id)
SELECT v.code, v.label, v.route, v.icon, v.ord, 'INTERNO', 0, 'INTERNA', 'OIDC', @app_poliza, @menu_poliza_root
FROM (
              SELECT 'POLIZA_DASHBOARD' AS code, 'Tablero' AS label, '/dashboard' AS route, 'pi pi-home' AS icon, 1 AS ord
    UNION ALL SELECT 'POLIZA_BANDEJA', 'Bandeja de tareas', '/bandeja', 'pi pi-inbox', 2
    UNION ALL SELECT 'POLIZA_EVALUACION', 'Evaluación de proveedores', '/evaluacion', 'pi pi-users', 3
    UNION ALL SELECT 'POLIZA_PRESUPUESTO', 'Presupuesto y catálogos', '/presupuesto', 'pi pi-wallet', 4
    UNION ALL SELECT 'POLIZA_AUDITORIA', 'Auditoría', '/auditoria', 'pi pi-history', 5
) v
WHERE NOT EXISTS (SELECT 1 FROM menus m WHERE m.code = v.code);

INSERT IGNORE INTO permission_menu (permission_id, menu_id)
SELECT p.id, m.id
FROM (
              SELECT 'POLIZA_ACCESS' AS perm_code, 'POLIZA_ROOT' AS menu_code
    UNION ALL SELECT 'POLIZA_DASHBOARD_VER', 'POLIZA_DASHBOARD'
    UNION ALL SELECT 'POLIZA_BANDEJA_VER', 'POLIZA_BANDEJA'
    UNION ALL SELECT 'POLIZA_EV_REQUISICION_CREAR', 'POLIZA_EVALUACION'
    UNION ALL SELECT 'POLIZA_EV_REQUISICION_VER_PROPIAS', 'POLIZA_EVALUACION'
    UNION ALL SELECT 'POLIZA_EV_REQUISICION_VER_CC', 'POLIZA_EVALUACION'
    UNION ALL SELECT 'POLIZA_EV_REQUISICION_VER_TODAS', 'POLIZA_EVALUACION'
    UNION ALL SELECT 'POLIZA_EV_PARTIDA_SELECCIONAR', 'POLIZA_PRESUPUESTO'
    UNION ALL SELECT 'POLIZA_CATALOGOS_ADMIN', 'POLIZA_PRESUPUESTO'
    UNION ALL SELECT 'POLIZA_AUDITORIA_VER', 'POLIZA_AUDITORIA'
) x
JOIN permissions p ON p.code = x.perm_code
JOIN menus m       ON m.code = x.menu_code;

-- -------------------------------------------------------------------------------------
-- 7. Verificación (solo lectura)
-- -------------------------------------------------------------------------------------
SELECT a.code AS app, COUNT(p.id) AS permisos
FROM applications a LEFT JOIN permissions p ON p.application_id = a.id
WHERE a.code IN ('POLIZA_ELECTRONICA', 'MS_WORKFLOW') GROUP BY a.code;

-- Debe devolver 0 filas: ningún rol administrativo/técnico con permisos de aprobación.
SELECT r.code, p.code
FROM roles r
JOIN role_permissions rp ON rp.role_id = r.id
JOIN permissions p ON p.id = rp.permission_id
WHERE r.code IN ('POLIZA_ADMIN_APP', 'WORKFLOW_ADMIN_TECNICO', 'ADMIN', 'IAM_ADMIN')
  AND (p.code LIKE '%\_AUT\_%' OR p.code LIKE '%\_VOBO\_%');

COMMIT;

-- -------------------------------------------------------------------------------------
-- ANEXO (NO EJECUTAR). Plantilla para que el administrador asigne usuarios desde
-- el Portal de Empleados o por script revisado aparte:
--   INSERT IGNORE INTO user_roles (user_id, role_id)
--   SELECT u.id, r.id FROM users u JOIN roles r ON r.code = 'POLIZA_SOLICITANTE'
--   WHERE u.username = '<usuario>';
-- -------------------------------------------------------------------------------------
