$ErrorActionPreference = "Stop"

Write-Host "1. Creando estructura de directorios locales..." -ForegroundColor Cyan
$carpetas = @(
    "etc",
    "var",
    "custom-plugins",
    "nagiosgraph\etc",
    "nagiosgraph\var",
    "mibs",
    "apache",
    "backups"
)

foreach ($carpeta in $carpetas) {
    if (-not (Test-Path $carpeta)) {
        New-Item -ItemType Directory -Path $carpeta | Out-Null
    }
}

Write-Host "2. Verificando archivo .env..." -ForegroundColor Cyan
if (-not (Test-Path ".env")) {
    "NAGIOSADMIN_PASS=nagios" | Out-File -FilePath ".env" -Encoding ascii
    Write-Host "[AVISO] Se ha creado un archivo .env con la password por defecto (nagios)." -ForegroundColor Yellow
}

Write-Host "3. Inicializando configuracion base de Apache..." -ForegroundColor Cyan
$archivosApache = Get-ChildItem -Path ".\apache" -Force
if ($archivosApache.Count -eq 0) {
    Write-Host "Extrayendo configuracion original de Apache desde la imagen..."
    $tempId = docker create jasonrivers/nagios:latest
    docker cp "${tempId}:/etc/apache2/sites-enabled/." ".\apache\"
    docker rm $tempId | Out-Null
    Write-Host "[OK] Configuracion de Apache extraida correctamente." -ForegroundColor Green
} else {
    Write-Host "[INFO] La carpeta .\apache ya contiene archivos. Se omite la extraccion." -ForegroundColor Gray
}

Write-Host "4. Levantando los servicios con Docker Compose..." -ForegroundColor Cyan
docker compose up -d

Write-Host "[LISTO] Despliegue completado. Nagios estara disponible en breve en http://localhost:18080" -ForegroundColor Green