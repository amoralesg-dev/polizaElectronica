-- =====================================================================================
-- V2026_11_19_04__fix_iam_oauth2_menu_and_utf8.sql
-- Migración correctiva idempotente (utf8mb4):
-- 1. Corrige parent_id (menú IAM) y auth_type='NONE' para IAM_OAUTH2_CLIENTS.
-- 2. Asigna OAUTH2_CLIENT_VIEW y OAUTH2_CLIENT_ADMIN al rol IAM_ADMIN.
-- 3. Normaliza codificación UTF-8 en POLIZA_ELECTRONICA y MS_WORKFLOW.
-- =====================================================================================

SET NAMES utf8mb4;
USE iam;

START TRANSACTION;

SET @menu_iam = (SELECT id FROM menus WHERE code = 'IAM' AND parent_id IS NULL LIMIT 1);
SET @role_iam_admin = (SELECT id FROM roles WHERE code = 'IAM_ADMIN' LIMIT 1);
SET @perm_view = (SELECT id FROM permissions WHERE code = 'OAUTH2_CLIENT_VIEW' LIMIT 1);
SET @perm_admin = (SELECT id FROM permissions WHERE code = 'OAUTH2_CLIENT_ADMIN' LIMIT 1);

UPDATE menus
SET parent_id = @menu_iam,
    auth_type = 'NONE'
WHERE code = 'IAM_OAUTH2_CLIENTS' AND @menu_iam IS NOT NULL;

INSERT INTO role_permissions (role_id, permission_id)
SELECT @role_iam_admin, @perm_view
FROM DUAL
WHERE @role_iam_admin IS NOT NULL AND @perm_view IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM role_permissions WHERE role_id = @role_iam_admin AND permission_id = @perm_view
  );

INSERT INTO role_permissions (role_id, permission_id)
SELECT @role_iam_admin, @perm_admin
FROM DUAL
WHERE @role_iam_admin IS NOT NULL AND @perm_admin IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM role_permissions WHERE role_id = @role_iam_admin AND permission_id = @perm_admin
  );

UPDATE applications
SET name = 'Póliza Electrónica',
    description = 'Sistema de Póliza Electrónica y Evaluación de Proveedores'
WHERE code = 'POLIZA_ELECTRONICA';

UPDATE applications
SET name = 'Plataforma Corporativa de Workflows',
    description = 'Motor corporativo BPMN 2.0 (Flowable)'
WHERE code = 'MS_WORKFLOW';

COMMIT;
