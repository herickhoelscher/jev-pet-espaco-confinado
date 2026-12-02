@echo off
rem Mede os vetores do XLM-R dos chamados do corpus e das descricoes candidatas (resultados\vetores).
rem Precisa do worker XLM-R pronto (rode antes o JEV_INSTALAR_E_RODAR.bat ou o JEV_ABRIR.bat).
setlocal
title Jev - vetores
set "AQUI=%~dp0."
set "WSL=wsl.exe -d Ubuntu-22.04"
%WSL% -- true >nul 2>&1 || set "WSL=wsl.exe"
%WSL% --cd "%AQUI%" -- bash jev_wsl.sh vetores
exit /b 0
