-- =====================================================================================
-- V2026_11_19_01__iam_catalogo_centros_costo.sql
-- Registro de permisos y menú dinámico para Catálogos > Centros de costos en IAM local.
-- =====================================================================================

USE iam;

START TRANSACTION;

SET @app_poliza = (SELECT id FROM applications WHERE code = 'POLIZA_ELECTRONICA');
SET @role_admin_app = (SELECT id FROM roles WHERE code = 'POLIZA_ADMIN_APP');

INSERT INTO permissions (code, description, application_id)
SELECT 'POLIZA_CATALOGO_VER', 'Consultar catálogo de centros de costos', @app_poliza
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE code = 'POLIZA_CATALOGO_VER');

INSERT INTO permissions (code, description, application_id)
SELECT 'POLIZA_CATALOGOS_ADMIN', 'Administrar catálogo de centros de costos y responsables PE2026', @app_poliza
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM permissions WHERE code = 'POLIZA_CATALOGOS_ADMIN');

SET @perm_ver = (SELECT id FROM permissions WHERE code = 'POLIZA_CATALOGO_VER');
SET @perm_admin = (SELECT id FROM permissions WHERE code = 'POLIZA_CATALOGOS_ADMIN');

INSERT INTO role_permissions (role_id, permission_id)
SELECT @role_admin_app, @perm_ver
FROM DUAL WHERE @role_admin_app IS NOT NULL AND @perm_ver IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM role_permissions WHERE role_id = @role_admin_app AND permission_id = @perm_ver);

INSERT INTO role_permissions (role_id, permission_id)
SELECT @role_admin_app, @perm_admin
FROM DUAL WHERE @role_admin_app IS NOT NULL AND @perm_admin IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM role_permissions WHERE role_id = @role_admin_app AND permission_id = @perm_admin);

SET @menu_root = (SELECT id FROM menus WHERE code = 'POLIZA_ROOT');

INSERT INTO menus (code, label, route, icon, parent_id, order_index, application_id, target_type, external_url, open_in_new_tab, app_type, auth_type)
SELECT 'POLIZA_CAT_CENTROS_COSTO', 'Centros de costos', '/catalogos/centros-costo', 'pi pi-sitemap', @menu_root, 6, @app_poliza, 'EXTERNO', 'http://localhost:4206/catalogos/centros-costo', 0, 'INTERNA', 'OIDC'
FROM DUAL WHERE @app_poliza IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM menus WHERE code = 'POLIZA_CAT_CENTROS_COSTO');

SET @menu_cc = (SELECT id FROM menus WHERE code = 'POLIZA_CAT_CENTROS_COSTO');

INSERT INTO permission_menu (permission_id, menu_id)
SELECT @perm_ver, @menu_cc
FROM DUAL WHERE @perm_ver IS NOT NULL AND @menu_cc IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM permission_menu WHERE permission_id = @perm_ver AND menu_id = @menu_cc);

COMMIT;
