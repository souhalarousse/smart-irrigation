# Script PowerShell pour créer des port-forwards vers les services
# Usage: .\scripts\port-forward-services.ps1
$ErrorActionPreference = "Stop"
# Couleurs pour l'affichage
}
function Write-Info($message) {
    Write-Host
}
function Write-Title($message) {
    Write-Host
    Write-Host
    Write-Host
}
Write-Title "Port Forwarding des Services"
Write-Output ""
Write-Host
Write-Host
Write-Output ""
# Démarrer les port-forwards en arrière-plan
Write-Info "Démarrage des port-forwards..."
Write-Output ""
# Frontend
Write-Info "Frontend: http://localhost:4200"
Start-Job -Name "frontend-port-forward" -ScriptBlock {
    kubectl port-forward service/frontend 4200:80 -n irrigation-system
} | Out-Null
# API Gateway
Write-Info "API Gateway: http://localhost:8080"
Start-Job -Name "api-gateway-port-forward" -ScriptBlock {
    kubectl port-forward service/api-gateway 8080:80 -n irrigation-system
} | Out-Null
# Discovery Server
Write-Info "Discovery Server: http://localhost:8761"
Start-Job -Name "discovery-server-port-forward" -ScriptBlock {
    kubectl port-forward service/discovery-server 8761:8761 -n irrigation-system
} | Out-Null
Write-Output ""
Write-Host
Write-Output "  - Frontend:         http://localhost:4200"
Write-Output "  - API Gateway:      http://localhost:8080"
Write-Output "  - Discovery Server: http://localhost:8761"
Write-Output ""
Write-Host
Write-Output ""
# Attendre et afficher les logs
try {
    # Boucle infinie jusqu'à Ctrl+C
    while ($true) {
        Start-Sleep -Seconds 5
        # Vérifier l'état des jobs
        $jobs = Get-Job
        foreach ($job in $jobs) {
            if ($job.State -eq "Failed") {
                Write-Host
                Receive-Job -Job $job
            }
        }
    }
}
finally {
    # Nettoyer les jobs au Ctrl+C
    Write-Output ""
    Write-Info "Arrêt des port-forwards..."
    Get-Job | Stop-Job
    Get-Job | Remove-Job
    Write-Host
}
