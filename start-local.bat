@echo off
echo ==========================================
echo Iniciando Ambiente Docker - LOCAL/DESA
echo ==========================================

docker info >nul 2>&1
if errorlevel 1 (
    echo ERROR: Docker no esta corriendo. Por favor inicia Docker Desktop.
    pause
    exit /b 1
)

echo.
echo Levantando servicios...
docker-compose up -d

echo.
echo Esperando a que los servicios esten listos...
timeout /t 10 /nobreak >nul

echo.
echo Verificando estado de servicios...
docker-compose ps

echo.
echo ==========================================
echo Ambiente LOCAL/DESA iniciado!
echo ==========================================
echo.
echo URLs disponibles:
echo   - Kafka UI:       http://localhost:8090
echo   - Kafka Broker:   localhost:9092
echo   - PostgreSQL:     localhost:5432
echo.
echo Conexion PostgreSQL:
echo   - Host:           localhost
echo   - Puerto:         5432
echo   - Base de datos:  dev
echo   - Usuario:        svbo_user
echo   - Password:       svbo_password
echo.
echo Comandos utiles:
echo   - Ver logs:       docker-compose logs -f
echo   - Detener:        stop.bat
echo   - Eliminar todo:  docker-compose down -v
echo.
pause
