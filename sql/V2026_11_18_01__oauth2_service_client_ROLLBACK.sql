-- =====================================================================================
-- ROLLBACK de V2026_11_18_01__oauth2_service_client.sql
-- ESTADO: PROPUESTA PARA REVISIÓN. NO EJECUTADO.
-- =====================================================================================

USE iam;

START TRANSACTION;

DELETE FROM oauth_clients WHERE client_id = 'poliza-electronica-service';

COMMIT;
