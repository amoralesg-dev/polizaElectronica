-- =====================================================================================
-- ROLLBACK de V2026_11_17_01__registro_poliza_electronica.sql
-- ESTADO: PROPUESTA PARA REVISIÓN. NO EJECUTADO.
-- Elimina únicamente los objetos creados por el script de registro (filtrados por código).
-- Si ya existen asignaciones user_roles a roles POLIZA_* / WORKFLOW_ADMIN_TECNICO, también
-- se eliminan; revisarlas antes con la consulta del paso 0.
-- =====================================================================================

USE iam;

-- 0. Revisión previa (solo lectura)
SELECT u.username, r.code
FROM user_roles ur JOIN users u ON u.id = ur.user_id JOIN roles r ON r.id = ur.role_id
WHERE r.code LIKE 'POLIZA\_%' OR r.code = 'WORKFLOW_ADMIN_TECNICO';

START TRANSACTION;

SET @app_poliza   = (SELECT id FROM applications WHERE code = 'POLIZA_ELECTRONICA');
SET @app_workflow = (SELECT id FROM applications WHERE code = 'MS_WORKFLOW');

DELETE pm FROM permission_menu pm
JOIN menus m ON m.id = pm.menu_id
WHERE m.application_id IN (@app_poliza, @app_workflow);

DELETE FROM menus WHERE application_id IN (@app_poliza, @app_workflow) AND parent_id IS NOT NULL;
DELETE FROM menus WHERE application_id IN (@app_poliza, @app_workflow);

DELETE rp FROM role_permissions rp
JOIN permissions p ON p.id = rp.permission_id
WHERE p.application_id IN (@app_poliza, @app_workflow);

DELETE ur FROM user_roles ur
JOIN roles r ON r.id = ur.role_id
WHERE r.code IN ('POLIZA_SOLICITANTE','POLIZA_COMPRADOR','POLIZA_EVALUADOR','POLIZA_JEFE_CC',
                 'POLIZA_CONTRALORIA','POLIZA_DIRECCION','POLIZA_AUTORIZADOR_ESPECIAL','POLIZA_CXP',
                 'POLIZA_TESORERIA','POLIZA_AUDITOR','POLIZA_ADMIN_APP','WORKFLOW_ADMIN_TECNICO');

DELETE FROM roles
WHERE code IN ('POLIZA_SOLICITANTE','POLIZA_COMPRADOR','POLIZA_EVALUADOR','POLIZA_JEFE_CC',
               'POLIZA_CONTRALORIA','POLIZA_DIRECCION','POLIZA_AUTORIZADOR_ESPECIAL','POLIZA_CXP',
               'POLIZA_TESORERIA','POLIZA_AUDITOR','POLIZA_ADMIN_APP','WORKFLOW_ADMIN_TECNICO');

DELETE FROM permissions WHERE application_id IN (@app_poliza, @app_workflow);

DELETE u FROM oauth_client_redirect_uris u
JOIN oauth_clients c ON c.id = u.oauth_client_id
WHERE c.client_id IN ('poliza-electronica-client', 'poliza-electronica-service');

DELETE FROM oauth_clients WHERE client_id IN ('poliza-electronica-client', 'poliza-electronica-service');

DELETE FROM applications WHERE code IN ('POLIZA_ELECTRONICA', 'MS_WORKFLOW');

COMMIT;
