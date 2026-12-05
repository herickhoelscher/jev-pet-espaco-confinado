@echo off
rem Painel ao vivo do laboratorio: as 3 VMs e o caminho de cada conta, em http://localhost:8809
rem Se a rex e o bob nao responderem, sobe o laboratorio antes (o JEV_ABRIR.bat tambem sobe as VMs).
rem Deixe esta janela aberta enquanto usa o painel; para fechar, feche a janela.
setlocal
title Laboratorio Maned - painel ao vivo
set "AQUI=%~dp0."
set "WSL=wsl.exe -d Ubuntu-22.04"
%WSL% -- true >nul 2>&1 || set "WSL=wsl.exe"

%WSL% -- bash -c "curl -s -m 2 http://10.0.0.21:4780/api/status >/dev/null && curl -s -m 2 http://10.0.0.22:4780/api/status >/dev/null"
if errorlevel 1 (
  echo A rex e o bob nao responderam: subindo o laboratorio...
  %WSL% -u root --cd "%AQUI%" -- bash lab/instalar_wsl.sh subir
)
rem o painel le os logs seriais das VMs, que o QEMU (root) cria so para o root ler
%WSL% -u root -- bash -c "chmod -f a+r $(getent passwd 1000 | cut -d: -f6)/maned-lang-docs/laboratorio/lab/estado/*-serial.log"
rem se o painel ja estava aberto (outra janela), fecha o antigo antes de abrir o novo
%WSL% -- pkill -f "python3 lab/painel.py" >nul 2>&1
start "" cmd /c "timeout /t 3 >nul & start http://localhost:8809"
%WSL% --cd "%AQUI%" -- python3 lab/painel.py
pause
