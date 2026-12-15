# Sprint 2 — Comparativo de Escenarios y Recomendación (`GO / NO-GO`)

**Fecha:** 2026-11-30  
**Plan vigente:** 10 Sprints (`2026-11-16` a `2027-03-31`).

---

## 1. Comparativo de Escenarios

| Criterio | ESCENARIO A — Mantener Cronograma Actual (10 Sprints) | ESCENARIO B — Adelantar UI Angular al Sprint 2 (sin M365) |
| :--- | :--- | :--- |
| **Alcance en Sprint 2** | Cerrar `S02-01`..`S02-06` (ya completos) + validar `S02-07`/`S02-08` y pruebas manuales IAM LOCAL. | Todo lo del Escenario A **+** Bloque 1 (`@rassini/rassini-ui` v0.0.16, campana y `/mis-tareas` en `employee-portal-ui`, `evaluacion/:id` en `poliza-electronica`, enriquecer `WorkflowNotificationDTO`). M365 queda fuera. |
| **Horas adicionales en Sprint 2** | **`0 h`** | **`+36 h`** (~4.5 días hábiles adicionales) |
| **Capacidad disponible en Sprint 2** | `-5 h` (85 h planeadas / 80 h capacidad) | `-41 h` sin refuerzo (requiere extender fechas de S02 o asignar Dev 2) |
| **Impacto en fechas del plan de 10 sprints** | **Ninguno.** Sprint 3 inicia en fecha (`S03-05` integración Póliza ↔ `ms-workflow`). | **Alto si no hay Dev 2:** desplaza el inicio de Sprint 3 en ~1 semana y presiona la fecha final (`2027-03-31`). **Bajo si se asigna Dev 2** exclusivamente a UI en paralelo. |
| **Riesgos principales** | Bajo: la UI corporativa se entrega hasta Sprint 6 (alineada con `S06-03`/`S06-04`). | Medio-Alto: modificar `@rassini/rassini-ui` impacta `employee-portal-ui` y `portal-cxp`; requiere coordinación de menú en IAM y regresión visual antes de cerrar S02. |
| **Valor temprano para el negocio** | Se prioriza primero la integración real de Póliza Electrónica (S03–S05). | Visibilidad inmediata de tareas/notificaciones en el Portal desde el inicio de S03. |

---

## 2. Evaluación Separada de Correo Microsoft 365

- **Recomendación para M365 en Sprint 2:** **`NO-GO`**.
- **Justificación:** Requiere `~32 h`, depende de aprobaciones externas de infraestructura/seguridad (App Registration en Azure AD, permiso `Mail.Send`, buzón remitente corporativo) y no está contemplado en el plan de 10 sprints. Incluirlo en Sprint 2 comprometería directamente la ruta crítica del proyecto.

---

## 3. Recomendación Ejecutiva Final

- **Recomendación Principal (`Escenario A`):** **`GO` — Cerrar Sprint 2 sin ampliar alcance**, ejecutar la validación manual local contra IAM (`IAM-01`..`IAM-03`), proteger el inicio en tiempo del **Sprint 3** (`S03-05`), e incorporar formalmente el **Bloque 1 (Campana + Mis tareas en Portal, `36 h`)** como ajuste controlado en **Sprint 6** (donde ya existen `S06-03`, `S06-04` y `S06-11` y participan ambos desarrolladores).
- **Condición para optar por `Escenario B`:** **`NO-GO` con la capacidad actual de 1 desarrollador.** Solo sería **`GO CONDICIONADO`** si se autoriza explícitamente:
  1. Asignar a **Desarrollador 2** en paralelo para el Bloque 1 (`36 h`) o extender formalmente la fecha de cierre de Sprint 2 en `+5 días hábiles`, y
  2. Mantener **Microsoft 365** en una fase independiente posterior.
