#!/usr/bin/env python3
"""Cobertura de linhas dos roteiros do teste de equivalência.

Uso: python3 -I tests/equiv/cobertura.py           (tabela por programa)
     python3 -I tests/equiv/cobertura.py --linhas  (e as linhas não executadas)
     ... --reusa  (usa as linhas já gravadas em tests/equiv/out/cobertura)

Roda todos os roteiros, com a semente de cada um, nas duas versões, sob o hook
de linha de tests/equiv/cobertura.lua, e junta as linhas executadas. As
linhas executáveis são as que têm instrução no bytecode (luac5.4 -l -l): nos
arquivos .lua, do próprio arquivo; nos .atm, do Lua que o compilador do Atmos
gera, que mantém as linhas do .atm. Os programas são os mesmos de
tools/metricas.py.

No Atmos, o número é um limite superior: o código que fecha um bloco fica na
linha do último token do bloco, e essa linha conta como executada mesmo
quando o corpo não roda; o cabeçalho de um if também cai na linha anterior.
Na versão Lua, a contagem é a do próprio bytecode.
"""
import re
import runpy
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent.parent
EQUIV = RAIZ / "tests/equiv"
OUT = EQUIV / "out/cobertura"
MUT = runpy.run_path(str(EQUIV / "mutacoes.py"))
PROGRAMAS = runpy.run_path(str(RAIZ / "tools/metricas.py"))["PROGRAMAS"]
PASTA = {"lua": RAIZ / "src/lua", "atm": RAIZ / "src/atmos"}
INSTALA = ('package.path="%s/?.lua;"..package.path '
           'require("cobertura").instalar(os.getenv("EQ_COBERTURA"))' % EQUIV)


def executa (versao, roteiro):
    saida = OUT / f"{versao}.{roteiro}.txt"
    if "--reusa" in sys.argv and saida.exists():
        return saida
    cod, err = MUT["roda"](versao, PASTA[versao], roteiro, "",
                           OUT / f"{versao}.{roteiro}.trc", antes=("-e", INSTALA),
                           extra={"EQ_COBERTURA": str(saida)}, limite="600")
    if cod != 0:
        sys.exit(f"{versao} {roteiro}: código {cod}\n{err}")
    return saida


def executadas (arquivos):
    vistas = {}
    for a in arquivos:
        for linha in a.read_text().splitlines():
            fonte, n, _ = linha.split("\t")
            vistas.setdefault(fonte, set()).add(int(n))
    return vistas


def executaveis (versao, arquivo):
    caminho = PASTA[versao] / arquivo
    if arquivo.endswith(".atm"):
        lua = subprocess.run(["lua5.4", str(EQUIV / "cobertura.lua"), "--gera", arquivo],
                             cwd=PASTA[versao], capture_output=True, text=True, check=True).stdout
        p = subprocess.run(["luac5.4", "-l", "-l", "-p", "-"], input=lua,
                           capture_output=True, text=True, check=True)
    else:
        p = subprocess.run(["luac5.4", "-l", "-l", "-p", str(caminho)],
                           capture_output=True, text=True, check=True)
    # VARARGPREP abre cada arquivo e não dispara o hook de linha
    return {int(n) for n, op in re.findall(r"^\s+\d+\s+\[(\d+)\]\s+(\w+)", p.stdout, re.M)
            if op != "VARARGPREP"}


def faixas (linhas):
    out, ini, ant = [], None, None
    for n in sorted(linhas):
        if ini is None:
            ini = ant = n
        elif n == ant + 1:
            ant = n
        else:
            out.append(f"{ini}" if ini == ant else f"{ini}-{ant}")
            ini = ant = n
    if ini is not None:
        out.append(f"{ini}" if ini == ant else f"{ini}-{ant}")
    return ", ".join(out)


def main ():
    OUT.mkdir(parents=True, exist_ok=True)
    roteiros = sorted(p.stem for p in (EQUIV / "roteiros").glob("*.txt"))
    tarefas = [(v, r) for v in ("lua", "atm") for r in roteiros]
    with ThreadPoolExecutor(4) as ex:
        saidas = list(ex.map(lambda t: (t[0], executa(*t)), tarefas))
    vistas = {v: executadas([s for vv, s in saidas if vv == v]) for v in ("lua", "atm")}

    print("| Programa | Lua: executáveis | executadas | % | Atmos: executáveis | executadas | % |")
    print("|---|---|---|---|---|---|---|")
    total = {"lua": [0, 0], "atm": [0, 0]}
    faltam = []
    for nome, luas, atms in PROGRAMAS:
        cel = []
        for v, arqs in (("lua", luas), ("atm", atms)):
            e = x = 0
            for a in arqs:
                exe = executaveis(v, a)
                vis = vistas[v].get(a, set()) & exe
                e, x = e + len(exe), x + len(vis)
                if exe - vis:
                    faltam.append((v, a, exe - vis))
            total[v][0] += e
            total[v][1] += x
            cel += [str(e), str(x), f"{100 * x / e:.0f}" if e else "—"]
        print(f"| {nome} | " + " | ".join(cel) + " |")
    cel = []
    for v in ("lua", "atm"):
        e, x = total[v]
        cel += [f"**{e}**", f"**{x}**", f"**{100 * x / e:.0f}**"]
    print("| **total** | " + " | ".join(cel) + " |")
    if "--linhas" in sys.argv:
        print("\nLinhas executáveis nunca executadas:")
        for v, a, ls in faltam:
            print(f"- `{'src/lua' if v == 'lua' else 'src/atmos'}/{a}`: {faixas(ls)}")


if __name__ == "__main__":
    main()
