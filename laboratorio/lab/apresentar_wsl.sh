#!/usr/bin/env bash
# Para usar na mao, dentro do Ubuntu (pede a senha do sudo): sobe o laboratorio com uma janela
# por worker e entra no modo apresentacao. O APRESENTAR.bat faz o mesmo sem pedir senha.
set -euo pipefail
cd "$(dirname "$0")"
sudo env TELA=1 bash instalar_wsl.sh subir
bash instalar_wsl.sh apresentar "$@"
