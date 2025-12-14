$response = Invoke-RestMethod -Uri "https://www.data.gouv.fr/api/1/datasets/35253631-23d5-4237-b20b-d485ae3ee716/"
$response | ConvertTo-Json -Depth 5 | Out-File -FilePath "api-response.json" -Encoding utf8
Write-Host "Réponse sauvegardée dans api-response.json"
$response
