param(
    [string]$ContainerName = "rasinniDB",
    [string]$RootPassword = $env:MYSQL_ROOT_PASSWORD,
    [string]$PolizaPassword = $(if ($env:POLIZA_DB_PASSWORD) { $env:POLIZA_DB_PASSWORD } else { "PolizaLocal2026!" }),
    [string]$WorkflowPassword = $(if ($env:WORKFLOW_DB_PASSWORD) { $env:WORKFLOW_DB_PASSWORD } else { "WorkflowLocal2026!" })
)

if (-not $RootPassword) {
    Write-Error "Define MYSQL_ROOT_PASSWORD antes de ejecutar este script."
    exit 1
}

$sql = @"
CREATE DATABASE IF NOT EXISTS rassini_poliza_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS rassini_workflow_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'poliza_app'@'%' IDENTIFIED BY '$PolizaPassword';
CREATE USER IF NOT EXISTS 'poliza_app'@'localhost' IDENTIFIED BY '$PolizaPassword';
GRANT ALL PRIVILEGES ON rassini_poliza_db.* TO 'poliza_app'@'%';
GRANT ALL PRIVILEGES ON rassini_poliza_db.* TO 'poliza_app'@'localhost';
CREATE USER IF NOT EXISTS 'workflow_app'@'%' IDENTIFIED BY '$WorkflowPassword';
CREATE USER IF NOT EXISTS 'workflow_app'@'localhost' IDENTIFIED BY '$WorkflowPassword';
GRANT ALL PRIVILEGES ON rassini_workflow_db.* TO 'workflow_app'@'%';
GRANT ALL PRIVILEGES ON rassini_workflow_db.* TO 'workflow_app'@'localhost';
FLUSH PRIVILEGES;
"@

docker exec -e MYSQL_PWD="$RootPassword" $ContainerName mysql -u root -e $sql
Write-Host "Aprovisionamiento local MySQL completado."
