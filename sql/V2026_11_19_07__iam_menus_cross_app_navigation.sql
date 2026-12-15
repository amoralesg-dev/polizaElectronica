-- =====================================================================================
-- V2026_11_19_07__iam_menus_cross_app_navigation.sql
-- Habilita navegación corporativa entre aplicaciones hacia los 7 módulos administrativos
-- de IAM sin modificar código fuente.
-- Parametrizar @PORTAL_BASE_URL según ambiente (LOCAL, DEV, QA, PROD).
-- =====================================================================================

SET NAMES utf8mb4;
USE iam;

-- LOCAL: http://localhost:4205/employee-portal
-- DEV/QA/PROD: ajustar @PORTAL_BASE_URL a la URL pública del Portal de Empleados
SET @PORTAL_BASE_URL = 'http://localhost:4205/employee-portal';

START TRANSACTION;

UPDATE menus
SET target_type = 'EXTERNO',
    auth_type = 'OIDC',
    external_url = CONCAT(@PORTAL_BASE_URL, route)
WHERE code IN (
    'USERS',
    'ROLES',
    'PERMISSIONS',
    'MENUS',
    'APPLICATIONS',
    'IAM_BUSINESS_UNITS',
    'IAM_OAUTH2_CLIENTS'
)
  AND route IS NOT NULL;

COMMIT;
