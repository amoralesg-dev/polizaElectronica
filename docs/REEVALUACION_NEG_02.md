# Reevaluación de `NEG-02` — Validación Fiscal CFDI

## 1. Diagnóstico de `NEG-02` tras auditar el código de Raúl

- **¿Está `NEG-02` resuelta?** **NO.** Aunque existe integración técnica básica con CloudCore y parseo DOM seguro, **no** se ha verificado qué valida CloudCore ante el SAT ni se tienen definidas las políticas internas de Rassini.

| Dimensión | Estado | Detalle |
|---|---|---|
| **Ya resuelto técnicamente** | Parcial | Parseo XML seguro (XXE + BOM), extracción de nodos CFDI y cliente HTTP a CloudCore (`FacturaXmlServiceImpl`, `CloudCoreApiClient`). |
| **Requiere actualización técnica / normativa (TI, no preguntar a negocio)** | Pendiente TI | Validar contrato real de CloudCore (XSD CFDI 4.0, sello, estatus SAT Vigente/Cancelado, EFOS 69-B), validar `UUID` único, `Version = 4.0`, coherencia `PPD`/`99` y agregar pruebas automatizadas. |
| **Requiere confirmación real de Fiscal / Contabilidad (Política interna Rassini)** | Pendiente Negocio | Catálogo de `UsoCFDI` aceptados por tipo de gasto, tolerancia de tipo de cambio en facturas en moneda extranjera, tratamiento de complementos de pago pendientes (¿bloquea carga de nuevas facturas?) y aceptación de facturas de ejercicios anteriores / plazo máximo de antigüedad. |

---

## 2. Nueva Redacción Propuesta de `NEG-02` (Limitada a Decisiones Empresariales)

> **NEG-02 (Revisada — Política Fiscal Interna de Recepción de Facturas):**
> Considerando que las validaciones fiscales obligatorias del SAT (CFDI 4.0, vigencia, sello y lista 69-B) se resolverán técnicamente vía CloudCore y `ms-poliza-electronica`, confirmar con **Gerencia Fiscal y Contabilidad**:
> 1. ¿Qué claves de **UsoCFDI** y **Método/Forma de Pago** se aceptan por tipo de gasto/operación?
> 2. ¿Cuál es la **tolerancia de tipo de cambio** permitida para facturas en USD/EUR frente al DOF o tipo de cambio pactado en la OC?
> 3. ¿La falta de **Complementos de Pago** de facturas previas bloquea automáticamente la carga de nuevas facturas del mismo proveedor?
> 4. ¿Cuál es el **plazo máximo de antigüedad** (o cierre de mes/ejercicio) permitido para aceptar una factura emitida?
