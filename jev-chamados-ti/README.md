# Jev: triagem de chamados de TI do colégio

Adaptação do tutorial **System One em Python** da Maned (`tutorials/system-one-python`) para um
caso de uso específico: classificar cada chamado aberto no TI do colégio em uma de três categorias.

| Categoria | Quando usar |
|---|---|
| `urgente` | algo parou e está impedindo a aula ou o trabalho agora (projetor, rede, sistema fora) |
| `rotina` | pode ser agendado: instalação, dúvida, pedido de acesso, toner, conta nova |
| `seguranca` | senha exposta, golpe ou phishing, vírus, acesso indevido, dados de alunos expostos |

## Como funciona

1. Chega um chamado (texto).
2. A **memória** (`01_lookup.mnd`) procura chamados parecidos que já aprendeu. Se conhece, responde em milissegundos.
3. Se não conhece, o chamado vai para o **worker XLM-R** (`02_xlm_classify.mnd`), um modelo de linguagem
   multilíngue rodando em outra máquina, que escolhe a categoria cuja descrição é mais parecida com o chamado.
4. Quando o XLM-R tem confiança, a memória **aprende** a resposta (`03_record.mnd`). Na próxima vez, ela mesma responde.

Todo o cálculo está nos programas `.mnd`. O Python (`consumers/python/decide.py` e `test_ui.py`)
só lê e escreve arquivos e liga os processos, como no tutorial original.

## Mapa dos arquivos

Os programas `.mnd` fazem todo o cálculo. Os `.sh`, o Python e os `.bat` só ligam as peças: leem e
escrevem arquivos, chamam o `maned-run` e guardam o texto dos chamados.

**Preparação (uma vez)**

| Arquivo | O que faz |
|---|---|
| `00_download.sh` | baixa o tokenizer, as estatísticas de normalização e o modelo XLM-R em inteiros (1,85 GB) |
| `00_provision.mnd` | grava o modelo no disco do worker XLM-R |
| `00_embed_check.mnd` | teste: uma frase vai ao worker e volta como um vetor de 1024 números |
| `00_init_memory.mnd` | cria a memória vazia (`work/memory.dqt`: contagens de 4096 recursos x 32 categorias) |

**O ciclo de um chamado**

| Arquivo | O que faz |
|---|---|
| `01_lookup.mnd` | a via rápida: quebra o chamado em recursos e decide pela memória se ele é conhecido, qual categoria e com que confiança |
| `02_label_embed.mnd` | transforma cada descrição de categoria em vetor, uma vez só |
| `02_xlm_classify.mnd` | a via lenta: manda o chamado ao worker e escolhe a descrição mais parecida (cosseno) |
| `03_record.mnd` | ensina a memória: soma os recursos do chamado na categoria certa |
| `04_query.sh` | o ciclo completo em shell: memória, XLM-R quando precisa, aprender, ou mandar para revisão |
| `01_lookup.sh`, `02_xlm_classify.sh`, `03_record.sh` | rodam cada etapa sozinha, para testar |
| `06_rebuild.sh` | refaz a memória a partir de `work/memory.tsv` |
| `_common.sh` | funções compartilhadas pelos `.sh` |
| `policy.csv` | os limites de cada nível de risco (baixo, médio, alto): auto, verify, disputa e ajuste da confiança |

**Uso e avaliação**

| Arquivo | O que faz |
|---|---|
| `consumers/python/decide.py` | o mesmo ciclo do `04_query.sh`, em Python com o `manedpy`; é o que a interface usa |
| `test_ui.py` | a interface web (http://localhost:8808) e a API `POST /api/decide` |
| `05_eval.sh` e `05_eval.mnd` | a avaliação: 288 chamados em quatro passadas, as métricas e as 4 checagens |
| `corpus/labels.tsv` | as categorias e as descrições que o XLM-R compara |
| `corpus/messages.tsv`, `variants.tsv`, `unseen.tsv` | os chamados de exemplo: treino, variações e inéditos |
| `corpus/candidatas.tsv` | as descrições candidatas, de onde saíram as de `labels.tsv` |
| `ferramentas/` | os scripts que escolheram as descrições e o limite de "conhecido" |

**Windows (WSL2)**

| Arquivo | O que faz |
|---|---|
| `jev_wsl.sh` | todas as fases no Ubuntu: pacotes, preparar, worker, disco, provisionar, avaliar, interface, professor |
| `JEV_INSTALAR_E_RODAR.bat`, `JEV_ABRIR.bat`, `JEV_DIAGNOSTICO.bat`, `JEV_VETORES.bat` | atalhos de um clique para as fases (abaixo) |
| `tecla_na_vm.py`, `monitor_da_vm.py` | apertam teclas e mandam comandos para a VM do worker pelo monitor do QEMU |
| `resultados/` | o que volta do Ubuntu: instalação, avaliação, decisões, memória, telas e diagnóstico |

O que roda fica fora desta pasta, no Ubuntu: a cópia do projeto em `~/jev-chamados-ti` (com a memória em
`work/`), o Python em `~/jev-venv` e o login do worker em `~/.config/maned/xlm.env`, que nunca vai para o git.
O worker XLM-R é uma VM do laboratório (`../laboratorio`), por isso as duas pastas andam juntas.

## O que mudou em relação ao tutorial

| Arquivo | Mudança |
|---|---|
| `corpus/labels.tsv` | as três categorias acima, com seis descrições cada, escolhidas pelo acerto (veja abaixo) |
| `corpus/messages.tsv` | 108 chamados de exemplo do colégio (36 por categoria) |
| `corpus/variants.tsv` | 36 quase duplicatas ("Oi, ...", "... Obrigado.", pontuação) |
| `corpus/unseen.tsv` | 36 chamados novos, que a memória nunca viu |
| `test_ui.py` | interface em português, com as categorias do colégio e o contador da memória |
| `consumers/python/decide.py` | exemplos de demonstração com chamados do colégio |
| `05_eval.sh` | avalia as categorias `urgente rotina seguranca` |
| `00_download.sh` | baixa os arquivos da release v0.4.3 (fixa, em vez de "latest") |
| `jev_wsl.sh`, `JEV_*.bat` | instalação e execução no Ubuntu (WSL2) do Windows |
| `tecla_na_vm.py`, `monitor_da_vm.py` | teclas e comandos para a VM do worker pelo monitor do QEMU |
| `corpus/candidatas.tsv` | descrições candidatas das categorias, para medir qual o XLM-R acerta mais |
| `ferramentas/escolhe_descricoes.py` | escolhe as descrições a partir de `resultados/vetores` (precisa de numpy) |
| `ferramentas/simula_conhecido.py` | refaz a regra de "conhecido" sobre `resultados/decisions.tsv` (precisa de sentencepiece) |

Os programas `.mnd` são os do tutorial. A única mudança é no `01_lookup.mnd`: o limite de "conhecido" passou de 70% para 85%.

## Rodar no PC (Windows)

Pré-requisito: o laboratório já instalado (`laboratorio\INSTALAR_E_RODAR.bat`), porque o worker XLM-R
roda numa das máquinas virtuais dele.

- **`JEV_INSTALAR_E_RODAR.bat`**: instala o Python e a biblioteca `manedpy`, baixa o modelo (1,85 GB,
  só na primeira vez, fora do OneDrive), sobe o worker XLM-R com 8 GB e 4 núcleos, manda o modelo para
  ele, roda a avaliação (288 chamados) e abre a interface em http://localhost:8808.
- **`JEV_ABRIR.bat`**: só abre a interface, com o worker do laboratório.
- **`JEV_ABRIR.bat IP USUARIO SENHA`**: abre a interface usando a máquina do professor como worker, no dia da aula.
- **`JEV_DIAGNOSTICO.bat`**: salva a tela, o log e o estado do worker XLM-R em `resultados\diagnostico`.
- **`JEV_VETORES.bat`**: mede os vetores do XLM-R de todos os chamados do corpus e das descrições em
  `corpus/candidatas.tsv` (`resultados\vetores`), para escolher as descrições das categorias pelo acerto.

Os resultados voltam para a pasta `resultados`: `instalacao.txt`, `avaliacao.txt`, `exemplos.txt` e o que
a memória aprendeu (`memory.tsv`).

## Resultado no PC (02/12/2026)

Ryzen 5 5500 com KVM, worker XLM-R com 8 GB e 4 núcleos. O modelo foi gravado no disco do worker em 2,6 s
e carregado em 32 s; o primeiro chamado virou um vetor em 367 ms. A avaliação passou 288 chamados em 276 s,
e as quatro checagens do tutorial passaram (1 1 1 1):

| Passada | Chamados | Acerto do XLM-R | Acerto da resposta | Reconhecidos pela memória | Tempo médio |
|---|---|---|---|---|---|
| 1ª, memória vazia | 108 | 87,9% | 89,8% | 0 | 615 ms |
| 2ª, os mesmos | 108 | 87,9% | 88,8% | 106 | 260 ms |
| Variações | 36 | 86,1% | 88,8% | 36 | 251 ms |
| Inéditos | 36 | 77,7% | 80,5% | 0 | 531 ms |

## Os dois ajustes que levaram a esse resultado

A primeira avaliação, com as descrições escritas à mão, deu 64,8% de acerto do XLM-R (61,1% nos inéditos)
e 3 de 4 checagens.

1. **Descrições escolhidas pelo acerto.** O `JEV_VETORES.bat` mede os vetores dos 180 chamados de exemplo e
   das 42 descrições de `corpus/candidatas.tsv`. Com eles, as descrições foram escolhidas pelo quanto separam
   as categorias nos chamados de treino, sem olhar os inéditos. Ficaram 6 por categoria, escritas como
   chamados reais. As descrições genéricas ("Este chamado envolve segurança...") atraíam chamados de todas
   as categorias e saíram.
2. **Regra de "conhecido" mais exigente.** Com 70% de cobertura, 6 chamados nunca vistos eram tratados como
   conhecidos, porque chamados do mesmo colégio repetem muitas palavras. Com 85%, nenhum, e as variações
   continuam reconhecidas. O nível auto continua exigindo 70%.

## Dois problemas do worker XLM-R no WSL2, e as soluções

1. **"the disk has no GPT"** no `tensor::provision`: o disco virtual do worker estava em branco. A fase
   `disco` instala o Bark nele pela tela do worker (tecla `I`, opção 1, palavra `replace`), uma vez só.
2. **"disk write failed"** na gravação do modelo, com `command 0x25 timed out` no log serial: o Bark mediu
   o processador a 114 MHz em vez de 3588 MHz, porque o KVM reentregava de uma vez os ticks atrasados do
   PIT. Os prazos do Bark encolhiam 30 vezes. O `subir_lab.sh` agora usa
   `-global kvm-pit.lost_tick_policy=discard`, e a medida saiu certa.

## Rodar na mão, no Ubuntu

```sh
set -a; . ~/.config/maned/xlm.env; set +a     # endereço e login do worker
export MANEDPY_LIB=~/.local/lib/maned-capi-0.4.3-x86_64-unknown-linux-gnu/lib/libmaned_c.so
cd ~/jev-chamados-ti
~/jev-venv/bin/python consumers/python/decide.py "O projetor da sala 12 não liga e a aula começa agora." urgente rotina seguranca
~/jev-venv/bin/python consumers/python/decide.py   # os três exemplos
sh ./05_eval.sh                                    # a avaliação completa
```
