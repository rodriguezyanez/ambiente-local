@echo off
echo ==========================================
echo Deteniendo Ambiente Docker - LOCAL/DESA
echo ==========================================

echo.
echo Como deseas detener?
echo 1) Solo DETENER (datos persisten)
echo 2) DETENER y ELIMINAR contenedores (datos persisten)
echo 3) LIMPIAR TODO (elimina contenedores + datos)
set /p action_option="Selecciona una opcion (1-3): "

echo.

if "%action_option%"=="1" (
    echo Deteniendo servicios...
    docker-compose stop
    echo Ambiente detenido. Datos persisten.
) else if "%action_option%"=="2" (
    echo Deteniendo y eliminando contenedores...
    docker-compose down
    echo Contenedores eliminados. Datos persisten.
) else if "%action_option%"=="3" (
    echo LIMPIANDO TODO...
    docker-compose down -v
    echo Ambiente y datos completamente eliminados.
) else (
    echo Opcion invalida
    pause
    exit /b 1
)

echo.
echo Recordatorio:
echo   stop       = Detiene, datos persisten
echo   down       = Elimina contenedores, datos persisten
echo   down -v    = Elimina TODO (contenedores + datos)
echo.
pause
