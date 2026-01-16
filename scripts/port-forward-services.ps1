# ------------------------------------------------------------
# PowerShell script to create port-forwards to Kubernetes services
# Usage: .\scripts\port-forward-services.ps1
# ------------------------------------------------------------

$ErrorActionPreference = "Stop"

# ---------- Helper functions ----------
function Write-Info($message) {
    Write-Host "[INFO] $message" -ForegroundColor Cyan
}

function Write-Title($message) {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host $message -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
}

# ---------- Title ----------
Write-Title "Port Forwarding des Services Kubernetes"

# ---------- Start port-forwards ----------
Write-Info "Starting port-forwards..."

# Frontend
Write-Info "Frontend -> http://localhost:4200"
Start-Job -Name "frontend-port-forward" -ScriptBlock {
    kubectl port-forward service/frontend 4200:80 -n irrigation-system
} | Out-Null

# API Gateway
Write-Info "API Gateway -> http://localhost:8080"
Start-Job -Name "api-gateway-port-forward" -ScriptBlock {
    kubectl port-forward service/api-gateway 8080:80 -n irrigation-system
} | Out-Null

# Discovery Server
Write-Info "Discovery Server -> http://localhost:8761"
Start-Job -Name "discovery-server-port-forward" -ScriptBlock {
    kubectl port-forward service/discovery-server 8761:8761 -n irrigation-system
} | Out-Null

Write-Host ""
Write-Host "Available services:" -ForegroundColor Yellow
Write-Host "  - Frontend:         http://localhost:4200"
Write-Host "  - API Gateway:      http://localhost:8080"
Write-Host "  - Discovery Server: http://localhost:8761"
Write-Host ""

Write-Info "Press CTRL+C to stop all port-forwards"

# ---------- Monitor jobs ----------
try {
    while ($true) {
        Start-Sleep -Seconds 5

        $jobs = Get-Job
        foreach ($job in $jobs) {
            if ($job.State -eq "Failed") {
                Write-Host ""
                Write-Host "[ERROR] Job failed: $($job.Name)" -ForegroundColor Red
                Receive-Job -Job $job
            }
        }
    }
}
finally {
    # ---------- Cleanup on CTRL+C ----------
    Write-Host ""
    Write-Info "Stopping port-forwards..."

    Get-Job | Stop-Job -ErrorAction SilentlyContinue
    Get-Job | Remove-Job -ErrorAction SilentlyContinue

    Write-Info "All port-forwards stopped."
    Write-Host ""
}
