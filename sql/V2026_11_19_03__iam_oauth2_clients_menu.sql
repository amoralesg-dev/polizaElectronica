-- =====================================================================================
-- V2026_11_19_03__iam_oauth2_clients_menu.sql
-- Tabla de auditoría oauth_client_audit, permisos OAUTH2_CLIENT_VIEW / OAUTH2_CLIENT_ADMIN
-- y menú dinámico IAM > Clientes OAuth2 en IAM local.
-- =====================================================================================

USE iam;

CREATE TABLE IF NOT EXISTS oauth_client_audit (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    oauth_client_id BIGINT NOT NULL,
    client_id VARCHAR(100) NOT NULL,
    action VARCHAR(50) NOT NULL,
    detail VARCHAR(255) NULL,
    actor_username VARCHAR(100) NOT NULL,
    created_at DATETIME NOT NULL
);

START TRANSACTION;

SET @app_iam = (SELECT id FROM applications WHERE code = 'EMPLOYEE_PORTAL' LIMIT 1);
SET @role_admin = (SELECT id FROM roles WHERE code IN ('IAM_ADMIN', 'ADMIN') LIMIT 1);

INSERT INTO permissions (code, description, application_id)
SELECT 'OAUTH2_CLIENT_VIEW', 'Consultar clientes OAuth2', @app_iam
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE code = 'OAUTH2_CLIENT_VIEW');

INSERT INTO permissions (code, description, application_id)
SELECT 'OAUTH2_CLIENT_ADMIN', 'Administrar clientes OAuth2 y rotar secretos', @app_iam
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE code = 'OAUTH2_CLIENT_ADMIN');

SET @perm_view = (SELECT id FROM permissions WHERE code = 'OAUTH2_CLIENT_VIEW');
SET @perm_admin = (SELECT id FROM permissions WHERE code = 'OAUTH2_CLIENT_ADMIN');

INSERT INTO role_permissions (role_id, permission_id)
SELECT @role_admin, @perm_view
FROM DUAL WHERE @role_admin IS NOT NULL AND @perm_view IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM role_permissions WHERE role_id = @role_admin AND permission_id = @perm_view);

INSERT INTO role_permissions (role_id, permission_id)
SELECT @role_admin, @perm_admin
FROM DUAL WHERE @role_admin IS NOT NULL AND @perm_admin IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM role_permissions WHERE role_id = @role_admin AND permission_id = @perm_admin);

SET @menu_iam_root = (SELECT id FROM menus WHERE parent_id IS NULL AND application_id = @app_iam ORDER BY order_index LIMIT 1);

INSERT INTO menus (code, label, route, icon, parent_id, order_index, application_id, target_type, external_url, open_in_new_tab, app_type, auth_type)
SELECT 'IAM_OAUTH2_CLIENTS', 'Clientes OAuth2', '/oauth-clients', 'pi pi-key', @menu_iam_root, 50, @app_iam, 'INTERNO', 'http://localhost:4205/employee-portal/oauth-clients', 0, 'INTERNA', 'NONE'
FROM DUAL WHERE @app_iam IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM menus WHERE code = 'IAM_OAUTH2_CLIENTS');

SET @menu_oauth = (SELECT id FROM menus WHERE code = 'IAM_OAUTH2_CLIENTS');

INSERT INTO permission_menu (permission_id, menu_id)
SELECT @perm_view, @menu_oauth
FROM DUAL WHERE @perm_view IS NOT NULL AND @menu_oauth IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM permission_menu WHERE permission_id = @perm_view AND menu_id = @menu_oauth);

COMMIT;
