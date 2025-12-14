# Script de démarrage complet pour PostgreSQL Docker avec données Ameli

param(
    [Parameter(Mandatory=$false)]
    [string]$DataUrl = "http://data.senat.fr/data/ameli/ameli.zip",
    [Parameter(Mandatory=$false)]
    [switch]$SkipDownload = $false,
    [Parameter(Mandatory=$false)]
    [switch]$Force = $false
)

$outputFile = "init_utf8.sql"

# Vérifier si le fichier SQL existe
if (-not (Test-Path $outputFile) -or $Force) {
    if ($SkipDownload) {
        Write-Host "Le fichier $outputFile n'existe pas et le téléchargement est désactivé." -ForegroundColor Red
        Write-Host "Utilisez: .\start.ps1 -DataUrl 'http://...' pour télécharger les données" -ForegroundColor Yellow
        exit 1
    }
    
    Write-Host "Le fichier $outputFile n'existe pas. Téléchargement des données..." -ForegroundColor Yellow
    Write-Host "URL: $DataUrl" -ForegroundColor Cyan
    
    # Appeler le script setup.ps1
    if ($Force) {
        & ".\setup.ps1" -Url $DataUrl -Force
    } else {
        & ".\setup.ps1" -Url $DataUrl
    }
    
    if (-not (Test-Path $outputFile)) {
        Write-Host "Erreur: Le fichier $outputFile n'a pas été créé" -ForegroundColor Red
        exit 1
    }
} else {
    $fileSize = (Get-Item $outputFile).Length / 1MB
    if ($fileSize -lt 1) {
        Write-Host "Le fichier $outputFile existe mais est trop petit ($([math]::Round($fileSize, 2)) MB). Téléchargement..." -ForegroundColor Yellow
        & ".\setup.ps1" -Url $DataUrl -Force
    } else {
        Write-Host "Le fichier $outputFile existe déjà ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Green
    }
}

# Arrêter et supprimer les conteneurs existants
Write-Host "`nArrêt des conteneurs existants..." -ForegroundColor Yellow
docker-compose down -v 2>&1 | Out-Null

# Démarrer PostgreSQL avec Docker Compose
Write-Host "`nDémarrage de PostgreSQL avec Docker Compose..." -ForegroundColor Green
docker-compose up -d

if ($LASTEXITCODE -ne 0) {
    Write-Host "Erreur lors du démarrage de Docker Compose" -ForegroundColor Red
    exit 1
}

Write-Host "`nAttente du démarrage de PostgreSQL (cela peut prendre quelques minutes pour l'importation des données)..." -ForegroundColor Yellow

# Attendre que le conteneur soit prêt
$maxWait = 300 # 5 minutes maximum
$waited = 0
$containerReady = $false

while ($waited -lt $maxWait -and -not $containerReady) {
    Start-Sleep -Seconds 5
    $waited += 5
    
    $containerStatus = docker ps --filter "name=ameli_postgres" --format "{{.Status}}" 2>&1
    if ($containerStatus -like "*healthy*" -or $containerStatus -like "*Up*") {
        $containerReady = $true
        Write-Host "." -NoNewline -ForegroundColor Green
    } else {
        Write-Host "." -NoNewline -ForegroundColor Yellow
    }
}

Write-Host "`n`nÉtat du conteneur:" -ForegroundColor Cyan
docker ps --filter "name=ameli_postgres" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

# Vérifier que la base de données est accessible
Write-Host "`nVérification de la base de données..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

try {
    $tableCount = docker exec ameli_postgres psql -U postgres -d ameli -t -c "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'public';" 2>&1
    $tableCount = $tableCount.Trim()
    
    if ($tableCount -match '^\d+$' -and [int]$tableCount -gt 0) {
        Write-Host "✓ Base de données prête avec $tableCount tables" -ForegroundColor Green
    } else {
        Write-Host "⚠ La base de données est en cours d'initialisation..." -ForegroundColor Yellow
        Write-Host "  Les tables peuvent prendre quelques minutes supplémentaires à être créées." -ForegroundColor Yellow
    }
} catch {
    Write-Host "⚠ Impossible de vérifier les tables pour le moment" -ForegroundColor Yellow
}

Write-Host "`nPour vous connecter:" -ForegroundColor Green
Write-Host "  .\query.ps1" -ForegroundColor Cyan
Write-Host "  ou" -ForegroundColor Cyan
Write-Host "  docker exec -it ameli_postgres psql -U postgres -d ameli" -ForegroundColor Cyan
