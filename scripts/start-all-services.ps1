# Script de demarrage de tous les services du projet d'irrigation
# Usage: .\scripts\start-services.ps1

# Configuration des couleurs (PowerShell 5.1+)
$Script:JobList = @()

# Repertoires
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$KafkaDir = Join-Path $ProjectRoot "kafka"
$BackendDir = Join-Path $ProjectRoot "backend"
$FrontendDir = Join-Path $ProjectRoot "frontend\irrigation-ui"

# Fonction pour verifier si un port est disponible
function Test-Port {
    param([int]$Port)
    
    $connection = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue
    return ($null -ne $connection)
}

# Fonction pour tuer le processus sur un port specifique
function Kill-Port-Process {
    param([int]$Port, [string]$Name)
    
    $processId = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
    
    if ($processId) {
        Write-Host "  - Port $Port ($Name) occupe par PID $processId. Arret force..." -ForegroundColor Yellow
        Stop-Process -Id $processId -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 1
    }
}

# Fonction pour demarrer un service dans une nouvelle fenetre
function Start-ServiceWithLogs {
    param(
        [string]$ServiceName,
        [string]$ServicePath,
        [string]$Command,
        [string]$LogFile,
        [int]$WaitSeconds
    )
    
    Write-Host "[$ServiceName] Demarrage dans une nouvelle fenetre..." -ForegroundColor Cyan
    
    # Commande pour changer le titre et lancer le service
    $windowCmd = "& {
        `$host.UI.RawUI.WindowTitle = '$ServiceName'; 
        Set-Location '$ServicePath'; 
        Write-Host 'Demarrage de $ServiceName...' -ForegroundColor Cyan;
        $Command;
        Read-Host 'Appuyez sur Entree pour fermer...'
    }"
    
    $process = Start-Process powershell -ArgumentList "-NoExit", "-Command", "$windowCmd" -PassThru
    
    $Script:JobList += $process
    
    Write-Host "[$ServiceName] Fenetre ouverte (PID: $($process.Id))" -ForegroundColor Green
    Start-Sleep -Seconds $WaitSeconds
}

# Fonction de nettoyage
function Cleanup {
    Write-Host "`nArret des services..." -ForegroundColor Yellow
    
    # Arreter tous les processus
    if ($Script:JobList.Count -gt 0) {
        Write-Host "Fermeture des fenetres de service..." -ForegroundColor Yellow
        $Script:JobList | ForEach-Object {
            if (-not $_.HasExited) {
                Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue
                Write-Host "  Fenetre purgee (PID: $($_.Id))" -ForegroundColor Gray
            }
        }
    }
    
    # Arreter Kafka
    Write-Host "Arret de Kafka..." -ForegroundColor Yellow
    Push-Location $KafkaDir
    docker-compose down 2>$null
    Pop-Location
    
    Write-Host "Tous les services sont arretes." -ForegroundColor Green
    exit 0
}

# Gestion du Ctrl+C
$null = Register-EngineEvent -SourceIdentifier PowerShell.Exiting -Action {
    Cleanup
}

Write-Host "==========================================" -ForegroundColor Blue
Write-Host "  Demarrage de tous les services (v2)" -ForegroundColor Blue
Write-Host "==========================================" -ForegroundColor Blue
Write-Host ""

# 0. Nettoyage initial des ports
Write-Host "0. Nettoyage initial des ports..." -ForegroundColor Blue
Kill-Port-Process -Port 9092 -Name "Kafka"
Kill-Port-Process -Port 8888 -Name "Config Server"
Kill-Port-Process -Port 8761 -Name "Discovery Server"
Kill-Port-Process -Port 8081 -Name "Capteurs Service"
Kill-Port-Process -Port 8082 -Name "Irrigation Service"
Kill-Port-Process -Port 8080 -Name "API Gateway"
Kill-Port-Process -Port 4200 -Name "Frontend"
Write-Host "Ports liberes." -ForegroundColor Green
Write-Host ""

# 1. Verifier Docker
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "x Docker n'est pas installe" -ForegroundColor Red
    exit 1
}

# 2. Demarrer Kafka
Write-Host "1. Demarrage de Kafka..." -ForegroundColor Blue
if (Test-Port -Port 9092) {
    Write-Host "! Kafka est deja en cours d'execution sur le port 9092" -ForegroundColor Yellow
} else {
    Start-ServiceWithLogs `
        -ServiceName "Kafka" `
        -ServicePath $KafkaDir `
        -Command "docker-compose up" `
        -LogFile "$env:TEMP\kafka.log" `
        -WaitSeconds 10
}

# 3. Demarrer Config Server
Write-Host "`n2. Demarrage du Config Server..." -ForegroundColor Blue
if (Test-Port -Port 8888) {
    Write-Host "! Config Server est deja en cours d'execution sur le port 8888" -ForegroundColor Yellow
} else {
    Start-ServiceWithLogs `
        -ServiceName "Config Server" `
        -ServicePath "$BackendDir\config-server" `
        -Command "mvn spring-boot:run" `
        -LogFile "$env:TEMP\config-server.log" `
        -WaitSeconds 15
}

# 4. Demarrer Discovery Server
Write-Host "`n3. Demarrage du Discovery Server (Eureka)..." -ForegroundColor Blue
if (Test-Port -Port 8761) {
    Write-Host "! Discovery Server est deja en cours d'execution sur le port 8761" -ForegroundColor Yellow
} else {
    Start-ServiceWithLogs `
        -ServiceName "Discovery Server" `
        -ServicePath "$BackendDir\discovery-server" `
        -Command "mvn spring-boot:run" `
        -LogFile "$env:TEMP\discovery-server.log" `
        -WaitSeconds 20
}

# 5. Demarrer Capteurs Service
Write-Host "`n4. Demarrage du Capteurs Service..." -ForegroundColor Blue
if (Test-Port -Port 8081) {
    Write-Host "! Capteurs Service est deja en cours d'execution sur le port 8081" -ForegroundColor Yellow
} else {
    Start-ServiceWithLogs `
        -ServiceName "Capteurs Service" `
        -ServicePath "$BackendDir\capteurs-service" `
        -Command "mvn spring-boot:run" `
        -LogFile "$env:TEMP\capteurs-service.log" `
        -WaitSeconds 15
}

# 6. Demarrer Irrigation Service
Write-Host "`n5. Demarrage de l'Irrigation Service..." -ForegroundColor Blue
if (Test-Port -Port 8082) {
    Write-Host "! Irrigation Service est deja en cours d'execution sur le port 8082" -ForegroundColor Yellow
} else {
    Start-ServiceWithLogs `
        -ServiceName "Irrigation Service" `
        -ServicePath "$BackendDir\irrigation-service" `
        -Command "mvn spring-boot:run" `
        -LogFile "$env:TEMP\irrigation-service.log" `
        -WaitSeconds 15
}

# 7. Demarrer API Gateway
Write-Host "`n6. Demarrage de l'API Gateway..." -ForegroundColor Blue
if (Test-Port -Port 8080) {
    Write-Host "! API Gateway est deja en cours d'execution sur le port 8080" -ForegroundColor Yellow
} else {
    Start-ServiceWithLogs `
        -ServiceName "API Gateway" `
        -ServicePath "$BackendDir\api-gateway" `
        -Command "mvn spring-boot:run" `
        -LogFile "$env:TEMP\api-gateway.log" `
        -WaitSeconds 10
}

# 8. Demarrer Frontend
Write-Host "`n7. Demarrage du Frontend (Angular)..." -ForegroundColor Blue
if (Test-Port -Port 4200) {
    Write-Host "! Frontend est deja en cours d'execution sur le port 4200" -ForegroundColor Yellow
} else {
    Start-ServiceWithLogs `
        -ServiceName "Frontend" `
        -ServicePath $FrontendDir `
        -Command "npm start" `
        -LogFile "$env:TEMP\frontend.log" `
        -WaitSeconds 5
}

Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host "  Tous les services sont demarres !" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Services disponibles:" -ForegroundColor Blue
Write-Host "  - Config Server:      http://localhost:8888"
Write-Host "  - Discovery Server:   http://localhost:8761"
Write-Host "  - API Gateway:        http://localhost:8080"
Write-Host "  - Capteurs Service:   http://localhost:8081"
Write-Host "  - Irrigation Service: http://localhost:8082"
Write-Host "  - Frontend:           http://localhost:4200"
Write-Host "  - Kafka:              localhost:9092"
Write-Host ""
Write-Host "Les services sont ouverts dans des fenetres separees." -ForegroundColor Yellow
Write-Host "Ne fermez pas cette fenetre tant que vous voulez garder les services actifs." -ForegroundColor Yellow
Write-Host "Pour arreter tous les services, appuyez sur Ctrl+C" -ForegroundColor Yellow
Write-Host ""

# Garder le script actif
try {
    while ($true) {
        Start-Sleep -Seconds 1
    }
} finally {
    Cleanup
}
