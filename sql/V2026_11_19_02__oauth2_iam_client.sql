-- =====================================================================================
-- V2026_11_19_02__oauth2_iam_client.sql
-- Registro del cliente confidencial OAuth2 Client Credentials poliza-electronica-iam
-- exclusivo para consulta de usuarios activos (scope: users.read).
-- =====================================================================================

USE iam;

START TRANSACTION;

SET @app_poliza = (SELECT id FROM applications WHERE code = 'POLIZA_ELECTRONICA');

UPDATE oauth_clients SET scopes = 'workflow.invoke' WHERE client_id = 'poliza-electronica-service';

INSERT INTO oauth_clients (
    client_id,
    client_secret,
    client_name,
    application_id,
    client_authentication_methods,
    authorization_grant_types,
    scopes,
    require_proof_key,
    require_authorization_consent,
    access_token_time_to_live_seconds,
    refresh_token_time_to_live_seconds,
    reuse_refresh_tokens,
    enabled
)
SELECT
    'poliza-electronica-iam',
    '<HASH_BCRYPT_GENERADO_FUERA_DE_GIT>',
    'Póliza Electrónica IAM Reader (OAuth2 Client Credentials)',
    @app_poliza,
    'client_secret_basic',
    'client_credentials',
    'users.read',
    0,
    0,
    900,
    3600,
    0,
    1
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM oauth_clients WHERE client_id = 'poliza-electronica-iam'
);

COMMIT;
