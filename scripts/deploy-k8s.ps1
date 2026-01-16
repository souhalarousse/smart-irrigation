# Script PowerShell pour deployer sur Kubernetes
# Usage: .\scripts\deploy-k8s.ps1
$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$K8sDir = "$ProjectRoot\k8s"
Write-Host "`n==========================================" 
Write-Host "Deploiement sur Kubernetes"
Write-Host "==========================================`n"
# Verifier que kubectl est disponible
Write-Host "[INFO] Verification de kubectl..."
try {
    kubectl version --client 2>$null | Out-Null
    Write-Host "[OK] kubectl est installe"
}
catch {
    Write-Host "[ERROR] kubectl n'est pas installe"
    exit 1
}
# Verifier la connexion au cluster
Write-Host "[INFO] Verification de la connexion au cluster..."
try {
    kubectl cluster-info 2>$null | Out-Null
    Write-Host "[OK] Connexion au cluster OK`n"
}
catch {
    Write-Host "[ERROR] Impossible de se connecter au cluster Kubernetes"
    exit 1
}
# 1. Creer le namespace
Write-Host "[INFO] 1. Creation du namespace..."
kubectl apply -f "$K8sDir\namespace.yaml"
Write-Host "[OK] Namespace cree`n"
# 2. Deployer Kafka
Write-Host "[INFO] 2. Deploiement de Kafka..."
kubectl apply -f "$K8sDir\kafka\"
Write-Host "[OK] Kafka deploye"
Write-Host "    Attente de Kafka (10 secondes)...`n"
Start-Sleep -Seconds 10
# 3. Deployer Discovery Server
Write-Host "[INFO] 3. Deploiement du Discovery Server..."
kubectl apply -f "$K8sDir\discovery-server\"
Write-Host "[OK] Discovery Server deploye"
Write-Host "    Attente du Discovery Server...`n"
kubectl wait --for=condition=ready pod -l app=discovery-server -n irrigation-system --timeout=120s 2>$null | Out-Null
Start-Sleep -Seconds 10
# 4. Deployer les services backend
Write-Host "[INFO] 4. Deploiement des services backend..."
kubectl apply -f "$K8sDir\capteurs-service\"
kubectl apply -f "$K8sDir\irrigation-service\"
Write-Host "[OK] Services backend deployes"
Write-Host "    Attente des services (10 secondes)...`n"
Start-Sleep -Seconds 10
# 5. Deployer API Gateway
Write-Host "[INFO] 5. Deploiement de l'API Gateway..."
kubectl apply -f "$K8sDir\api-gateway\"
Write-Host "[OK] API Gateway deploye`n"
# 6. Deployer Frontend
Write-Host "[INFO] 6. Deploiement du Frontend..."
kubectl apply -f "$K8sDir\frontend\"
Write-Host "[OK] Frontend deploye`n"
# Attendre que tous les pods soient prets
Write-Host "Attente que tous les pods soient prets (30 secondes)...`n"
Start-Sleep -Seconds 30
# Afficher le statut final
Write-Host "=========================================="
Write-Host "Deploiement termine !"
Write-Host "==========================================`n"
Write-Host "Statut des pods:"
kubectl get pods -n irrigation-system
Write-Host "`nStatut des services:"
kubectl get services -n irrigation-system
Write-Host "`n=========================================="
Write-Host "Commandes utiles:"
Write-Host "==========================================`n"
Write-Host "Verifier le statut:"
Write-Host "  .\scripts\check-k8s-status.ps1`n"
Write-Host "Port-forward pour acceder aux services:"
Write-Host "  .\scripts\port-forward-services.ps1`n"
Write-Host "Voir les logs:"
Write-Host "  kubectl logs -f deployment/api-gateway -n irrigation-system`n"
