# Jev: triagem de chamados de TI com a Maned

Trabalho da pós sobre a linguagem **Maned** (dataflow só com inteiros, de Fabiano Dicheti).
O repositório tem duas partes, que andam juntas:

| Pasta | O que é |
|---|---|
| [`jev-chamados-ti/`](jev-chamados-ti/README.md) | **O Jev**: o tutorial System One da Maned adaptado para classificar chamados de TI do colégio em **urgente**, **rotina** ou **segurança**. Python + programas `.mnd`, com interface web. |
| [`laboratorio/`](laboratorio/README.md) | **O laboratório**: um controlador e três workers Bark (rex, bob e xlm) em máquinas virtuais QEMU, e 13 casos `.mnd` que mostram a Maned distribuindo cálculo entre máquinas. O worker **xlm** roda o modelo XLM-R que o Jev usa. |

## Como o Jev funciona

1. Chega um chamado (texto).
2. A **memória** (`01_lookup.mnd`) procura chamados parecidos que já aprendeu e responde em cerca de 0,2 s quando conhece.
3. Quando não tem confiança, o **XLM-R** (`02_xlm_classify.mnd`, no worker xlm) compara o chamado com as descrições das categorias e escolhe a mais parecida.
4. A resposta do XLM-R **ensina a memória** (`03_record.mnd`). Cada resposta sai com um nível: `auto`, `verify` ou `review`.

## Resultado (PC com Ryzen 5 5500, 02/12/2026)

| Passada | Chamados | Acerto do XLM-R | Acerto da resposta | Tempo médio |
|---|---|---|---|---|
| 1ª, memória vazia | 108 | 87,9% | 89,8% | 615 ms |
| 2ª, os mesmos | 108 | 87,9% | 88,8% | 260 ms |
| Variações | 36 | 86,1% | 88,8% | 251 ms |
| Inéditos | 36 | 77,7% | 80,5% | 531 ms |

As quatro checagens do tutorial passaram. Detalhes, ajustes e problemas resolvidos: [`jev-chamados-ti/README.md`](jev-chamados-ti/README.md).

## Rodar no Windows

Precisa de: Windows 10 ou 11 com WSL2 e Ubuntu 22.04, virtualização ligada na BIOS (SVM ou VT-x),
16 GB de RAM (o worker XLM-R usa 8 GB), uns 5 GB livres e internet na primeira vez.

1. `laboratorio\INSTALAR_E_RODAR.bat`: instala o laboratório e roda os 13 casos.
2. `jev-chamados-ti\JEV_INSTALAR_E_RODAR.bat`: baixa o modelo (1,85 GB), prepara o worker XLM-R, avalia
   288 chamados e abre a interface em http://localhost:8808.
3. Das próximas vezes: `jev-chamados-ti\JEV_ABRIR.bat`.
4. Com a máquina do professor servindo o modelo: `JEV_ABRIR.bat IP USUARIO SENHA`, no terminal.

As senhas dos workers ficam só no Ubuntu (`~/.config/maned/*.env`, permissão 600) e nunca entram no
repositório nem nos programas `.mnd`, que leem tudo com `env()`.

## Créditos

A linguagem Maned, o Bark, o worker XLM-R e o tutorial System One são de Fabiano Dicheti
([maned-lang.com](https://maned-lang.com)). Este repositório traz o laboratório, a adaptação para
chamados de TI e os scripts para rodar tudo no Windows.
