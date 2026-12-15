$ErrorActionPreference = "Stop"

$polizaDbUser = if ($env:POLIZA_DB_USER) { $env:POLIZA_DB_USER } else { "poliza_app" }
$polizaDbPass = if ($env:POLIZA_DB_PASSWORD) { $env:POLIZA_DB_PASSWORD } else { "PolizaLocal2026!" }
$workflowDbUser = if ($env:WORKFLOW_DB_USER) { $env:WORKFLOW_DB_USER } else { "workflow_app" }
$workflowDbPass = if ($env:WORKFLOW_DB_PASSWORD) { $env:WORKFLOW_DB_PASSWORD } else { "WorkflowLocal2026!" }

Write-Host "Iniciando employee-portal-ui (puerto 4205, configuracion development/local)..."
Start-Process -FilePath "cmd.exe" -ArgumentList "/c", "cd /d C:\workspace\employee-portal-ui && npm.cmd run start:dev -- --port 4205 --proxy-config C:\workspace\polizaElectronica\scripts\employee-portal-proxy.conf.json" -WindowStyle Minimized

Write-Host "Iniciando ms-workflow (puerto 8085)..."
Start-Process -FilePath "cmd.exe" -ArgumentList "/c", "set SPRING_PROFILES_ACTIVE=local&& set DB_USER=$workflowDbUser&& set DB_PASSWORD=$workflowDbPass&& cd /d C:\workspace\ms-workflow && C:\workspace\ms-pagos\mvnw.cmd spring-boot:run" -WindowStyle Minimized

Write-Host "Iniciando ms-poliza-electronica (puerto 8084)..."
Start-Process -FilePath "cmd.exe" -ArgumentList "/c", "set SPRING_PROFILES_ACTIVE=local&& set DB_USER=$polizaDbUser&& set DB_PASSWORD=$polizaDbPass&& cd /d C:\workspace\ms-poliza-electronica && C:\workspace\ms-pagos\mvnw.cmd spring-boot:run" -WindowStyle Minimized

Write-Host "Iniciando poliza-electronica Angular (puerto 4206)..."
Start-Process -FilePath "cmd.exe" -ArgumentList "/c", "cd /d C:\workspace\poliza-electronica && npm.cmd run start:local" -WindowStyle Minimized

Write-Host "Servicios lanzados. Usa 04-status-local-env.ps1 para verificar salud."
