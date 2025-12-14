# Script de démarrage simple pour PostgreSQL Docker

Write-Host "Démarrage de PostgreSQL avec Docker Compose..." -ForegroundColor Green

docker-compose up -d

Write-Host "`nAttente du démarrage de PostgreSQL..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

Write-Host "`nÉtat du conteneur:" -ForegroundColor Cyan
docker ps --filter "name=ameli_postgres" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

Write-Host "`nPour vous connecter:" -ForegroundColor Green
Write-Host "  .\query.ps1" -ForegroundColor Cyan
Write-Host "  ou" -ForegroundColor Cyan
Write-Host "  docker exec -it ameli_postgres psql -U postgres -d ameli" -ForegroundColor Cyan
