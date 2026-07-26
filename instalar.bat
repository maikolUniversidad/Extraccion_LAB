@echo off
echo ================================================
echo   ExtraccionLab - Instalacion en Windows
echo ================================================
echo.

:: Verificar Python
python --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: Python no encontrado. Instala Python 3.11+ desde https://python.org
    pause & exit /b 1
)

:: Crear entorno virtual
if not exist "venv" (
    echo Creando entorno virtual...
    python -m venv venv
)

:: Activar y instalar
call venv\Scripts\activate.bat
echo Instalando dependencias...
pip install --upgrade pip
pip install -r requirements.txt

:: Crear estructura de datos
if not exist "data\raw"       mkdir data\raw
if not exist "data\processed" mkdir data\processed
if not exist "data\vectors"   mkdir data\vectors
if not exist "logs"           mkdir logs

:: Copiar .env
if not exist ".env" (
    copy .env.example .env
    echo Archivo .env creado. Revisa y ajusta si es necesario.
)

echo.
echo ================================================
echo   Instalacion completada!
echo   Para iniciar: ejecuta iniciar.bat
echo ================================================
pause
