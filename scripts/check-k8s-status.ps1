# Script PowerShell pour vérifier le statut du déploiement Kubernetes
# Usage: .\scripts\check-k8s-status.ps1
param(
    [switch]$Watch,
    [switch]$Logs
)
$ErrorActionPreference = "Stop"
# Couleurs pour l'affichage
}
function Write-Title($message) {
    Write-Host
    Write-Host
    Write-Host
}
Write-Title "Statut du Déploiement Kubernetes"
Write-Output ""
# Vérifier la connexion
try {
    kubectl cluster-info 2>$null | Out-Null
}
catch {
    Write-Host
    exit 1
}
# Afficher le contexte actuel
$context = kubectl config current-context
Write-Host
Write-Output ""
# Vérifier si le namespace existe
$namespaceExists = kubectl get namespace irrigation-system 2>$null
if (-not $namespaceExists) {
    Write-Host
    Write-Output "Déployez d'abord avec: .\scripts\deploy-k8s.ps1"
    exit 0
}
# Pods
Write-Host
kubectl get pods -n irrigation-system -o wide
Write-Output ""
# Services
Write-Host
kubectl get services -n irrigation-system
Write-Output ""
# Deployments
Write-Host
kubectl get deployments -n irrigation-system
Write-Output ""
# Vérifier les pods en erreur
$errorPods = kubectl get pods -n irrigation-system --field-selector=status.phase!=Running,status.phase!=Succeeded --no-headers 2>$null
if ($errorPods) {
    Write-Host
    Write-Output $errorPods
    Write-Output ""
    if ($Logs) {
        Write-Host
        $errorPodNames = ($errorPods | ForEach-Object { ($_ -split '\s+')[0] })
        foreach ($podName in $errorPodNames) {
            Write-Output ""
            Write-Host
            kubectl logs $podName -n irrigation-system --tail=50
        }
    }
}
# Top nodes et pods (si metrics-server est disponible)
Write-Output ""
Write-Host
try {
    kubectl top nodes 2>$null
    Write-Output ""
    kubectl top pods -n irrigation-system 2>$null
}
catch {
    Write-Host
}
Write-Output ""
# Résumé
$totalPods = (kubectl get pods -n irrigation-system --no-headers 2>$null | Measure-Object).Count
$runningPods = (kubectl get pods -n irrigation-system --field-selector=status.phase=Running --no-headers 2>$null | Measure-Object).Count
Write-Host
Write-Output "Pods Running: $runningPods / $totalPods"
Write-Output ""
if ($runningPods -eq $totalPods -and $totalPods -gt 0) {
    Write-Host
    Write-Output ""
    Write-Host
    Write-Output "  .\scripts\port-forward-services.ps1"
}
elseif ($totalPods -eq 0) {
    Write-Host
    Write-Output "Déployez avec: .\scripts\deploy-k8s.ps1"
}
else {
    Write-Host
    Write-Output "Attendez quelques instants et réessayez"
    Write-Output "Ou vérifiez les logs: kubectl logs -f deployment/<service-name> -n irrigation-system"
}
Write-Output ""
# Mode watch
if ($Watch) {
    Write-Host
    Write-Output ""
    kubectl get pods -n irrigation-system --watch
}
