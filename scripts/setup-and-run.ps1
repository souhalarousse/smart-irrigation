# ============================================
# Script PowerShell ALL-IN-ONE
# Demarrage complet + donnees de test
# ============================================
# Usage: .\scripts\setup-and-run.ps1
param(
    [switch]$SkipData  # Utilisez -SkipData pour ne pas ajouter de donnees
)
$PROJECT_ROOT = "c:\Users\Souha Larousse\Desktop\Nouveau dossier\irrigation-project"
$GATEWAY_URL = "http://localhost:8080/api"
# Couleurs
function Write-Success { Write-Host $args }
function Write-Info { Write-Host $args }
function Write-Warning { Write-Host $args }
function Write-Error { Write-Host $args }
Write-Host ""
Write-Host "============================================"
Write-Host "  IRRIGATION PROJECT - SETUP COMPLET"
Write-Host "============================================"
Write-Host ""
# ================================================
# ETAPE 1 : ARRETER LES SERVICES EXISTANTS
# ================================================
Write-Info ">> Etape 1/4 : Arret des services existants..."
Write-Host ""
try {
    # Arreter tous les processus Java
    $javaProcesses = Get-Process | Where-Object {$_.ProcessName -eq "java"}
    if ($javaProcesses) {
        Write-Warning "  -> Arret de $($javaProcesses.Count) processus Java..."
        $javaProcesses | Stop-Process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 3
        Write-Success "  [OK] Services Java arretes"
    } else {
        Write-Info "  -> Aucun service Java en cours"
    }
    # Arreter Node.js (Frontend)
    $nodeProcesses = Get-Process | Where-Object {$_.ProcessName -eq "node"}
    if ($nodeProcesses) {
        Write-Warning "  -> Arret de Node.js..."
        $nodeProcesses | Stop-Process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 2
        Write-Success "  [OK] Frontend arrete"
    } else {
        Write-Info "  -> Aucun Node.js en cours"
    }
} catch {
    Write-Warning "  [!] Erreur lors de l'arret : $_"
}
Write-Host ""
# ================================================
# ETAPE 2 : DEMARRER TOUS LES SERVICES
# ================================================
Write-Info ">> Etape 2/4 : Demarrage des services..."
Write-Host ""
# 1. Config Server
Write-Info "  [1/6] Config Server (port 8888)..."
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PROJECT_ROOT\backend\config-server'; mvn spring-boot:run" -WindowStyle Minimized
Start-Sleep -Seconds 15
Write-Success "  [OK] Config Server demarre"
# 2. Discovery Server
Write-Info "  [2/6] Discovery Server (port 8761)..."
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PROJECT_ROOT\backend\discovery-server'; mvn spring-boot:run" -WindowStyle Minimized
Start-Sleep -Seconds 20
Write-Success "  [OK] Discovery Server demarre"
# 3. Capteurs Service
Write-Info "  [3/6] Capteurs Service (port 8081)..."
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PROJECT_ROOT\backend\capteurs-service'; mvn spring-boot:run" -WindowStyle Minimized
Start-Sleep -Seconds 15
Write-Success "  [OK] Capteurs Service demarre"
# 4. Irrigation Service
Write-Info "  [4/6] Irrigation Service (port 8082)..."
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PROJECT_ROOT\backend\irrigation-service'; mvn spring-boot:run" -WindowStyle Minimized
Start-Sleep -Seconds 15
Write-Success "  [OK] Irrigation Service demarre"
# 5. API Gateway
Write-Info "  [5/6] API Gateway (port 8080)..."
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PROJECT_ROOT\backend\api-gateway'; mvn spring-boot:run" -WindowStyle Minimized
Start-Sleep -Seconds 20
Write-Success "  [OK] API Gateway demarre"
# 6. Frontend
Write-Info "  [6/6] Frontend Angular (port 4200)..."
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PROJECT_ROOT\frontend\irrigation-ui'; npm start" -WindowStyle Minimized
Start-Sleep -Seconds 10
Write-Success "  [OK] Frontend demarre"
Write-Host ""
# ================================================
# ETAPE 3 : VERIFIER LES SERVICES
# ================================================
Write-Info ">> Etape 3/4 : Verification des services..."
Write-Host ""
# Attendre un peu plus pour que tout soit bien demarre
Write-Warning "  .. Attente de 30 secondes supplementaires pour stabilisation..."
Start-Sleep -Seconds 30
$servicesOk = $true
try {
    # Config Server
    $response = Invoke-WebRequest -Uri "http://localhost:8888/actuator/health" -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
    Write-Success "  [OK] Config Server : UP"
} catch {
    Write-Error "  [KO] Config Server : DOWN"
    $servicesOk = $false
}
try {
    # Discovery Server
    $response = Invoke-WebRequest -Uri "http://localhost:8761/actuator/health" -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
    Write-Success "  [OK] Discovery Server : UP"
} catch {
    Write-Error "  [KO] Discovery Server : DOWN"
    $servicesOk = $false
}
try {
    # API Gateway
    $response = Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
    Write-Success "  [OK] API Gateway : UP"
} catch {
    Write-Error "  [KO] API Gateway : DOWN"
    $servicesOk = $false
}
Write-Host ""
if (-not $servicesOk) {
    Write-Error "[!] Certains services ne demarrent pas correctement."
    Write-Warning "Verifiez les fenetres PowerShell ouvertes pour voir les logs."
    Write-Host ""
    exit 1
}
# ================================================
# ETAPE 4 : AJOUTER LES DONNEES DE TEST
# ================================================
if ($SkipData) {
    Write-Warning ">>  Etape 4/4 : Ajout de donnees IGNORE (-SkipData)"
    Write-Host ""
} else {
    Write-Info ">> Etape 4/4 : Ajout des donnees de test..."
    Write-Host ""
    try {
        # Capteurs
        Write-Info "  -> Creation de 4 capteurs..."
        $capteurs = @(
            @{type='HUMIDITE'; localisation='Champ Nord'; etat='ACTIF'},
            @{type='HUMIDITE'; localisation='Champ Sud'; etat='ACTIF'},
            @{type='TEMPERATURE'; localisation='Serre 1'; etat='ACTIF'},
            @{type='HUMIDITE'; localisation='Champ Ouest'; etat='INACTIF'}
        )
        foreach ($capteur in $capteurs) {
            $body = $capteur | ConvertTo-Json
            Invoke-RestMethod -Uri "$GATEWAY_URL/capteurs" -Method Post -Body $body -ContentType "application/json" -ErrorAction Stop | Out-Null
        }
        Write-Success "  [OK] 4 capteurs crees"
        # Parcelles
        Write-Info "  -> Creation de 3 parcelles..."
        $parcelles = @(
            @{nom='Parcelle Nord'; superficie=1500.0; seuilHumiditeMin=30.0; seuilHumiditeMax=70.0},
            @{nom='Parcelle Sud'; superficie=2000.0; seuilHumiditeMin=25.0; seuilHumiditeMax=65.0},
            @{nom='Parcelle Est'; superficie=1200.0; seuilHumiditeMin=35.0; seuilHumiditeMax=75.0}
        )
        foreach ($parcelle in $parcelles) {
            $body = $parcelle | ConvertTo-Json
            Invoke-RestMethod -Uri "$GATEWAY_URL/parcelles" -Method Post -Body $body -ContentType "application/json" -ErrorAction Stop | Out-Null
        }
        Write-Success "  [OK] 3 parcelles creees"
        # Mesures
        Write-Info "  -> Creation de 5 mesures..."
        $mesures = @(
            @{capteurId=1; valeur=45.5; unite='%'},
            @{capteurId=1; valeur=42.3; unite='%'},
            @{capteurId=2; valeur=38.7; unite='%'},
            @{capteurId=3; valeur=22.5; unite='degC'},
            @{capteurId=1; valeur=40.1; unite='%'}
        )
        foreach ($mesure in $mesures) {
            $body = $mesure | ConvertTo-Json
            Invoke-RestMethod -Uri "$GATEWAY_URL/mesures" -Method Post -Body $body -ContentType "application/json" -ErrorAction Stop | Out-Null
        }
        Write-Success "  [OK] 5 mesures creees"
    } catch {
        Write-Error "  [KO] Erreur lors de l'ajout des donnees : $_"
        Write-Warning "  Les services sont demarres mais sans donnees de test."
    }
}
Write-Host ""
# ================================================
# RESUME FINAL
# ================================================
Write-Host "============================================"
Write-Host "  [OK] SETUP TERMINE AVEC SUCCES !"
Write-Host "============================================"
Write-Host ""
Write-Host "URLs d'acces :"
Write-Host "  -> Frontend:         http://localhost:4200"
Write-Host "  -> Eureka Dashboard: http://localhost:8761"
Write-Host "  -> API Gateway:      http://localhost:8080"
Write-Host ""
Write-Host "Donnees creees :"
if (-not $SkipData) {
    Write-Host "  -> 4 capteurs (3 actifs + 1 inactif)"
    Write-Host "  -> 3 parcelles (Nord, Sud, Est)"
    Write-Host "  -> 5 mesures"
} else {
    Write-Host "  -> Aucune donnee (utilisez -SkipData)"
}
Write-Host ""
Write-Host "Conseils :"
Write-Host "  -> Ouvrez http://localhost:4200 dans votre navigateur"
Write-Host "  -> Les terminaux des services sont minimises"
Write-Host "  -> Pour arreter : .\scripts\stop-all-services.ps1"
Write-Host ""
Write-Success "Votre systeme d'irrigation est pret a l'emploi !"
Write-Host ""
# Ouvrir automatiquement le frontend dans le navigateur
Start-Sleep -Seconds 3
Write-Info "Ouverture du frontend dans le navigateur..."
Start-Process "http://localhost:4200"
