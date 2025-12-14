# Script d'arrêt pour PostgreSQL Docker

Write-Host "Arrêt de PostgreSQL..." -ForegroundColor Yellow

docker-compose down

Write-Host "PostgreSQL arrêté." -ForegroundColor Green
