#!/bin/bash

echo "=========================================="
echo "Deteniendo Ambiente Docker - LOCAL/DESA"
echo "=========================================="

echo ""
echo "Como deseas detener?"
echo "1) Solo DETENER (datos persisten)"
echo "2) DETENER y ELIMINAR contenedores (datos persisten)"
echo "3) LIMPIAR TODO (elimina contenedores + datos)"
read -p "Selecciona una opcion (1-3): " action_option

echo ""

case $action_option in
    1)
        echo "Deteniendo servicios..."
        docker-compose stop
        echo "Ambiente detenido. Datos persisten."
        ;;
    2)
        echo "Deteniendo y eliminando contenedores..."
        docker-compose down
        echo "Contenedores eliminados. Datos persisten."
        ;;
    3)
        echo "LIMPIANDO TODO..."
        docker-compose down -v
        echo "Ambiente y datos completamente eliminados."
        ;;
    *)
        echo "Opcion invalida"
        exit 1
        ;;
esac

echo ""
echo "Recordatorio:"
echo "  stop       = Detiene, datos persisten"
echo "  down       = Elimina contenedores, datos persisten"
echo "  down -v    = Elimina TODO (contenedores + datos)"
echo ""
