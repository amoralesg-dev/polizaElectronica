SET NAMES utf8mb4;
USE iam;

CREATE TABLE IF NOT EXISTS oauth_scopes (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255) NULL,
    enabled TINYINT(1) NOT NULL DEFAULT 1,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO oauth_scopes (code, description, enabled)
SELECT v.code, v.description, 1
FROM (
    SELECT 'openid' AS code, 'Identidad OIDC estándar' AS description UNION ALL
    SELECT 'profile', 'Perfil de usuario OIDC' UNION ALL
    SELECT 'email', 'Correo electrónico OIDC' UNION ALL
    SELECT 'roles', 'Roles corporativos en token' UNION ALL
    SELECT 'permissions', 'Permisos funcionales en token' UNION ALL
    SELECT 'business_units', 'Unidades de negocio en token' UNION ALL
    SELECT 'workflow.invoke', 'Invocación S2S a ms-workflow' UNION ALL
    SELECT 'users.read', 'Consulta S2S de usuarios activos en IAM'
) v
WHERE NOT EXISTS (SELECT 1 FROM oauth_scopes s WHERE s.code = v.code);
