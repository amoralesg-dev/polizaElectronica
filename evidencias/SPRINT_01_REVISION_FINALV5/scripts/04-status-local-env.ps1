$endpoints = @(
    @{ Name = "ms-workflow Health"; Url = "http://localhost:8085/actuator/health" },
    @{ Name = "ms-workflow Prometheus"; Url = "http://localhost:8085/actuator/prometheus" },
    @{ Name = "ms-workflow Swagger"; Url = "http://localhost:8085/swagger-ui/index.html" },
    @{ Name = "ms-poliza-electronica Health"; Url = "http://localhost:8084/actuator/health" },
    @{ Name = "ms-poliza-electronica Prometheus"; Url = "http://localhost:8084/actuator/prometheus" },
    @{ Name = "ms-poliza-electronica Swagger"; Url = "http://localhost:8084/swagger-ui/index.html" },
    @{ Name = "poliza-electronica Frontend"; Url = "http://localhost:4206/" }
)

foreach ($ep in $endpoints) {
    try {
        $resp = Invoke-WebRequest -Uri $ep.Url -UseBasicParsing -TimeoutSec 5
        Write-Host "[OK] $($ep.Name) ($($ep.Url)) -> HTTP $($resp.StatusCode)" -ForegroundColor Green
    } catch {
        Write-Host "[FAIL] $($ep.Name) ($($ep.Url)) -> $($_.Exception.Message)" -ForegroundColor Red
    }
}
