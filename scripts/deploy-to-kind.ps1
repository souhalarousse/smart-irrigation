# Script PowerShell complet pour deployer sur Kind
# Usage: .\scripts\deploy-to-kind.ps1 [cluster-name]
param(
    [string]$ClusterName = "irrigation-cluster",
    [string]$Registry = "irrigation"
)
$ErrorActionPreference = "Stop"
# Couleurs pour l'affichage
}
function Write-Success($message) {
    Write-Host
}
function Write-Info($message) {
    Write-Host
}
function Write-Title($message) {
    Write-Host
    Write-Host
    Write-Host
}
function Write-ErrorMsg($message) {
    Write-Host
}
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$K8sDir = "$ProjectRoot\k8s"
$ScriptsDir = $PSScriptRoot
Write-Title "Deploiement Complet sur Kind"
Write-Output ""
Write-Host
Write-Output "  1. Creer/verifier le cluster Kind"
Write-Output "  2. Construire toutes les images Docker"
Write-Output "  3. Charger les images dans Kind"
Write-Output "  4. Deployer tous les services"
Write-Output ""
$response = Read-Host "Continuer? (O/N)"
if ($response -ne 'O' -and $response -ne 'o') {
    Write-Output "Annule"
    exit 0
}
# Etape 1: Creer/verifier le cluster Kind
Write-Title "Etape 1/4: Verification du cluster Kind"
Write-Output ""
$existingClusters = kind get clusters 2>$null
if ($existingClusters -contains $ClusterName) {
    Write-Success "Le cluster '$ClusterName' existe deja"
    kubectl config use-context "kind-$ClusterName"
}
else {
    Write-Info "Creation du cluster Kind..."
    & "$ScriptsDir\create-kind-cluster.ps1" -ClusterName $ClusterName
    if ($LASTEXITCODE -ne 0) {
        Write-ErrorMsg "Echec de la creation du cluster"
        exit 1
    }
}
# Etape 2: Construire les images
Write-Title "Etape 2/4: Construction des images Docker"
Write-Output ""
Write-Host
Write-Output ""
& "$ScriptsDir\build-all-images.ps1" -Registry $Registry
if ($LASTEXITCODE -ne 0) {
    Write-ErrorMsg "Echec de la construction des images"
    exit 1
}
# Etape 3: Charger les images dans Kind
Write-Title "Etape 3/4: Chargement des images dans Kind"
Write-Output ""
& "$ScriptsDir\load-images-to-kind.ps1" -ClusterName $ClusterName -Registry $Registry
if ($LASTEXITCODE -ne 0) {
    Write-ErrorMsg "Echec du chargement des images"
    exit 1
}
# Etape 4: Deployer les services
Write-Title "Etape 4/4: Deploiement des services"
Write-Output ""
# Verifier que kubectl est disponible et connecte
Write-Info "Verification de la connexion..."
try {
    kubectl cluster-info 2>$null | Out-Null
}
catch {
    Write-ErrorMsg "Impossible de se connecter au cluster"
    exit 1
}
# 1. Creer le namespace
Write-Info "1. Creation du namespace..."
kubectl apply -f "$K8sDir\namespace.yaml"
Write-Success "Namespace cree"
Write-Output ""
# 2. Deployer Kafka
Write-Info "2. Deploiement de Kafka..."
kubectl apply -f "$K8sDir\kafka\"
Write-Success "Kafka deploye"
Write-Host
Start-Sleep -Seconds 30
Write-Output ""
# 3. Deployer Discovery Server
Write-Info "3. Deploiement du Discovery Server..."
kubectl apply -f "$K8sDir\discovery-server\"
Write-Success "Discovery Server deploye"
Write-Host
Start-Sleep -Seconds 60
kubectl wait --for=condition=ready pod -l app=discovery-server -n irrigation-system --timeout=120s 2>$null | Out-Null
Write-Output ""
# 4. Deployer les services backend
Write-Info "4. Deploiement des services backend..."
kubectl apply -f "$K8sDir\capteurs-service\"
kubectl apply -f "$K8sDir\irrigation-service\"
Write-Success "Services backend deployes"
Write-Host
Start-Sleep -Seconds 30
Write-Output ""
# 5. Deployer API Gateway
Write-Info "5. Deploiement de l'API Gateway..."
kubectl apply -f "$K8sDir\api-gateway\"
Write-Success "API Gateway deploye"
Write-Output ""
# 6. Deployer Frontend
Write-Info "6. Deploiement du Frontend..."
kubectl apply -f "$K8sDir\frontend\"
Write-Success "Frontend deploye"
Write-Output ""
# Attendre que tous les pods soient prets
Write-Host
Start-Sleep -Seconds 60
# Afficher le statut final
Write-Output ""
Write-Title "Deploiement termine !"
Write-Output ""
Write-Host
kubectl get pods -n irrigation-system
Write-Output ""
Write-Host
kubectl get services -n irrigation-system
Write-Output ""
Write-Host
Write-Host
Write-Host
Write-Output ""
# Recuperer les NodePorts
try {
    $frontendNodePort = kubectl get service frontend -n irrigation-system -o jsonpath='{.spec.ports[0].nodePort}' 2>$null
    $gatewayNodePort = kubectl get service api-gateway -n irrigation-system -o jsonpath='{.spec.ports[0].nodePort}' 2>$null
    $discoveryNodePort = kubectl get service discovery-server -n irrigation-system -o jsonpath='{.spec.ports[0].nodePort}' 2>$null
    if ($frontendNodePort) {
        Write-Output "  Frontend:         http://localhost:$frontendNodePort"
    }
    if ($gatewayNodePort) {
        Write-Output "  API Gateway:      http://localhost:$gatewayNodePort"
    }
    if ($discoveryNodePort) {
        Write-Output "  Discovery Server: http://localhost:$discoveryNodePort"
    }
}
catch {
    Write-Host
    Write-Output "    .\scripts\port-forward-services.ps1"
}
Write-Output ""
Write-Host
Write-Host
Write-Host
Write-Output ""
Write-Output "Verifier le statut:"
Write-Output "  .\scripts\check-k8s-status.ps1"
Write-Output ""
Write-Output "Port-forward (si NodePort ne fonctionne pas):"
Write-Output "  .\scripts\port-forward-services.ps1"
Write-Output ""
Write-Output "Voir les logs:"
Write-Output "  kubectl logs -f deployment/api-gateway -n irrigation-system"
Write-Output ""
Write-Output "Supprimer le deploiement:"
Write-Output "  kubectl delete namespace irrigation-system"
Write-Output ""
Write-Output "Supprimer le cluster:"
Write-Output "  kind delete cluster --name $ClusterName"
Write-Output ""
