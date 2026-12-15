SET NAMES utf8mb4;
USE iam;

START TRANSACTION;

UPDATE menus
SET target_type = 'INTERNO',
    auth_type = 'NONE',
    external_url = NULL
WHERE code IN (
    'USERS',
    'ROLES',
    'PERMISSIONS',
    'MENUS',
    'APPLICATIONS',
    'IAM_BUSINESS_UNITS',
    'IAM_OAUTH2_CLIENTS'
);

COMMIT;
