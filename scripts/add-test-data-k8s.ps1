# Script PowerShell pour ajouter des donnees de test sur Kubernetes
# Usage: .\scripts\add-test-data-k8s.ps1
# URL de l'API Gateway sur Kubernetes (NodePort)
$GATEWAY_URL = "http://localhost:30080/api"
Write-Host "=========================================="
Write-Host "Ajout de donnees de test via API Gateway"
Write-Host "         (Deploiement Kubernetes)        "
Write-Host "=========================================="
Write-Host ""
# 1. Creer des capteurs
Write-Host "1. Creation de capteurs..."
Write-Host ""
Write-Host "  -> Capteur Humidite 1"
$body = @{
    type = "HUMIDITE"
    localisation = "Champ Nord"
    etat = "ACTIF"
} | ConvertTo-Json
Invoke-RestMethod -Uri "$GATEWAY_URL/capteurs" -Method Post -Body $body -ContentType "application/json" | Out-Null
Write-Host "  [OK] Cree"
Write-Host "  -> Capteur Humidite 2"
$body = @{
    type = "HUMIDITE"
    localisation = "Champ Sud"
    etat = "ACTIF"
} | ConvertTo-Json
Invoke-RestMethod -Uri "$GATEWAY_URL/capteurs" -Method Post -Body $body -ContentType "application/json" | Out-Null
Write-Host "  [OK] Cree"
Write-Host "  -> Capteur Temperature"
$body = @{
    type = "TEMPERATURE"
    localisation = "Serre 1"
    etat = "ACTIF"
} | ConvertTo-Json
Invoke-RestMethod -Uri "$GATEWAY_URL/capteurs" -Method Post -Body $body -ContentType "application/json" | Out-Null
Write-Host "  [OK] Cree"
Write-Host "  -> Capteur Humidite (inactif)"
$body = @{
    type = "HUMIDITE"
    localisation = "Champ Ouest"
    etat = "INACTIF"
} | ConvertTo-Json
Invoke-RestMethod -Uri "$GATEWAY_URL/capteurs" -Method Post -Body $body -ContentType "application/json" | Out-Null
Write-Host "  [OK] Cree"
Write-Host ""
# 2. Creer des parcelles
Write-Host "2. Creation de parcelles..."
Write-Host ""
Write-Host "  -> Parcelle Nord"
$body = @{
    nom = "Parcelle Nord"
    superficie = 1500.0
    seuilHumiditeMin = 30.0
    seuilHumiditeMax = 70.0
} | ConvertTo-Json
Invoke-RestMethod -Uri "$GATEWAY_URL/parcelles" -Method Post -Body $body -ContentType "application/json" | Out-Null
Write-Host "  [OK] Cree"
Write-Host "  -> Parcelle Sud"
$body = @{
    nom = "Parcelle Sud"
    superficie = 2000.0
    seuilHumiditeMin = 25.0
    seuilHumiditeMax = 65.0
} | ConvertTo-Json
Invoke-RestMethod -Uri "$GATEWAY_URL/parcelles" -Method Post -Body $body -ContentType "application/json" | Out-Null
Write-Host "  [OK] Cree"
Write-Host "  -> Parcelle Est"
$body = @{
    nom = "Parcelle Est"
    superficie = 1200.0
    seuilHumiditeMin = 35.0
    seuilHumiditeMax = 75.0
} | ConvertTo-Json
Invoke-RestMethod -Uri "$GATEWAY_URL/parcelles" -Method Post -Body $body -ContentType "application/json" | Out-Null
Write-Host "  [OK] Cree"
Write-Host ""
# 3. Creer des mesures
Write-Host "3. Creation de mesures..."
Write-Host ""
Write-Host "  -> Mesure pour capteur 1"
$body = @{
    capteurId = 1
    valeur = 45.5
    unite = "%"
} | ConvertTo-Json
Invoke-RestMethod -Uri "$GATEWAY_URL/mesures" -Method Post -Body $body -ContentType "application/json" | Out-Null
Write-Host "  [OK] Cree"
Write-Host "  -> Mesure pour capteur 1 (2eme)"
$body = @{
    capteurId = 1
    valeur = 42.3
    unite = "%"
} | ConvertTo-Json
Invoke-RestMethod -Uri "$GATEWAY_URL/mesures" -Method Post -Body $body -ContentType "application/json" | Out-Null
Write-Host "  [OK] Cree"
Write-Host "  -> Mesure pour capteur 2"
$body = @{
    capteurId = 2
    valeur = 38.7
    unite = "%"
} | ConvertTo-Json
Invoke-RestMethod -Uri "$GATEWAY_URL/mesures" -Method Post -Body $body -ContentType "application/json" | Out-Null
Write-Host "  [OK] Cree"
Write-Host "  -> Mesure pour capteur 3 (temperature)"
$body = @{
    capteurId = 3
    valeur = 22.5
    unite = "C"
} | ConvertTo-Json
Invoke-RestMethod -Uri "$GATEWAY_URL/mesures" -Method Post -Body $body -ContentType "application/json" | Out-Null
Write-Host "  [OK] Cree"
Write-Host "  -> Mesure pour capteur 1 (3eme)"
$body = @{
    capteurId = 1
    valeur = 40.1
    unite = "%"
} | ConvertTo-Json
Invoke-RestMethod -Uri "$GATEWAY_URL/mesures" -Method Post -Body $body -ContentType "application/json" | Out-Null
Write-Host "  [OK] Cree"
Write-Host ""
# 4. Verifier les donnees
Write-Host "4. Verification des donnees creees..."
Write-Host ""
Write-Host "  -> Capteurs:"
$capteurs = Invoke-RestMethod -Uri "$GATEWAY_URL/capteurs"
Write-Host "    Total: $($capteurs.Count) capteurs"
Write-Host "  -> Parcelles:"
$parcelles = Invoke-RestMethod -Uri "$GATEWAY_URL/parcelles"
Write-Host "    Total: $($parcelles.Count) parcelles"
Write-Host "  -> Mesures pour capteur 1:"
$mesures = Invoke-RestMethod -Uri "$GATEWAY_URL/mesures/capteur/1"
Write-Host "    Total: $($mesures.Count) mesures"
Write-Host ""
Write-Host "=========================================="
Write-Host "Donnees de test ajoutees avec succes!"
Write-Host "=========================================="
Write-Host ""
Write-Host "Ouvrez http://localhost:30420 pour voir les donnees dans le frontend"
Write-Host ""
