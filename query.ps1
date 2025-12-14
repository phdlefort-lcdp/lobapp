# Script pour exécuter des requêtes SQL sur la base de données Ameli

param(
    [Parameter(Mandatory=$false)]
    [string]$Query = "",
    
    [Parameter(Mandatory=$false)]
    [string]$File = ""
)

$containerName = "ameli_postgres"
$dbName = "ameli"
$user = "postgres"

if ($File) {
    # Exécuter un fichier SQL
    Write-Host "Exécution du fichier SQL: $File" -ForegroundColor Yellow
    Get-Content $File | docker exec -i $containerName psql -U $user -d $dbName
} elseif ($Query) {
    # Exécuter une requête directe
    Write-Host "Exécution de la requête..." -ForegroundColor Yellow
    echo $Query | docker exec -i $containerName psql -U $user -d $dbName
} else {
    # Mode interactif
    Write-Host "Connexion à la base de données Ameli..." -ForegroundColor Green
    Write-Host "Pour quitter, tapez \q" -ForegroundColor Cyan
    docker exec -it $containerName psql -U $user -d $dbName
}

