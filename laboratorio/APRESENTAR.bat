@echo off
rem Sobe o laboratorio com uma janela para a tela de cada worker e roda os casos um a um.
rem Rode antes o INSTALAR_E_RODAR.bat pelo menos uma vez.
setlocal
title Laboratorio Maned - apresentacao
set "AQUI=%~dp0."
set "WSL=wsl.exe -d Ubuntu-22.04"
%WSL% -- true >nul 2>&1 || set "WSL=wsl.exe"
%WSL% -u root --cd "%AQUI%" -- env TELA=1 bash lab/instalar_wsl.sh subir
%WSL% --cd "%AQUI%" -- bash lab/instalar_wsl.sh apresentar %*
pause
