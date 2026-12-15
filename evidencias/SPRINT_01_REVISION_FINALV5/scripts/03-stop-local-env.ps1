$targets = @("ms-workflow", "ms-poliza-electronica", "poliza-electronica")
$procs = Get-CimInstance Win32_Process | Where-Object {
    $cmd = $_.CommandLine
    $cmd -and ($targets | Where-Object { $cmd -match [regex]::Escape($_) })
}

foreach ($p in $procs) {
    Write-Host "Deteniendo proceso PID $($p.ProcessId) ($($p.Name))..."
    Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue
}
Write-Host "Procesos de Póliza Electrónica y Workflow detenidos."
