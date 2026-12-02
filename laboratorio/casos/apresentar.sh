#!/usr/bin/env bash
# Modo apresentacao: mostra o codigo de cada caso, roda com Enter e espera o proximo.
# Pre-requisito: o laboratorio no ar (lab/subir_lab.sh).
#   bash casos/apresentar.sh            todos os casos
#   bash casos/apresentar.sh 04 07 10   so os escolhidos
cd "$(dirname "$0")"
. "${BARK_ENV:-$HOME/.config/maned/bark.env}"
export PATH="$HOME/.local/bin:$PATH"

casos=("$@")
[ ${#casos[@]} -eq 0 ] && casos=(01 02 03 04 05 06 07 08 09 10 11 12)

for n in "${casos[@]}"; do
  f=$(ls ${n}_*.mnd 2>/dev/null | head -1)
  [ -n "$f" ] || { echo "caso $n nao encontrado"; continue; }
  clear
  echo "==================== $f ===================="
  grep -v '^#' "$f" | sed '/./,$!d'
  echo
  read -r -p "[Enter] para rodar o caso $n " _
  echo
  if [ "$n" = 12 ]; then
    maned-serve "$f" --port 8080 >/dev/null 2>&1 & srv=$!
    sleep 2
    echo "\$ curl -s -X POST localhost:8080/run.json -d '{\"x\": [[1,1],[2,0]]}'"
    curl -s -X POST localhost:8080/run.json -d '{"x": [[1,1],[2,0]]}'; echo
    kill $srv 2>/dev/null; rm -f resultado.csv
  else
    args=""
    [ "$n" -ge 3 ] && args="--verify"
    echo "\$ maned-run $f $args"
    maned-run "$f" $args
  fi
  echo
  read -r -p "[Enter] para o proximo " _
done
