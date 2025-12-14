# Script PowerShell pour corriger les problèmes d'encodage dans la base de données Ameli
# Ce script exécute le script SQL de correction d'encodage

param(
    [switch]$DryRun = $false,
    [switch]$VerifyOnly = $false
)

$containerName = "ameli_postgres"
$dbName = "ameli"
$user = "postgres"
$scriptFile = "fix-encoding.sql"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Correction des problèmes d'encodage" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $scriptFile)) {
    Write-Host "Erreur: Le fichier $scriptFile n'existe pas!" -ForegroundColor Red
    exit 1
}

# Vérifier que le conteneur est en cours d'exécution
$containerRunning = docker ps --filter "name=$containerName" --format "{{.Names}}"
if (-not $containerRunning) {
    Write-Host "Erreur: Le conteneur $containerName n'est pas en cours d'exécution!" -ForegroundColor Red
    Write-Host "Démarrez-le avec: docker start $containerName" -ForegroundColor Yellow
    exit 1
}

if ($VerifyOnly) {
    Write-Host "Mode vérification uniquement - comptage des problèmes d'encodage..." -ForegroundColor Yellow
    Write-Host ""
    
    $verifyQuery = @"
-- Compter les lignes avec des problèmes d'encodage
SELECT 
    'sen_ameli' as table_name,
    COUNT(*) as rows_with_issues
FROM sen_ameli
WHERE nomuse ~ 'ï¿½' OR prenomuse ~ 'ï¿½' OR COALESCE(nomtec, '') ~ 'ï¿½'
UNION ALL
SELECT 
    'amdsen',
    COUNT(*)
FROM amdsen
WHERE COALESCE(nomuse, '') ~ 'ï¿½' OR COALESCE(prenomuse, '') ~ 'ï¿½'
UNION ALL
SELECT 
    'com_ameli',
    COUNT(*)
FROM com_ameli
WHERE COALESCE(lib, '') ~ 'ï¿½' OR COALESCE(lil, '') ~ 'ï¿½'
UNION ALL
SELECT 
    'grppol_ameli',
    COUNT(*)
FROM grppol_ameli
WHERE COALESCE(libcou, '') ~ 'ï¿½' OR COALESCE(lilcou, '') ~ 'ï¿½'
ORDER BY rows_with_issues DESC;
"@
    
    Write-Host "Exécution de la vérification..." -ForegroundColor Yellow
    echo $verifyQuery | docker exec -i $containerName psql -U $user -d $dbName
    exit 0
}

if ($DryRun) {
    Write-Host "Mode DRY RUN - Aucune modification ne sera effectuée" -ForegroundColor Yellow
    Write-Host "Le script affichera uniquement ce qui serait corrigé" -ForegroundColor Yellow
    Write-Host ""
}

Write-Host "ATTENTION: Cette opération va modifier les données de la base!" -ForegroundColor Red
Write-Host "Assurez-vous d'avoir une sauvegarde avant de continuer." -ForegroundColor Red
Write-Host ""

$confirmation = Read-Host "Voulez-vous continuer? (oui/non)"
if ($confirmation -ne "oui" -and $confirmation -ne "o" -and $confirmation -ne "yes" -and $confirmation -ne "y") {
    Write-Host "Opération annulée." -ForegroundColor Yellow
    exit 0
}

Write-Host ""
Write-Host "Exécution du script de correction..." -ForegroundColor Green
Write-Host "Cela peut prendre plusieurs minutes selon la taille de la base..." -ForegroundColor Yellow
Write-Host ""

$startTime = Get-Date

# Exécuter le script SQL
Get-Content $scriptFile | docker exec -i $containerName psql -U $user -d $dbName

$endTime = Get-Date
$duration = $endTime - $startTime

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "Correction terminée!" -ForegroundColor Green
Write-Host "Durée: $($duration.TotalSeconds) secondes" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

Write-Host "Vérification des résultats..." -ForegroundColor Yellow
Write-Host "Vous pouvez exécuter: .\fix-encoding.ps1 -VerifyOnly" -ForegroundColor Cyan
Write-Host "pour vérifier s'il reste des problèmes d'encodage." -ForegroundColor Cyan
