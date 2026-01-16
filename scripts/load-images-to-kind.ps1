# Script PowerShell pour charger les images Docker dans Kind
# Usage: .\scripts\load-images-to-kind.ps1 [cluster-name] [registry]
param(
    [string]$ClusterName = "irrigation-cluster",
    [string]$Registry = "irrigation"
)
$ErrorActionPreference = "Stop"
Write-Host "`n==========================================" 
Write-Host "Chargement des images dans Kind"
Write-Host "==========================================`n"
# Liste des images
$images = @(
    "$Registry/discovery-server:latest",
    "$Registry/capteurs-service:latest",
    "$Registry/irrigation-service:latest",
    "$Registry/api-gateway:latest",
    "$Registry/frontend:latest"
)
# Charger chaque image
foreach ($image in $images) {
    Write-Host "[INFO] Chargement de $image..."
    kind load docker-image $image --name $ClusterName
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Echec du chargement de $image"
        exit 1
    }
    Write-Host "[OK] $image charge`n"
}
Write-Host "=========================================="
Write-Host "Toutes les images sont chargees !"
Write-Host "==========================================`n"
Write-Host "Vous pouvez maintenant deployer les services:"
Write-Host "  .\scripts\deploy-k8s.ps1`n"
