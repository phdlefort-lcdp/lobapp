# Script de test de connexion PostgreSQL

param(
    [string]$Host = "localhost",
    [int]$Port = 5433
)

$containerName = "ameli_postgres"
$database = "ameli"
$user = "postgres"

Write-Host "Test de connexion à PostgreSQL..." -ForegroundColor Yellow
Write-Host "Host: $Host" -ForegroundColor Cyan
Write-Host "Port: $Port" -ForegroundColor Cyan
Write-Host "Database: $database" -ForegroundColor Cyan
Write-Host ""

# Test depuis le conteneur Docker (méthode recommandée)
Write-Host "Test depuis le conteneur Docker..." -ForegroundColor Yellow
$containerRunning = docker ps --filter "name=$containerName" --format "{{.Names}}"
if ($containerRunning) {
    docker exec $containerName psql -U $user -d $database -c "SELECT 'Connexion OK' as status, current_database() as database, current_user as user, version() as version;"
} else {
    Write-Host "Le conteneur $containerName n'est pas en cours d'exécution." -ForegroundColor Red
    Write-Host "Démarrez-le avec: .\start.ps1" -ForegroundColor Yellow
}

# Test avec psql local si disponible
if (Get-Command psql -ErrorAction SilentlyContinue) {
    Write-Host "`nTest avec psql local..." -ForegroundColor Yellow
    $env:PGPASSWORD = "postgres"
    psql -h $Host -p $Port -U $user -d $database -c "SELECT 'Connexion locale OK' as status;" 2>&1
} else {
    Write-Host "`npsql n'est pas installé localement. Utilisez le test depuis le conteneur ci-dessus." -ForegroundColor Yellow
}
