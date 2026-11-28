#!/bin/sh
# Mede o custo de execução das duas versões num roteiro: tempo de processador
# (user + sys) de N execuções de cada versão, com o desenho feito fora da tela
# (SDL offscreen) e o traço descartado. Imprime a média por execução e por
# quadro. Os valores incluem a carga do programa e o módulo de teste, iguais
# nas duas versões.
# Uso: sh tests/equiv/medir_custo.sh <roteiro> [n]
#   ex.: sh tests/equiv/medir_custo.sh tests/equiv/roteiros/bean_counters_jogo.txt
# Resultados de 27/11/2026 no docs/ANALISE_TCC.md, seção 6.4.
set -u
AQUI=$(cd "$(dirname "$0")" && pwd)
RAIZ=$(cd "$AQUI/../.." && pwd)
ROT=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
NOME=$(basename "$1" .txt)
N=${2:-5}
OUT=$AQUI/out
mkdir -p "$OUT"
TEMPOS=$OUT/$NOME.custo

export SDL_VIDEODRIVER=offscreen SDL_AUDIODRIVER=dummy
SEMENTE=$(sed -n "s/^# semente: *//p" "$ROT")
export EQ_ROTEIRO="$ROT" EQ_SEED="${SEMENTE:-1}" EQ_TRACO=/dev/null
TELA=$(sed -n "s/^# tela: *//p" "$ROT")
if [ -n "$TELA" ]; then export EQ_TELA="$TELA"; else unset EQ_TELA; fi

: > "$TEMPOS"
i=0
while [ "$i" -lt "$N" ]; do
    ( cd "$RAIZ/src/lua" && /usr/bin/time -f "lua %U %S" -a -o "$TEMPOS" \
          lua5.4 "$AQUI/run_lua.lua" >/dev/null 2>&1 )
    ( cd "$RAIZ/src/atmos" && /usr/bin/time -f "atm %U %S" -a -o "$TEMPOS" \
          lua5.4 "$AQUI/run_atm.lua" >/dev/null 2>&1 )
    i=$((i + 1))
done

# quadros: as linhas do traço de uma execução a mais da versão Lua (o jogo
# pode acabar antes do "quit" do roteiro)
( cd "$RAIZ/src/lua" && EQ_TRACO="$OUT/$NOME.custo.trc" \
      lua5.4 "$AQUI/run_lua.lua" >/dev/null 2>&1 )
QUADROS=$(wc -l < "$OUT/$NOME.custo.trc")
echo "== $NOME ($N execuções de cada versão, $QUADROS quadros)"
awk -v q="$QUADROS" '$1 == "lua" || $1 == "atm" { s[$1] += $2 + $3; n[$1]++ }
    END { for (v in s) printf "%s: %.3f s por execução, %.3f ms por quadro\n",
                              v, s[v] / n[v], 1000 * s[v] / n[v] / q }' "$TEMPOS"
