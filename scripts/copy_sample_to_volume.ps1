$projDir = Get-Location
$logDir = "$projDir\filebeat\logs"

if (-not (Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force | Out-Null
}

$logFile = "$logDir\test_logs.log"

Write-Host "Generating 10 failed login attempts..."

for ($i = 1; $i -le 10; $i++) {
    $randomOctet = Get-Random -Minimum 1 -Maximum 256
    $ip = "192.168.1.$randomOctet"
    $timestamp = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    $logLine = "$timestamp Failed login from $ip"
    
    Add-Content -Path $logFile -Value $logLine
    Write-Host "[$i] $logLine"
    
    Start-Sleep -Milliseconds 500
}

Write-Host "Log generation complete! Logs saved to: $logFile"