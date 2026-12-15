# Guía de Prueba Integral en Navegador (LOCAL) — Suplencias por Vacaciones

> **Estado:** Preparada y lista para ejecución manual en LOCAL. **No** se declara ejecutada en vivo.

## 1. Servicios LOCAL requeridos
1. `rasinniDB` (MySQL `8.0.45`, puerto `3306`) — activo con menús `38, 39, 40` registrados.
2. `employee-portal` (IAM, puerto `8083`).
3. `ms-workflow` (Flowable 7.2.0, puerto `8085`, con migraciones `V6` y `V7`).
4. `employee-portal-ui` (Angular, puerto `4205`, `npm.cmd start`).

## 2. Escenario de Vacaciones (Aprobadores Ordinarios sin `WORKFLOW_ADMIN`)
- **Titular (Usuario A):** `s2_autorizador_cc` (`S2Autorizador#2026!`)
- **Sustituto (Usuario B):** segundo aprobador con permiso `POLIZA_EV_AUT_JEFE_CC` y `WORKFLOW_TAREA_COMPLETAR` (o `s2_contraloria` si la prueba usa un proceso con su permiso).

### Pasos
1. Ingresar a `http://localhost:4205` con `s2_autorizador_cc`.
2. Verificar en el menú lateral la sección **Workflows → Mis suplencias** (`/workflows/mis-suplencias`) y **Workflows → Mis aprobaciones** (`/workflows/mis-aprobaciones`) sin requerir `WORKFLOW_ADMIN`.
3. En **Mis suplencias**, clic en **Nueva suplencia**: capturar usuario sustituto, rango vigente (`startsAt` actual, `endsAt` +4 horas), aplicación `POLIZA_ELECTRONICA`, motivo *"Vacaciones"*, y guardar → verificar estado `ACTIVE`.
4. Desde Postman (`DEMO_SOLICITUD_DOS_PASOS`), iniciar una instancia con `s2_solicitante` incluyendo `"variables": { "nominalApprover": "s2_autorizador_cc" }` y completar `ut_demo_captura` (`COMPLETE`).
5. Iniciar sesión en `http://localhost:4205` con el usuario sustituto → abrir **Workflows → Mis aprobaciones** → pestaña **Pendientes**: verificar la tarea con etiqueta **`Sustituto de s2_autorizador_cc`**.
6. Ejecutar `APPROVE` con el token del sustituto → verificar estado `COMPLETED`, auditoría con titular `s2_autorizador_cc` y ejecutor = sustituto.
7. Volver a **Mis suplencias** con `s2_autorizador_cc` y cancelar la suplencia (`CANCELLED`); iniciar una segunda instancia y confirmar que ya **no** se redirige al sustituto.
