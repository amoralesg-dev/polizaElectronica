-- =====================================================================================
-- V2026_11_19_06__fix_iam_utf8mb4.sql
-- Corrección incremental e idempotente (utf8mb4) de nombres y descripciones con
-- doble codificación UTF-8 en iam.oauth_clients, iam.roles, iam.permissions y iam.menus.
-- No modifica IDs, códigos, scopes, secretos ni relaciones.
-- =====================================================================================

SET NAMES utf8mb4;
USE iam;

START TRANSACTION;

UPDATE oauth_clients SET client_name = 'Póliza Electrónica Client (SPA)' WHERE client_id = 'poliza-electronica-client';
UPDATE oauth_clients SET client_name = 'Póliza Electrónica Service (OAuth2 Client Credentials)' WHERE client_id = 'poliza-electronica-service';
UPDATE oauth_clients SET client_name = 'Póliza Electrónica IAM Reader (OAuth2 Client Credentials)' WHERE client_id = 'poliza-electronica-iam';

UPDATE roles SET name = 'Póliza - Solicitante' WHERE code = 'POLIZA_SOLICITANTE';
UPDATE roles SET name = 'Póliza - Comprador' WHERE code = 'POLIZA_COMPRADOR';
UPDATE roles SET name = 'Póliza - Evaluador técnico' WHERE code = 'POLIZA_EVALUADOR';
UPDATE roles SET name = 'Póliza - Jefe de Centro de Costos' WHERE code = 'POLIZA_JEFE_CC';
UPDATE roles SET name = 'Póliza - Contraloría' WHERE code = 'POLIZA_CONTRALORIA';
UPDATE roles SET name = 'Póliza - Dirección' WHERE code = 'POLIZA_DIRECCION';
UPDATE roles SET name = 'Póliza - Autorizador especial' WHERE code = 'POLIZA_AUTORIZADOR_ESPECIAL';
UPDATE roles SET name = 'Póliza - Cuentas por pagar' WHERE code = 'POLIZA_CXP';
UPDATE roles SET name = 'Póliza - Tesorería' WHERE code = 'POLIZA_TESORERIA';
UPDATE roles SET name = 'Póliza - Auditor' WHERE code = 'POLIZA_AUDITOR';
UPDATE roles SET name = 'Póliza - Administrador de aplicación' WHERE code = 'POLIZA_ADMIN_APP';
UPDATE roles SET name = 'Workflow - Administrador técnico' WHERE code = 'WORKFLOW_ADMIN_TECNICO';

UPDATE permissions SET description = 'Acceso a Póliza Electrónica' WHERE code = 'POLIZA_ACCESS';
UPDATE permissions SET description = 'Consultar bitácoras e historial (solo lectura)' WHERE code = 'POLIZA_AUDITORIA_VER';
UPDATE permissions SET description = 'Administrar catálogos funcionales' WHERE code = 'POLIZA_CATALOGOS_ADMIN';
UPDATE permissions SET description = 'Administrar parámetros de la aplicación' WHERE code = 'POLIZA_CONFIG_ADMIN';
UPDATE permissions SET description = 'Crear/editar requisición propia' WHERE code = 'POLIZA_EV_REQUISICION_CREAR';
UPDATE permissions SET description = 'Registrar justificación de excepción' WHERE code = 'POLIZA_EV_JUSTIFICACION_EXCEPCION';
UPDATE permissions SET description = 'Capturar evaluación técnica' WHERE code = 'POLIZA_EV_DATOS_TECNICOS_CAPTURAR';
UPDATE permissions SET description = 'Autorización especial (evaluación)' WHERE code = 'POLIZA_EV_AUT_ESPECIAL';
UPDATE permissions SET description = 'Autorización Jefe CC (evaluación)' WHERE code = 'POLIZA_EV_AUT_JEFE_CC';
UPDATE permissions SET description = 'Autorización Contraloría (evaluación)' WHERE code = 'POLIZA_EV_AUT_CONTRALORIA';
UPDATE permissions SET description = 'Autorización Dirección (evaluación)' WHERE code = 'POLIZA_EV_AUT_DIRECCION';
UPDATE permissions SET description = 'Descargar formato de justificación de proveedor' WHERE code = 'POLIZA_EV_PDF_DESCARGAR';
UPDATE permissions SET description = 'Consultar órdenes de compra' WHERE code = 'POLIZA_OC_VER';
UPDATE permissions SET description = 'Recibir formato de justificación' WHERE code = 'POLIZA_OC_RECIBIR_JUSTIFICACION';
UPDATE permissions SET description = 'Revisión comprador' WHERE code = 'POLIZA_RF_REVISION_COMPRADOR';
UPDATE permissions SET description = 'Rol especial: omite comparación vs OC (sensible)' WHERE code = 'POLIZA_RF_ROL_ESPECIAL';
UPDATE permissions SET description = 'Aprobación Jefe CC (registro factura)' WHERE code = 'POLIZA_RF_AUT_JEFE_CC';
UPDATE permissions SET description = 'Autorización especial (registro factura)' WHERE code = 'POLIZA_RF_AUT_ESPECIAL';
UPDATE permissions SET description = 'VoBo Contraloría' WHERE code = 'POLIZA_RF_VOBO_CONTRALORIA';
UPDATE permissions SET description = 'VoBo Dirección' WHERE code = 'POLIZA_RF_VOBO_DIRECCION';
UPDATE permissions SET description = 'Acceso a consola técnica de workflows' WHERE code = 'WORKFLOW_ACCESS';
UPDATE permissions SET description = 'Administración avanzada de SDK Demo App' WHERE code = 'SDK_DEMO_ADMIN';
UPDATE permissions SET description = 'Consultar catálogo de centros de costos' WHERE code = 'POLIZA_CATALOGO_VER';

UPDATE menus SET label = 'Analítica Pendientes' WHERE code = 'CXP_ANALITICA';

COMMIT;
