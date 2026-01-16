# Script PowerShell pour construire toutes les images Docker
# Usage: .\scripts\build-all-images.ps1 [registry]
param(
    [string]$Registry = "irrigation"
)
$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
Write-Host "`n==========================================" 
Write-Host "Construction des images Docker"
Write-Host "==========================================`n"
# Fonction pour construire une image
function Build-Image {
    param(
        [string]$Service,
        [string]$Dir
    )
    Write-Host "[INFO] Construction de $Service..."
    Push-Location "$ProjectRoot\$Dir"
    try {
        # Build le JAR d'abord (pour les services backend)
        if ($Service -ne "frontend") {
            Write-Host "  -> Build Maven..."
            & .\mvnw.cmd clean package -DskipTests
            if ($LASTEXITCODE -ne 0) {
                throw "Maven build failed for $Service"
            }
        }
        # Build l'image Docker
        Write-Host "  -> Build Docker image..."
        docker build -t "$Registry/${Service}:latest" .
        if ($LASTEXITCODE -ne 0) {
            throw "Docker build failed for $Service"
        }
        Write-Host "[OK] $Service construit avec succes`n"
    }
    finally {
        Pop-Location
    }
}
# 0. Config Server
Build-Image -Service "config-server" -Dir "backend\config-server"
# 1. Discovery Server
Build-Image -Service "discovery-server" -Dir "backend\discovery-server"
# 2. Capteurs Service
Build-Image -Service "capteurs-service" -Dir "backend\capteurs-service"
# 3. Irrigation Service
Build-Image -Service "irrigation-service" -Dir "backend\irrigation-service"
# 4. API Gateway
Build-Image -Service "api-gateway" -Dir "backend\api-gateway"
# 5. Frontend
Write-Host "[INFO] Construction du Frontend..."
Push-Location "$ProjectRoot\frontend\irrigation-ui"
try {
    Write-Host "  -> Build Angular..."
    npm ci
    if ($LASTEXITCODE -ne 0) {
        throw "npm install failed"
    }
    npm run build
    if ($LASTEXITCODE -ne 0) {
        throw "npm build failed"
    }
    Write-Host "  -> Build Docker image..."
    docker build -t "$Registry/frontend:latest" .
    if ($LASTEXITCODE -ne 0) {
        throw "Docker build failed for frontend"
    }
    Write-Host "[OK] Frontend construit avec succes`n"
}
finally {
    Pop-Location
}
Write-Host "=========================================="
Write-Host "Toutes les images sont construites !"
Write-Host "==========================================`n"
Write-Host "Images creees:"
Write-Host "  - $Registry/config-server:latest"
Write-Host "  - $Registry/discovery-server:latest"
Write-Host "  - $Registry/capteurs-service:latest"
Write-Host "  - $Registry/irrigation-service:latest"
Write-Host "  - $Registry/api-gateway:latest"
Write-Host "  - $Registry/frontend:latest"
Write-Host ""
