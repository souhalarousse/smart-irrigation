# Script de demarrage quotidien pour Kubernetes
# Usage: .\scripts\start-k8s-app.ps1
Write-Host "`n=========================================="
Write-Host "Verification de l'application Kubernetes"
Write-Host "==========================================`n"
# Verifier Docker
Write-Host "[INFO] Verification de Docker..."
try {
    docker ps | Out-Null
    Write-Host "[OK] Docker fonctionne`n"
} catch {
    Write-Host "[ERROR] Docker n'est pas demarre !"
    Write-Host "Veuillez demarrer Docker Desktop`n"
    exit 1
}
# Verifier si le cluster existe
Write-Host "[INFO] Verification du cluster Kind..."
$clusters = kind get clusters 2>$null
if ($clusters -contains "irrigation-cluster") {
    Write-Host "[OK] Cluster 'irrigation-cluster' existe`n"
    # Verifier si les pods tournent
    Write-Host "[INFO] Verification des pods..."
    $pods = kubectl get pods -n irrigation-system 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] L'application tourne deja !`n"
        Write-Host "=========================================="
        Write-Host "Statut des pods:"
        Write-Host "==========================================`n"
        kubectl get pods -n irrigation-system
        Write-Host "`n=========================================="
        Write-Host "Acces aux services:"
        Write-Host "=========================================="
        Write-Host "  Frontend:    http://localhost:30420"
        Write-Host "  API Gateway: http://localhost:30080"
        Write-Host "`n"
        # Demander si on veut ajouter des donnees
        $response = Read-Host "Voulez-vous ajouter des donnees de test? (O/N)"
        if ($response -eq 'O' -or $response -eq 'o') {
            Write-Host "`n[INFO] Ajout des donnees de test..."
            & "$PSScriptRoot\add-test-data-k8s.ps1"
        }
    } else {
        Write-Host "[WARNING] Cluster existe mais pas de deploiement`n"
        Write-Host "[INFO] Lancement du deploiement..."
        & "$PSScriptRoot\deploy-k8s.ps1"
        Write-Host "`n[INFO] Ajout des donnees de test..."
        & "$PSScriptRoot\add-test-data-k8s.ps1"
    }
} else {
    Write-Host "[WARNING] Cluster n'existe pas`n"
    Write-Host "[INFO] Creation et deploiement complet..."
    Write-Host "Cela peut prendre 10-15 minutes...`n"
    & "$PSScriptRoot\deploy-to-kind.ps1"
    Write-Host "`n[INFO] Ajout des donnees de test..."
    & "$PSScriptRoot\add-test-data-k8s.ps1"
}
Write-Host "`n=========================================="
Write-Host "Application prete !"
Write-Host "=========================================="
Write-Host "`nOuvrez votre navigateur sur:"
Write-Host "  http://localhost:30420`n"
