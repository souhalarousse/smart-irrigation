# Script d'arret de tous les services du projet d'irrigation
# Usage: .\scripts\stop-all-services.ps1

Write-Host "==========================================" -ForegroundColor Blue
Write-Host "  Arret de tous les services" -ForegroundColor Blue
Write-Host "==========================================" -ForegroundColor Blue
Write-Host ""

# Repertoires
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$KafkaDir = Join-Path $ProjectRoot "kafka"

# Fonction pour tuer le processus sur un port specifique
function Kill-Port-Process {
    param([int]$Port, [string]$Name)
    
    $processId = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
    
    if ($processId) {
        Write-Host "  - Port $Port ($Name) occupe par PID $processId. Arret force..." -ForegroundColor Yellow
        Stop-Process -Id $processId -Force -ErrorAction SilentlyContinue
    } else {
        Write-Host "  - Port $Port ($Name) deja libre." -ForegroundColor Gray
    }
}

# Fonction pour fermer une fenetre PowerShell specifique par son titre
function Stop-Window-Process {
    param([string]$Title)
    
    $processes = Get-Process powershell -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -eq $Title }
    
    if ($processes) {
        foreach ($proc in $processes) {
            Write-Host "  - Fermeture de la fenetre '$Title' (PID: $($proc.Id))..." -ForegroundColor Yellow
            Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
        }
    }
}

# 1. Arret par fenetres (Nettoyage visuel)
Write-Host "1. Fermeture des fenetres de services..." -ForegroundColor Cyan
Stop-Window-Process -Title "Kafka"
Stop-Window-Process -Title "Config Server"
Stop-Window-Process -Title "Discovery Server"
Stop-Window-Process -Title "Capteurs Service"
Stop-Window-Process -Title "Irrigation Service"
Stop-Window-Process -Title "API Gateway"
Stop-Window-Process -Title "Frontend"

# 2. Arret par ports (Nettoyage technique)
Write-Host "`n2. Liberation des ports..." -ForegroundColor Cyan
Kill-Port-Process -Port 9092 -Name "Kafka"
Kill-Port-Process -Port 8888 -Name "Config Server"
Kill-Port-Process -Port 8761 -Name "Discovery Server"
Kill-Port-Process -Port 8081 -Name "Capteurs Service"
Kill-Port-Process -Port 8082 -Name "Irrigation Service"
Kill-Port-Process -Port 8080 -Name "API Gateway"
Kill-Port-Process -Port 4200 -Name "Frontend"

# 3. Nettoyage Docker (Kafka)
Write-Host "`n3. Nettoyage Docker (Kafka)..." -ForegroundColor Cyan
if (Test-Path $KafkaDir) {
    Push-Location $KafkaDir
    docker-compose down 2>$null
    Pop-Location
    Write-Host "  - Conteneurs Docker arretes." -ForegroundColor Green
}

Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host "  Tous les services ont ete arretes" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
