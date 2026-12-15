-- =====================================================================================
-- V2026_11_18_01__oauth2_service_client.sql
-- Registro del cliente confidencial OAuth2 Client Credentials para comunicación S2S
-- entre ms-poliza-electronica y ms-workflow.
-- ESTADO: PROPUESTA PARA REVISIÓN. NO EJECUTADO.
-- =====================================================================================

USE iam;

START TRANSACTION;

SET @app_poliza = (SELECT id FROM applications WHERE code = 'POLIZA_ELECTRONICA');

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
    'poliza-electronica-service',
    '{bcrypt}<HASH_SECRETO_GENERADO_FUERA_DE_GIT>',
    'Póliza Electrónica Service (OAuth2 Client Credentials)',
    @app_poliza,
    'client_secret_basic',
    'client_credentials',
    'workflow.invoke',
    0,
    0,
    900,
    0,
    0,
    1
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1 FROM oauth_clients WHERE client_id = 'poliza-electronica-service'
);

COMMIT;
