#!/usr/bin/env bash

set -euo pipefail

# Generar certificados TLS locales si todavía no existen. La CA no se importa
# automáticamente en ningún almacén de confianza.
echo "Comprobando certificados TLS locales..."
bash scripts/linux-macos/generate-certs.sh

# Generar .env si no existe
if [[ ! -f .env ]]; then
  echo "Creando .env a partir de la plantilla .env.example..."
  cp .env.example .env
fi

# Levantar la aplicación con Docker Compose (rebuild)
echo "Levantando stack con Docker Compose..."
docker compose up --build -d

# Esperar a que Keycloak esté listo
echo "Esperando a que Keycloak esté listo..."
until curl -s http://localhost:8080 > /dev/null; do
  sleep 2
done

# Ejecutar bootstrap de Keycloak
echo "Ejecutando bootstrap de Keycloak..."
bash scripts/linux-macos/keycloak-bootstrap.sh

echo "Despliegue completado. Acceda a https://vincula-up.local"

