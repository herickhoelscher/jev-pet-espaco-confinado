# Laboratorio Maned com varias maquinas

Controlador Linux com o toolchain Maned 0.4.3 e workers Bark (rex, bob e xlm) em VMs QEMU,
numa rede local propria (10.0.0.0/24). Todo o calculo esta em `.mnd`; os scripts de shell e
Python daqui so montam a rede e ligam as maquinas.

| Pasta ou arquivo | O que tem |
|---|---|
| `INSTALAR_E_RODAR.bat` | instala tudo no Ubuntu (WSL2) deste PC e roda os 13 casos |
| `APRESENTAR.bat` | sobe o laboratorio com a tela de cada worker numa janela e roda os casos um a um |
| `casos/` | os 12 programas `.mnd`, `rodar_todos.sh` (roda e confere os 13 casos) e `apresentar.sh` (caso a caso) |
| `lab/` | `instalar_wsl.sh`, `subir_lab.sh`, `parar_lab.sh`, `apresentar_wsl.sh`, `dnsmasq.conf`, `digitar_na_vm.py`, `foto_da_tela.py`, `bark.env.exemplo` |
| `saidas/` | a saida real de cada caso, o status do worker XLM-R e os logs seriais de rex, bob e xlm |
| `telas/` | a tela de cada worker (rex, bob, xlm) |
| `saidas_pc/` | criada pelo `INSTALAR_E_RODAR.bat`: o registro da instalacao e as saidas da rodada no seu PC |

## Rodar no seu PC (Windows)

1. **Ligue a virtualizacao na BIOS** (so precisa uma vez). ASUS TUF B450M: tecla Del no boot,
   F7 (Advanced Mode), Advanced > CPU Configuration > SVM Mode = Enabled, F10 para salvar.
   Sem isso o Ubuntu (WSL2) nao liga: ele mostra "verifique se a virtualizacao esta habilitada no BIOS".
2. **Clique duas vezes em `INSTALAR_E_RODAR.bat`.** Ele usa o Ubuntu 22.04 do WSL e nao pede senha:
   as etapas de administrador rodam com `wsl -u root`. A primeira rodada baixa os pacotes do QEMU e
   as imagens da Maned. No fim deve aparecer `RESULTADO: todos os casos passaram`.
3. **Para apresentar, clique duas vezes em `APRESENTAR.bat`.** Abre uma janela com a tela de cada
   worker e mostra caso por caso: o codigo, Enter para rodar, Enter para o proximo.
   Se as janelas nao abrirem, os casos rodam do mesmo jeito, sem elas.

Para desligar o laboratorio, no Ubuntu: `sudo bash ~/maned-lang-docs/laboratorio/lab/parar_lab.sh`.

## Rodar na mao, no Ubuntu

```sh
cd "/mnt/c/caminho/da/pasta/laboratorio"         # a pasta deste repositorio, vista pelo Ubuntu
bash lab/instalar_wsl.sh                       # instala, copia para ~/maned-lang-docs e roda tudo
cd ~/maned-lang-docs/laboratorio
bash casos/rodar_todos.sh                      # roda e confere os 13 casos de novo
bash casos/apresentar.sh 04 07 10              # modo apresentacao, so os casos escolhidos
```

## Memoria

rex e bob tem 1 GB cada como limite, mas usam uns 70 MB na pratica; o padrao do WSL basta.
O worker XLM-R (System One) precisa de uma VM de 8 GB (o minimo que passa na checagem de memoria):
suba com `XLM=1 RAM_XLM=8192` e aumente a memoria do WSL em `%UserProfile%\.wslconfig`
(`[wsl2]` / `memory=12GB`). Isso pede um PC com 16 GB (apertado) ou 32 GB (folgado).

A documentacao completa, com codigo, saidas e explicacao de cada caso, esta no documento
"Maned na pratica: laboratorio com varias maquinas".
