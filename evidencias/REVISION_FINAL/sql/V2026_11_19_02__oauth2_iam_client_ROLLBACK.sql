USE iam;
START TRANSACTION;
DELETE FROM oauth_clients WHERE client_id = 'poliza-electronica-iam';
COMMIT;
