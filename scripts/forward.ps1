param([ValidateSet("frontend","backend","prometheus","grafana")][string[]]$Service = @("frontend","backend","prometheus","grafana"))
$ErrorActionPreference = "Stop"
$ports = @{frontend='18080:80'; backend='18081:8080'; prometheus='19090:9090'; grafana='13000:3000'}
$work = Join-Path $PSScriptRoot "../.work"
New-Item -ItemType Directory -Force -Path $work | Out-Null
foreach ($name in $Service) {
    $port = [int]($ports[$name].Split(':')[0])
    $taken = [Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners() |
        Where-Object Port -eq $port
    if ($taken) { Write-Warning "Port $port is already in use. Skipping $name."; continue }
    $process = Start-Process -FilePath kubectl -ArgumentList @('-n','food-ordering','port-forward','--address=127.0.0.1',"svc/$name",$ports[$name]) -WindowStyle Hidden -PassThru -RedirectStandardError "$work/$name.err" -RedirectStandardOutput "$work/$name.out"
    Write-Output "$name http://127.0.0.1:$port (kubectl PID $($process.Id))"
}
