@echo off
rem Instala e roda o laboratorio Maned no Ubuntu (WSL2) deste PC. Nao pede senha:
rem as fases que precisam de administrador rodam com "wsl -u root".
rem Pre-requisito: virtualizacao (SVM Mode) ligada na BIOS.
setlocal
title Laboratorio Maned - instalacao
set "AQUI=%~dp0."
set "WSL=wsl.exe -d Ubuntu-22.04"
%WSL% -- true >nul 2>&1 || set "WSL=wsl.exe"
%WSL% -- true >nul 2>&1 || goto :sem_wsl

echo Instalando e rodando o laboratorio Maned no Ubuntu. Leva alguns minutos.
echo.
%WSL% -u root --cd "%AQUI%" -- bash lab/instalar_wsl.sh pacotes || goto :falhou
%WSL% --cd "%AQUI%" -- bash lab/instalar_wsl.sh usuario || goto :falhou
%WSL% -u root --cd "%AQUI%" -- bash lab/instalar_wsl.sh subir || goto :falhou
%WSL% --cd "%AQUI%" -- bash lab/instalar_wsl.sh rodar
%WSL% -u root --cd "%AQUI%" -- bash lab/instalar_wsl.sh fotos
echo.
echo O registro completo e as saidas estao em laboratorio\saidas_pc
pause
exit /b 0

:falhou
echo.
echo A instalacao parou com erro. Veja laboratorio\saidas_pc\instalacao.log
pause
exit /b 1

:sem_wsl
echo.
echo O Ubuntu (WSL2) nao conseguiu ligar.
echo Quase sempre e a virtualizacao desligada na BIOS. Para ligar:
echo   1. Reinicie o PC e aperte Del durante o boot.
echo   2. F7 (Advanced Mode) ^> Advanced ^> CPU Configuration ^> SVM Mode = Enabled.
echo   3. F10 para salvar e reiniciar. Depois rode este arquivo de novo.
echo.
pause
exit /b 1
