#!/usr/bin/env bash
set -e

echo "1. Creando estructura de directorios locales..."
mkdir -p etc var custom-plugins nagiosgraph/etc nagiosgraph/var mibs apache backups

echo "2. Verificando archivo .env..."
if [ ! -f .env ]; then
    echo "NAGIOSADMIN_PASS=CambiaEstaPasswordSegura123!" > .env
    echo "⚠️  Se ha creado un archivo .env por defecto. Recuerda cambiar NAGIOSADMIN_PASS."
fi

echo "3. Inicializando configuración base de Apache (si está vacía)..."
if [ -z "$(ls -A ./apache)" ]; then
    echo "Extrayendo configuración original de Apache desde la imagen..."
    docker run --rm --entrypoint /bin/sh jasonrivers/nagios:latest \
        -c "tar -C /etc/apache2/sites-enabled -cf - ." | tar -C ./apache -xf -
    echo "✅ Configuración de Apache extraída correctamente."
else
    echo "ℹ️  La carpeta ./apache ya contiene archivos. Se omite la extracción."
fi

echo "4. Levantando los servicios con Docker Compose..."
docker compose up -d

echo "🚀 Despliegue completado. Nagios estará disponible en breve en http://localhost:18080"