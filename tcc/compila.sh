#!/bin/sh
# Compila o TCC numa cópia em tcc/_build, sem sujar a pasta do fonte.
# Uso: sh tcc/compila.sh
# Cria na cópia um dsfont.sty mínimo (o pacote não vem no TeX Live básico).
# No fim, mostra os erros do LaTeX, as referências indefinidas, os avisos do
# BibTeX e o número de páginas de _build/main.pdf.
set -u
AQUI=$(cd "$(dirname "$0")" && pwd)
B=$AQUI/_build
rm -rf "$B" && mkdir -p "$B" || exit 1
for f in "$AQUI"/*; do
    case $(basename "$f") in _build|compila.sh) ;; *) cp -r "$f" "$B"/ ;; esac
done
cd "$B" || exit 1
printf '\\ProvidesPackage{dsfont}\n\\newcommand{\\mathds}[1]{\\mathbb{#1}}\n' > dsfont.sty
pdflatex -interaction=nonstopmode main.tex >/dev/null 2>&1
bibtex main > bibtex.log 2>&1
pdflatex -interaction=nonstopmode main.tex >/dev/null 2>&1
pdflatex -interaction=nonstopmode main.tex >/dev/null 2>&1
grep -n "^!" main.log | head
grep -n "undefined" main.log | head
grep -i "warning" bibtex.log | head
echo "páginas: $(pdfinfo main.pdf 2>/dev/null | sed -n 's/^Pages: *//p')"
