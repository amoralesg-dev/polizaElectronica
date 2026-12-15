# Reglas de trabajo AGY — Póliza Electrónica · Plan acelerado

Trabaja con Java 21, Spring Boot, Angular y @rassini/rassini-ui; preservar el IAM y la compatibilidad con ms-pagos y Portal CxP. Mantener ms-workflow independiente y sin compartir tablas de dominio con Póliza. Usar Master Proveedores.pdf como fuente funcional y no inventar reglas, roles ni contratos externos. El extractor documental debe conservar controles de validación JSON, exactitud financiera e independencia de contexto por PDF.

No modificar DEV/QA/PROD, pipelines, ramas remotas, bases productivas, permisos ni MFA sin autorización expresa. IAM LOCAL admin mfa_enabled=0 durante pruebas, salvo autorización expresa de cambio. No usar Power Automate ni introducir servidores adicionales por defecto. No enviar PDFs reales a servicios externos sin autorización.

Cada entrega: compilación, pruebas ejecutadas, evidencia, diffs y bloqueos. No marcar Aceptado sin pruebas y conformidad. Priorizar el alcance asignado al desarrollador; no asumir que una fecha es autorización de despliegue.
