@echo off
echo Iniciando ExtraccionLab...
call venv\Scripts\activate.bat
start "" http://localhost:8000
python -m extraccion_lab.main
pause
