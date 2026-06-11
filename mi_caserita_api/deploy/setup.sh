#!/bin/bash
set -e

PROJECT_DIR="/opt/micaserita"

echo "======================================"
echo "  Mi Caserita — Setup en servidor"
echo "======================================"

echo "→ Creando directorio del proyecto..."
mkdir -p $PROJECT_DIR/data $PROJECT_DIR/uploads
chmod 755 $PROJECT_DIR/uploads
cd $PROJECT_DIR

echo "→ Descargando imagen de Docker Hub..."
docker pull oscar19ct/micaserita-api:latest

echo "→ Arrancando contenedor..."
docker compose -f docker-compose.server.yml up -d

echo "→ Esperando inicio de la API (20 segundos)..."
sleep 20

echo "→ Verificando health check..."
if curl -sf http://127.0.0.1:8002/ > /dev/null; then
    echo "   API responde en :8002 ✓"
else
    echo "   ERROR: La API no responde"
    docker logs micaserita-api --tail 30
    exit 1
fi

echo ""
echo "======================================"
echo "  Deploy completado!"
echo "  API en: http://161.132.52.91:8002"
echo "======================================"
echo ""
echo "→ Para poblar con datos de prueba (solo primera vez):"
echo "   docker exec micaserita-api python seed.py"
echo ""
echo "→ Para actualizar:"
echo "   docker pull oscar19ct/micaserita-api:latest"
echo "   docker compose -f docker-compose.server.yml up -d"
echo ""
