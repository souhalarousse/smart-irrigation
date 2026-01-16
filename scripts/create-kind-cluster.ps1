# Script PowerShell pour creer un cluster Kind
# Usage: .\scripts\create-kind-cluster.ps1 [cluster-name]
param(
    [string]$ClusterName = "irrigation-cluster"
)
$ErrorActionPreference = "Stop"
Write-Host "`n==========================================" 
Write-Host "Creation du cluster Kind"
Write-Host "==========================================`n"
# Verifier que Docker est disponible
Write-Host "[INFO] Verification de Docker..."
try {
    docker version | Out-Null
    Write-Host "[OK] Docker est installe et en cours d'execution"
}
catch {
    Write-Host "[ERROR] Docker n'est pas installe ou n'est pas en cours d'execution"
    Write-Host "Veuillez installer Docker Desktop: https://www.docker.com/products/docker-desktop"
    exit 1
}
# Verifier que Kind est disponible
Write-Host "[INFO] Verification de Kind..."
try {
    kind version | Out-Null
    Write-Host "[OK] Kind est installe"
}
catch {
    Write-Host "[ERROR] Kind n'est pas installe"
    Write-Host "Veuillez installer Kind depuis: https://kind.sigs.k8s.io/"
    exit 1
}
# Creer la configuration Kind
$kindConfig = @"
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
  extraPortMappings:
  - containerPort: 30080
    hostPort: 30080
    protocol: TCP
  - containerPort: 30420
    hostPort: 30420
    protocol: TCP
  - containerPort: 30761
    hostPort: 30761
    protocol: TCP
"@
$configPath = "$env:TEMP\kind-config.yaml"
$kindConfig | Out-File -FilePath $configPath -Encoding UTF8
# Creer le cluster
Write-Host "`n[INFO] Creation du cluster Kind '$ClusterName'..."
kind create cluster --name $ClusterName --config $configPath
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Echec de la creation du cluster"
    exit 1
}
Write-Host "[OK] Cluster cree avec succes"
# Verifier la connexion
Write-Host "`n[INFO] Verification de la connexion au cluster..."
kubectl cluster-info
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Impossible de se connecter au cluster"
    exit 1
}
Write-Host "`n==========================================" 
Write-Host "Cluster Kind cree avec succes !"
Write-Host "=========================================="
Write-Host "`nCluster: $ClusterName"
Write-Host "`nProchaines etapes:"
Write-Host "  1. Construire les images: .\scripts\build-all-images.ps1"
Write-Host "  2. Charger les images: .\scripts\load-images-to-kind.ps1"
Write-Host "  3. Deployer les services: .\scripts\deploy-k8s.ps1"
Write-Host "`n"
