# Script de téléchargement et extraction des données Ameli depuis data.gouv.fr

param(
    [Parameter(Mandatory=$false)]
    [string]$Url = "",
    [Parameter(Mandatory=$false)]
    [switch]$Force = $false
)

$outputFile = "init_utf8.sql"

# Vérifier si le fichier existe déjà
if (Test-Path $outputFile) {
    $fileSize = (Get-Item $outputFile).Length / 1MB
    Write-Host "Le fichier $outputFile existe déjà ($([math]::Round($fileSize, 2)) MB)" -ForegroundColor Yellow
    
    # Si le fichier est très petit (< 1 MB), le supprimer automatiquement
    if ($fileSize -lt 1 -or $Force) {
        Write-Host "Suppression du fichier existant (trop petit ou mode force activé)..." -ForegroundColor Yellow
        Remove-Item $outputFile -Force
    } else {
        # Mode interactif uniquement si disponible
        try {
            $response = Read-Host "Voulez-vous le télécharger à nouveau? (O/N)"
            if ($response -ne "O" -and $response -ne "o") {
                Write-Host "Téléchargement annulé." -ForegroundColor Cyan
                exit 0
            }
            Remove-Item $outputFile -Force
        } catch {
            # Mode non-interactif : supprimer si très petit
            if ($fileSize -lt 10) {
                Write-Host "Mode non-interactif: suppression du fichier existant..." -ForegroundColor Yellow
                Remove-Item $outputFile -Force
            } else {
                Write-Host "Fichier existant conservé. Utilisez -Force pour forcer le téléchargement." -ForegroundColor Cyan
                exit 0
            }
        }
    }
}

if ($Url) {
    # URL fournie en paramètre
    $downloadUrl = $Url
    Write-Host "Téléchargement depuis l'URL fournie: $downloadUrl" -ForegroundColor Green
} elseif ($args.Count -gt 0) {
    # URL fournie comme argument positionnel
    $downloadUrl = $args[0]
    Write-Host "Téléchargement depuis l'URL fournie: $downloadUrl" -ForegroundColor Green
} else {
    # Essayer de trouver le dataset sur data.gouv.fr
    Write-Host "Recherche du dataset Ameli sur data.gouv.fr..." -ForegroundColor Yellow
    
    # Rechercher les datasets Ameli
    $searchUrl = "https://www.data.gouv.fr/api/1/datasets/?q=ameli&page_size=10"
    try {
        $searchResults = Invoke-RestMethod -Uri $searchUrl -Method Get
        Write-Host "Résultats de recherche trouvés" -ForegroundColor Cyan
        
        # Chercher un dataset avec un fichier SQL
        $foundDataset = $null
        foreach ($dataset in $searchResults.data) {
            $datasetDetail = Invoke-RestMethod -Uri "https://www.data.gouv.fr/api/1/datasets/$($dataset.id)/" -Method Get
            $sqlResource = $datasetDetail.resources | Where-Object { 
                $_.url -like "*.sql*" -or $_.format -eq "sql"
            } | Select-Object -First 1
            
            if ($sqlResource) {
                $foundDataset = $datasetDetail
                $downloadUrl = $sqlResource.url
                Write-Host "Dataset trouvé: $($datasetDetail.title)" -ForegroundColor Green
                break
            }
        }
        
        if (-not $foundDataset) {
            Write-Host "Aucun dataset SQL trouvé automatiquement." -ForegroundColor Yellow
            Write-Host "Veuillez fournir l'URL du fichier SQL à télécharger:" -ForegroundColor Yellow
            Write-Host "  .\setup.ps1 -Url 'https://...'" -ForegroundColor Cyan
            exit 1
        }
    } catch {
        Write-Host "Erreur lors de la recherche: $_" -ForegroundColor Red
        Write-Host "Veuillez fournir l'URL du fichier SQL à télécharger:" -ForegroundColor Yellow
        Write-Host "  .\setup.ps1 -Url 'https://...'" -ForegroundColor Cyan
        exit 1
    }
}

# Télécharger le fichier
Write-Host "`nTéléchargement en cours (cela peut prendre plusieurs minutes)..." -ForegroundColor Yellow
Write-Host "URL: $downloadUrl" -ForegroundColor Cyan

$tempZip = "ameli_temp.zip"

try {
    $ProgressPreference = 'SilentlyContinue'
    
    # Télécharger le fichier (ZIP ou SQL)
    if ($downloadUrl -like "*.zip*") {
        Write-Host "Téléchargement du fichier ZIP..." -ForegroundColor Yellow
        Invoke-WebRequest -Uri $downloadUrl -OutFile $tempZip -UseBasicParsing
        
        if (-not (Test-Path $tempZip)) {
            Write-Host "Erreur: Le fichier ZIP n'a pas été téléchargé" -ForegroundColor Red
            exit 1
        }
        
        Write-Host "Extraction du fichier ZIP..." -ForegroundColor Yellow
        $zipSize = (Get-Item $tempZip).Length / 1MB
        Write-Host "Taille du ZIP: $([math]::Round($zipSize, 2)) MB" -ForegroundColor Cyan
        
        # Extraire le ZIP
        Expand-Archive -Path $tempZip -DestinationPath "." -Force
        
        # Chercher le fichier SQL dans l'extraction
        $sqlFiles = Get-ChildItem -Path "." -Filter "*.sql" -Recurse | Where-Object { $_.FullName -notlike "*\test-*" -and $_.FullName -notlike "*\fix-*" }
        
        if ($sqlFiles.Count -gt 0) {
            $sqlFile = $sqlFiles | Select-Object -First 1
            Write-Host "Fichier SQL trouvé: $($sqlFile.Name)" -ForegroundColor Green
            Copy-Item -Path $sqlFile.FullName -Destination $outputFile -Force
            Write-Host "Fichier copié vers: $outputFile" -ForegroundColor Cyan
        } else {
            Write-Host "Aucun fichier SQL trouvé dans l'archive" -ForegroundColor Red
            Remove-Item $tempZip -ErrorAction SilentlyContinue
            exit 1
        }
        
        # Nettoyer le fichier ZIP temporaire
        Remove-Item $tempZip -ErrorAction SilentlyContinue
        
        # Nettoyer le dossier d'extraction si nécessaire
        $extractedDirs = Get-ChildItem -Path "." -Directory | Where-Object { $_.Name -like "ameli*" -or $_.Name -like "data*" }
        foreach ($dir in $extractedDirs) {
            Write-Host "Suppression du dossier temporaire: $($dir.Name)" -ForegroundColor Yellow
            Remove-Item -Path $dir.FullName -Recurse -Force -ErrorAction SilentlyContinue
        }
        
    } else {
        # Téléchargement direct d'un fichier SQL
        Write-Host "Téléchargement du fichier SQL..." -ForegroundColor Yellow
        Invoke-WebRequest -Uri $downloadUrl -OutFile $outputFile -UseBasicParsing
    }
    
    if (Test-Path $outputFile) {
        Write-Host "`nTéléchargement terminé!" -ForegroundColor Green
        $fileSize = (Get-Item $outputFile).Length / 1MB
        Write-Host "Taille du fichier: $([math]::Round($fileSize, 2)) MB" -ForegroundColor Cyan
    } else {
        Write-Host "Erreur: Le fichier SQL n'a pas été créé" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "Erreur lors du téléchargement: $_" -ForegroundColor Red
    Remove-Item $tempZip -ErrorAction SilentlyContinue
    exit 1
}

Write-Host "`nLes données sont prêtes. Vous pouvez maintenant lancer:" -ForegroundColor Green
Write-Host "  .\start.ps1" -ForegroundColor Cyan
