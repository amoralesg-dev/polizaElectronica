# Recomendaciones Arquitectónicas de Catálogos — Póliza Electrónica

1. **Mantener a IAM (`employee-portal`) como única fuente de verdad de identidad**:
   - Descartar completamente la tabla `usuarios`, el mock `localStorage` (`usuarios.ts`) y los roles hardcodeados (`usuario-form.ts`) de `EntregaRaul`.
2. **Mantener a `ms-workflow` libre de catálogos comerciales**:
   - No migrar `cat_ruta`, `cat_situacion`, `conceptos_gasto`, `proyectos` ni `empresas` hacia `ms-workflow`. Las reglas de aprobación se modelan en BPMN 2.0 y los permisos en IAM.
3. **Evitar duplicar datos maestros del ERP / `ms-pagos`**:
   - Reutilizar `ms-pagos` (`/api/suppliers`) para Proveedores, Bancos y Cuentas Bancarias; descartar las tablas vacías `bancos`, `beneficiarios` y `cuentas_bancarias` de `EntregaRaul`.
   - Validar con el área de ERP (QAD) la fuente maestra oficial para `Empresas` (23 registros en CSV), `Centros de Costos` (ya reconciliado en `ms-poliza-electronica`), `Conceptos de Gasto` (59) y `Proyectos` (55) antes de crear sincronizaciones o CRUDs locales.
4. **Parametrizar en `ms-poliza-electronica` los catálogos propios del dominio de Póliza**:
   - Prioridad Alta: `Tipos de Solicitud` (reemplazar hardcodeo en frontend), `Conceptos de Gasto`, `Proyectos`, `Partidas Presupuestales` y `Motivos de Rechazo/Devolución`.
   - Prioridad Media/Baja: `Equivalencias AMEX`, `Tipos de Contrato`, `Tipos/Estados de Anticipo` y `Tipos de Recibo` (solo conforme los requieran los módulos de Sprints posteriores).
5. **Seguridad de acceso**:
   - Confirmar que ningún proveedor externo tenga acceso a Póliza Electrónica; toda consulta de proveedores es interna para usuarios corporativos autenticados vía IAM.
