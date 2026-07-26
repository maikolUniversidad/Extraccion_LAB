# extraccion_secuencial.ps1
# Fases: 1=datos.gov  2=SECOP  3=SUIFP  4=SGR  5=CUIPO  6=Contraloria  7=Registraduria
param([int]$EsperarPID = 0)

$PYTHON = "C:\Users\MAIKOL\Documents\Desarrollos\Extraccion_Lab\venv\Scripts\python.exe"
$SCRIPT  = "C:\Users\MAIKOL\Documents\Desarrollos\Extraccion_Lab\extraccion_completa.py"
$DBPROG  = "C:\Users\MAIKOL\Documents\Desarrollos\Extraccion_Lab\get_db_total.py"
$LOGDIR  = "C:\Users\MAIKOL\Documents\Desarrollos\Extraccion_Lab\data\logs"
$CWD     = "C:\Users\MAIKOL\Documents\Desarrollos\Extraccion_Lab"

function Get-DBTotal {
    $n = & $PYTHON $DBPROG 2>$null
    if ($n -match '^\d+$') { return [long]$n } else { return 0 }
}

function Write-Banner([string]$texto) {
    $sep = "=" * 62
    Write-Host ""
    Write-Host $sep -ForegroundColor Cyan
    Write-Host "  $texto" -ForegroundColor Cyan
    Write-Host $sep -ForegroundColor Cyan
}

function Run-Fase([int]$numFase, [string]$nombreFase) {
    $ts  = Get-Date -Format "yyyyMMdd_HHmmss"
    $log = "$LOGDIR\fase${numFase}_${nombreFase}_${ts}.log"
    $err = "$log.err"
    Write-Banner "FASE $numFase - $nombreFase"
    Write-Host "Inicio: $(Get-Date -Format 'HH:mm:ss')  Log: $(Split-Path $log -Leaf)" -ForegroundColor Green

    $pinfo = New-Object System.Diagnostics.ProcessStartInfo
    $pinfo.FileName = $PYTHON
    $pinfo.Arguments = "`"$SCRIPT`" --fase $numFase"
    $pinfo.WorkingDirectory = $CWD
    $pinfo.RedirectStandardOutput = $true
    $pinfo.RedirectStandardError = $true
    $pinfo.UseShellExecute = $false
    $pinfo.CreateNoWindow = $true

    $proc = New-Object System.Diagnostics.Process
    $proc.StartInfo = $pinfo

    # Capturar output en archivos
    $proc.Start() | Out-Null

    $outTask = $proc.StandardOutput.ReadToEndAsync()
    $errTask = $proc.StandardError.ReadToEndAsync()

    $prevTotal = Get-DBTotal
    while (-not $proc.HasExited) {
        Start-Sleep -Seconds 30
        $curTotal = Get-DBTotal
        $delta = $curTotal - $prevTotal
        $sign = if ($delta -ge 0) { "+" } else { "" }
        Write-Host "  [$(Get-Date -Format 'HH:mm:ss')]  BD: $($curTotal.ToString('N0'))  (${sign}$($delta.ToString('N0'))/30s)" -ForegroundColor Cyan
        $prevTotal = $curTotal
    }
    $proc.WaitForExit()

    # Guardar logs
    $outTask.Result | Out-File -FilePath $log -Encoding utf8
    $errTask.Result | Out-File -FilePath $err -Encoding utf8

    $finalTotal = Get-DBTotal
    $color = if ($proc.ExitCode -eq 0) { "Green" } else { "Red" }
    Write-Host "Fin: $(Get-Date -Format 'HH:mm:ss')  BD: $($finalTotal.ToString('N0'))  Exit: $($proc.ExitCode)" -ForegroundColor $color
    return $proc.ExitCode
}

# ── Main ─────────────────────────────────────────────────────────────────────

Write-Banner "EXTRACCION SECUENCIAL TOTAL - $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Write-Host "BD inicial: $((Get-DBTotal).ToString('N0')) registros" -ForegroundColor White

# Esperar proceso activo
if ($EsperarPID -gt 0) {
    $activo = Get-Process -Id $EsperarPID -ErrorAction SilentlyContinue
    if ($activo) {
        Write-Host "Esperando PID $EsperarPID (CUIPO en curso)..." -ForegroundColor Yellow
        while (-not $activo.HasExited) {
            Start-Sleep -Seconds 30
            $t = Get-DBTotal
            Write-Host "  [$(Get-Date -Format 'HH:mm:ss')]  CUIPO corriendo... BD: $($t.ToString('N0'))" -ForegroundColor Gray
        }
        Write-Host "PID $EsperarPID terminado. Continuando." -ForegroundColor Green
    }
}

# Secuencia de extraccion (orden de prioridad)
$fases = @(
    [PSCustomObject]@{N=3; Nombre="SUIFP_MapaInversiones"},
    [PSCustomObject]@{N=4; Nombre="SGR_Regalias"},
    [PSCustomObject]@{N=2; Nombre="SECOP_Contratos"},
    [PSCustomObject]@{N=6; Nombre="Contraloria"},
    [PSCustomObject]@{N=7; Nombre="Registraduria"},
    [PSCustomObject]@{N=1; Nombre="DatosGov_Catalogo"}
)

$errores = 0
foreach ($f in $fases) {
    $rc = Run-Fase $f.N $f.Nombre
    if ($rc -ne 0) { $errores++ }
    Start-Sleep -Seconds 3
}

Write-Banner "EXTRACCION COMPLETA FINALIZADA - $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Write-Host "Total BD: $((Get-DBTotal).ToString('N0')) registros" -ForegroundColor White
$colorFin = if ($errores -eq 0) { "Green" } else { "Red" }
Write-Host "Fases con error: $errores" -ForegroundColor $colorFin
