#!/bin/bash

echo "=========================================="
echo "Iniciando Ambiente Docker - LOCAL/DESA"
echo "=========================================="

if ! docker info > /dev/null 2>&1; then
    echo "ERROR: Docker no está corriendo. Por favor inicia Docker Desktop."
    exit 1
fi

echo ""
echo "Levantando servicios..."
docker-compose up -d

echo ""
echo "Esperando a que los servicios estén listos..."
sleep 10

echo ""
echo "Verificando estado de servicios..."
docker-compose ps

echo ""
echo "=========================================="
echo "Ambiente LOCAL/DESA iniciado!"
echo "=========================================="
echo ""
echo "URLs disponibles:"
echo "  - Kafka UI:       http://localhost:8090"
echo "  - Kafka Broker:   localhost:9092"
echo "  - PostgreSQL:     localhost:5432 (db: dev, user: svbo_user)"
echo ""
echo "Comandos utiles:"
echo "  - Ver logs:       docker-compose logs -f"
echo "  - Detener:        ./stop.sh"
echo "  - Eliminar todo:  docker-compose down -v"
echo ""
