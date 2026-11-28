#!/usr/bin/env python3
"""Métricas de comparação entre as versões Lua e Atmos do pico-tcc.

Uso: python3 tools/metricas.py            (tabelas em Markdown na saída)
     python3 tools/metricas.py --listas   (também lista as variáveis de estado)

Para cada programa (par de arquivos Lua x Atmos), mede:
- linhas de código (sem linhas em branco e sem comentários);
- Lua: funções e condicionais (if/elseif);
- Atmos: tasks, funcs, condicionais (if/ifs) e as construções de
  concorrência (spawn, await, watching, par, loop on, toggle, emit,
  tasks/pin, abort, defer);
- o estado, em categorias que se correspondem nas duas versões (estado()).
As contagens são léxicas (expressões regulares sobre o texto, sem parser).

Estado (alvos distintos, por programa). O que conta é o que dura mais que
uma chamada (Lua) ou uma reação (Atmos) e muda depois de criado:
- Lua, campos de `self` (`self.x =` ou `self.x.y =`), separados em
  "criação" (atribuídos só em `init`: dados fixos do objeto) e "alterados"
  (atribuídos em algum outro método). As locais de um método morrem quando
  ele retorna e não entram.
- Atmos, três lugares:
  - locais (`var`, ou `val` com elementos alterados) que atravessam uma
    espera (há `await`, `watching`, `every`, `par` ou `loop ... on` depois
    da declaração, no mesmo bloco) e são alteradas por `set`; as de `func`
    e as que vivem uma só reação são temporárias, como as locais de um
    método Lua, e não entram;
  - campos de `pub` alterados depois da criação (`set pub.x`, `set t.pub.x`;
    o `set pub = [...]` inicial é a criação);
  - globais alteradas durante o jogo. O `set` num nome não declarado cria ou
    altera uma global (o Atmos imita os globais de Lua); as atribuídas só no
    nível de cima do arquivo, como `pico` e `package.path`, são configuração
    e ficam à parte, como as mesmas globais do `main.lua`.
- À parte também: as locais do laço de jogo do `main.lua` (`antes`,
  `atraso`), cujo equivalente Atmos está no `ambiente.lua`, fora da contagem.
Dentro do estado alterado, "controle" são os nomes que guardam em que ponto
de um comportamento a entidade está, e não um dado do jogo (CONTROLE): o
nome do estado de uma máquina (estado, fase, acesso, lancador), o objeto do
estado corrente (tela, atual), um prazo (prazo*) ou relógio (decorrido), o
contador de rodadas e as marcas de fim ou de vida (fim, viva, fugiu). A
regra é pelo nome, nas duas versões, e as listas (--listas) permitem
conferi-la.

Decisões (decisoes_lua, decisoes_atm): os pontos em que o código escolhe um
caminho ou espera uma condição para seguir.
- Testes, nas duas versões. Lua: `if`, `elseif`, `while` e a expressão
  condicional `a and b or c` (fora das linhas de `if`/`while`). Atmos: `if`
  (também a expressão `if c => a => b`), cada braço de `ifs` e de `match`
  (sem o `else`), o `until`/`while` que sai de um laço e o `until` que filtra
  um `loop ... on`.
- Esperas e preempções, só no Atmos, onde a decisão passa para a
  estrutura: `await` (com o seu filtro `until`, se houver), `watching` (idem),
  `par :any`/`par :all` e `toggle`. O `loop ... on` não entra: é o despacho,
  como o laço chamando `tempo` no Lua; o `par` simples também não (só cria
  ramos). O `abort` é uma ação, não uma decisão.
- À parte: as decisões do laço de jogo do `main.lua`, cujo equivalente Atmos
  está no `ambiente.lua`, fora da contagem.
"""
import re
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
LUA = RAIZ / "src/lua"
ATM = RAIZ / "src/atmos"

PROGRAMAS = [
    ("main e jogo (fluxo de telas)", ["main.lua", "jogo.lua"], ["main.atm"]),
    ("menu", ["screens/telas_menu/menu.lua"], ["screens/telas_menu/menu.atm"]),
    ("personalização", ["screens/telas_menu/personalizacao.lua"],
     ["screens/telas_menu/personalizar.atm"]),
    ("centro", ["screens/centro/centro.lua", "screens/centro/pinguim.lua",
                "screens/centro/predio.lua"],
     ["screens/centro/centro.atm", "screens/centro/pinguim.atm",
      "screens/centro/predio.atm"]),
    ("dojo", ["screens/minigames/dojo/dojo.lua", "screens/minigames/dojo/carta.lua"],
     ["screens/minigames/dojo/dojo.atm", "screens/minigames/dojo/carta.atm"]),
    ("bean counters",
     ["screens/minigames/bean_counters/" + f for f in
      ("bean_counters.lua", "pinguim.lua", "carga.lua", "tipos.lua", "pilha.lua", "plataforma.lua")],
     ["screens/minigames/bean_counters/" + f for f in
      ("bean_counters.atm", "pinguim.atm", "carga.atm", "tipos.atm", "pilha.atm", "plataforma.atm")]),
    ("pega puffles",
     ["screens/minigames/pega_puffles/pega_puffles.lua",
      "screens/minigames/pega_puffles/puffle.lua"],
     ["screens/minigames/pega_puffles/pega_puffles.atm",
      "screens/minigames/pega_puffles/puffle.atm"]),
    ("utilitários e componentes",
     ["util/objeto.lua", "util/temporizador.lua", "util/botao.lua", "util/lista.lua",
      "util/vetor.lua"],
     ["util/vetor.atm"] + ["util/components/" + f for f in
      ("image.atm", "image_hover.atm", "botao.atm", "xclickable.atm", "xcollidable.atm")]),
]
# Fora da contagem de propósito: ambiente.lua é a cópia do atmos.env.pico
# (biblioteca do Atmos) com passo fixo, e util/caminhos.lua (igual nas duas
# versões) só calcula a pasta das imagens; nenhum dos dois é lógica do jogo.
FORA = {ATM / "ambiente.lua", ATM / "util/caminhos.lua", LUA / "util/caminhos.lua"}


def nao_contados():
    """Arquivos de código em src/ que nenhum programa acima conta."""
    contados = {LUA / f for _, ls, _ in PROGRAMAS for f in ls}
    contados |= {ATM / f for _, _, as_ in PROGRAMAS for f in as_}
    todos = [p for base in (LUA, ATM) for p in base.rglob("*")
             if p.suffix in (".lua", ".atm")]
    return sorted(str(p.relative_to(RAIZ)) for p in todos
                  if p not in contados and p not in FORA)


def linhas_codigo(texto, coment):
    n = 0
    for l in texto.splitlines():
        l = l.strip()
        if l and not l.startswith(coment):
            n += 1
    return n


def sem_strings_e_comentarios(texto, coment):
    texto = re.sub(r'"(\\.|[^"\\])*"|\'(\\.|[^\'\\])*\'', '""', texto)
    return "\n".join(l.split(coment)[0] for l in texto.splitlines())


def medir_lua(arqs):
    m = dict(loc=0, funcoes=0, ifs=0, testes=0, laco_testes=0, criacao=set(), alterados=set(),
             config=set(), laco=set())
    for a in arqs:
        t = (LUA / a).read_text(encoding="utf-8")
        m["loc"] += linhas_codigo(t, "--")
        c = sem_strings_e_comentarios(t, "--")
        m["funcoes"] += len(re.findall(r"\bfunction\b", c))
        m["ifs"] += len(re.findall(r"\b(if|elseif)\b", c))
        estado_lua(c, a, m)
        decisoes_lua(c, a, m)
    m["criacao"] -= m["alterados"]
    return m


def estado_lua(c, arq, m):
    """Campos de self por método; globais e locais de módulo reatribuídas.
    O código do jogo define as funções na coluna 0 e as fecha com um "end"
    na coluna 0, sem funções aninhadas (conferido)."""
    metodo = None
    locais_modulo = set()
    chaves = 0                      # dentro de uma tabela no nível do módulo
    for linha in c.splitlines():
        f = re.match(r"(?:local\s+)?function\s+([\w.:]+)", linha)
        if f:
            metodo = re.split(r"[.:]", f.group(1))[-1]
            continue
        if linha.rstrip() == "end":
            metodo = None
            continue
        for obj, campo in re.findall(r"\b(self(?:\.[a-z_]+)?)\.([A-Za-z_]\w*)\s*=(?!=)", linha):
            alvo = f"{obj}.{campo}"
            (m["criacao"] if metodo == "init" else m["alterados"]).add(alvo)
        antes = chaves
        if metodo is None:
            chaves += linha.count("{") - linha.count("}")
        if metodo is None and antes == 0:
            d = re.match(r"local\s+([\w\s,]+?)\s*=", linha)
            if d:
                locais_modulo |= {n.strip() for n in d.group(1).split(",")}
            g = re.match(r"([A-Za-z_][\w.]*)\s*=(?!=)", linha.strip())
            if g and not linha.lstrip().startswith("local"):
                nome = g.group(1)
                base = nome.split(".")[0]
                if base in locais_modulo:
                    if "." not in nome:
                        m["laco"].add(f"{arq}: {nome}")
                elif base[0].islower():
                    m["config"].add(nome)


CONSTRUCOES = {
    "spawn": r"\bspawn\b",
    "await": r"\bawait\b",
    "watching": r"\bwatching\b",
    "par": r"\bpar\b",
    "loop on": r"\bloop\b[^\n{]*\bon\b",
    "toggle": r"\btoggle\b",
    "emit": r"\bemit\b",
    "tasks/pin": r"\b(tasks|pin)\b",
    "abort": r"\babort\b",
    "defer": r"\bdefer\b",
}


def medir_atm(arqs, globais_jogo):
    m = dict(loc=0, tasks=0, funcs=0, ifs=0, locais=set(), temporarias=set(),
             pub=set(), globais=set(), globais_alteradas=set(), config=set(),
             testes=0, esp={}, **{k: 0 for k in CONSTRUCOES})
    for a in arqs:
        t = (ATM / a).read_text(encoding="utf-8")
        m["loc"] += linhas_codigo(t, ";;")
        c = sem_strings_e_comentarios(t, ";;")
        m["tasks"] += len(re.findall(r"^\s*task\s+\w+\s*\(", c, re.M))
        m["funcs"] += len(re.findall(r"^\s*(val\s+)?func\b", c, re.M))
        m["ifs"] += len(re.findall(r"\b(if|ifs)\b", c))
        for k, rx in CONSTRUCOES.items():
            m[k] += len(re.findall(rx, c))
        estado_atm(c, a, m, globais_jogo)
        decisoes_atm(c, m)
    return m


CONTROLE = re.compile(r"^(estado|fase|acesso|lancador|tela|atual|fim|rodada|"
                      r"viva|fugiu|decorrido|prazo\w*)$")


def controle(alvos):
    """Alvos cujo último nome é de controle (ver CONTROLE)."""
    return {a for a in alvos
            if CONTROLE.match(re.split(r"[.@]", a.split(" ")[0])[-1])}


ESPERA = re.compile(r"\bawait\b|\bwatching\b|\bevery\b|\bpar\b|\bloop\b[^\n{]*\bon\b")


def bloco(c, pos):
    """Posição da "{" que abre o bloco que contém pos (ou None) e da "}" que
    o fecha (ou o fim do texto)."""
    prof = 0
    for i in range(pos - 1, -1, -1):
        if c[i] == "}":
            prof += 1
        elif c[i] == "{":
            if prof == 0:
                break
            prof -= 1
    else:
        return None, len(c)
    prof = 0
    for j in range(i + 1, len(c)):
        if c[j] == "{":
            prof += 1
        elif c[j] == "}":
            if prof == 0:
                return i, j
            prof -= 1
    return i, len(c)


def em_func(c, pos):
    """pos está dentro do corpo de uma func (que roda numa só reação)?"""
    abre, _ = bloco(c, pos)
    while abre is not None:
        cabeca = c[c.rfind("\n", 0, abre) + 1:abre]
        if re.search(r"\bfunc\b", cabeca):
            return True
        if re.search(r"\btask\b", cabeca):
            return False
        abre, _ = bloco(c, abre)
    return False


def no_topo(c, pos):
    return bloco(c, pos)[0] is None


def estado_atm(c, arq, m, globais_jogo):
    """Classifica os alvos de set: locais que atravessam uma espera, campos de
    pub, globais (do jogo ou de configuração) e temporárias."""
    decl = {}                       # nome -> posição da declaração local
    for d in re.finditer(r"\b(?:var|val|pin)\s+([A-Za-z_]\w*)", c):
        decl.setdefault(d.group(1), d.start())
    params = set()
    for p in re.finditer(r"\b(?:task|func)\s+[\w.]*\s*\(([^)]*)\)", c):
        params |= {x.strip() for x in p.group(1).split(",") if x.strip()}
    for p in re.finditer(r"\bloop\s+([\w\s,]+?)\s+(?:in|on)\b", c):
        params |= {x.strip() for x in p.group(1).split(",") if x.strip()}
    for s in re.finditer(r"\bset\s+([A-Za-z_][\w.@]*)", c):
        alvo = s.group(1)
        base = re.split(r"[.@]", alvo)[0]
        if alvo == "pub":
            continue                # criação do campo público
        if base == "pub" or ".pub" in alvo:
            m["pub"].add(alvo)
        elif base in decl:
            p = decl[base]
            _, fecha = bloco(c, p)
            if not em_func(c, p) and ESPERA.search(c, p, fecha):
                m["locais"].add(f"{base} ({arq.split('/')[-1]})")
            else:
                m["temporarias"].add(base)
        elif base in params:
            m["temporarias"].add(base)
        elif alvo in globais_jogo:
            # conta no programa que cria a global (set no topo do arquivo),
            # como no Lua, em que moedas e cor_pinguim são campos do Jogo;
            # nos outros programas, só aparece na lista
            criada_aqui = any(no_topo(c, x.start()) for x in
                              re.finditer(r"\bset\s+" + re.escape(alvo) + r"\b", c))
            m["globais" if criada_aqui else "globais_alteradas"].add(alvo)
        else:
            m["config"].add(alvo)


def decisoes_lua(c, arq, m):
    """Testes no Lua: if, elseif, while e a expressão a and b or c."""
    n = 0
    for linha in c.splitlines():
        n += len(re.findall(r"\b(if|elseif|while)\b", linha))
        if not re.search(r"\b(if|elseif|while|until)\b", linha):
            n += len(re.findall(r"\band\b[^\n]*?\bor\b", linha))
    # o laço de jogo do main.lua fica à parte (o do Atmos está no ambiente.lua)
    m["laco_testes" if arq == "main.lua" else "testes"] += n


ESPERAS = {
    "await": r"\bawait\b",
    "watching": r"\bwatching\b",
    "par :any/:all": r"\bpar\s*:(any|all)\b",
    "toggle": r"\btoggle\b",
}


def bracos(c, pos):
    """Braços (sem o else) do bloco de ifs/match que começa depois de pos."""
    abre = c.index("{", pos)
    _, fecha = bloco(c, abre + 1)
    n, prof = 0, 0
    for linha in c[abre + 1:fecha].splitlines():
        if prof == 0 and "=>" in linha and not linha.strip().startswith("else"):
            n += 1
        prof += linha.count("{") - linha.count("}")
    return n


def decisoes_atm(c, m):
    """Testes no Atmos (if, braços de ifs e match, until/while de laço) e
    esperas e preempções (ESPERAS)."""
    n = len(re.findall(r"\bif\b", c))
    for x in re.finditer(r"(?<![.\w])(ifs|match)\b", c):
        n += bracos(c, x.end())
    for x in re.finditer(r"\b(until|while)\b", c):
        antes = c[c.rfind("\n", 0, x.start()) + 1:x.start()]
        if antes.strip() == "" or re.search(r"\bloop\b[^\n]*\bon\b", antes):
            n += 1                  # sai do laço ou filtra um loop ... on
    m["testes"] += n
    for k, rx in ESPERAS.items():
        m["esp"][k] = m["esp"].get(k, 0) + len(re.findall(rx, c))


def globais_do_jogo():
    """Globais do Atmos alteradas durante o jogo: atribuídas por set dentro de
    alguma task ou func (as outras só no topo de um arquivo: configuração)."""
    g = set()
    for p in ATM.rglob("*.atm"):
        c = sem_strings_e_comentarios(p.read_text(encoding="utf-8"), ";;")
        for s in re.finditer(r"\bset\s+([A-Za-z_][\w.@]*)", c):
            if not no_topo(c, s.start()):
                g.add(s.group(1))
    return g


def main():
    listas = "--listas" in sys.argv
    print("## Tamanho e forma, por programa\n")
    print("| Programa | LOC Lua | LOC Atmos | Atmos/Lua | funções Lua | tasks+funcs Atmos | if/elseif Lua | if/ifs Atmos |")
    print("|---|---:|---:|---:|---:|---:|---:|---:|")
    tot = [0, 0]
    res = []
    gj = globais_do_jogo()
    for nome, la, aa in PROGRAMAS:
        l, a = medir_lua(la), medir_atm(aa, gj)
        res.append((nome, l, a))
        tot[0] += l["loc"]
        tot[1] += a["loc"]
        print(f"| {nome} | {l['loc']} | {a['loc']} | {a['loc']/l['loc']:.2f} | {l['funcoes']} | "
              f"{a['tasks']}+{a['funcs']} | {l['ifs']} | {a['ifs']} |")
    print(f"| **total** | **{tot[0]}** | **{tot[1]}** | **{tot[1]/tot[0]:.2f}** | | | | |\n")

    print("## Estado que muda depois de criado (alvos distintos)\n")
    print("| Programa | Lua: campos só no init | Lua: campos alterados | "
          "Lua: dos quais controle | Atmos: locais que atravessam espera | "
          "Atmos: campos de pub | Atmos: globais do jogo | Atmos: total | "
          "Atmos: dos quais controle |")
    print("|---|---:|---:|---:|---:|---:|---:|---:|---:|")
    t = [0] * 8
    for nome, l, a in res:
        todos_a = a["locais"] | a["pub"] | a["globais"]
        v = [len(l["criacao"]), len(l["alterados"]), len(controle(l["alterados"])),
             len(a["locais"]), len(a["pub"]), len(a["globais"]), len(todos_a),
             len(controle(todos_a))]
        t = [x + y for x, y in zip(t, v)]
        print(f"| {nome} | " + " | ".join(map(str, v)) + " |")
    print("| **total** | " + " | ".join(f"**{x}**" for x in t) + " |\n")
    cfg_l = set().union(*(l["config"] for _, l, _ in res))
    cfg_a = set().union(*(a["config"] for _, _, a in res))
    laco = set().union(*(l["laco"] for _, l, _ in res))
    print("À parte: globais de configuração no Lua: "
          + ", ".join(f"`{x}`" for x in sorted(cfg_l))
          + "; no Atmos: " + ", ".join(f"`{x}`" for x in sorted(cfg_a))
          + ". Locais do laço de jogo (Lua): "
          + ", ".join(f"`{x}`" for x in sorted(laco)) + ".\n")

    print("## Decisões: testes e, no Atmos, esperas e preempções\n")
    ks = list(ESPERAS)
    print("| Programa | Lua: testes | Atmos: testes | " + " | ".join(ks)
          + " | Atmos: esperas e preempções | Atmos: total |")
    print("|---|" + "---:|" * (len(ks) + 4))
    t = [0] * (len(ks) + 4)
    for nome, l, a in res:
        esp = [a["esp"].get(k, 0) for k in ks]
        v = [l["testes"], a["testes"]] + esp + [sum(esp), a["testes"] + sum(esp)]
        t = [x + y for x, y in zip(t, v)]
        print(f"| {nome} | " + " | ".join(map(str, v)) + " |")
    print("| **total** | " + " | ".join(f"**{x}**" for x in t) + " |\n")
    laco = sum(l["laco_testes"] for _, l, _ in res)
    print(f"À parte: {laco} testes do laço de jogo do `main.lua`.\n")

    print("## Construções de concorrência no Atmos\n")
    ks = list(CONSTRUCOES)
    print("| Programa | " + " | ".join(ks) + " |")
    print("|---|" + "---:|" * len(ks))
    for nome, l, a in res:
        print(f"| {nome} | " + " | ".join(str(a[k]) for k in ks) + " |")
    print()

    if listas:
        print("## Listas\n")
        for nome, l, a in res:
            print(f"### {nome}\n")
            for rot, xs in (("Lua, campos só no init", l["criacao"]),
                            ("Lua, campos alterados", l["alterados"]),
                            ("Atmos, locais que atravessam espera", a["locais"]),
                            ("Atmos, campos de pub alterados", a["pub"]),
                            ("Atmos, globais do jogo", a["globais"]),
                            ("Atmos, globais criadas em outro programa e alteradas aqui", a["globais_alteradas"]),
                            ("Atmos, temporárias (fora da contagem)", a["temporarias"]),
                            ("controle, Lua", controle(l["alterados"])),
                            ("controle, Atmos",
                             controle(a["locais"] | a["pub"] | a["globais"]))):
                print(f"- {rot}: " + ", ".join(f"`{x}`" for x in sorted(xs)))
            print()
    resto = nao_contados()
    if resto:
        print("Arquivos fora da contagem: " + ", ".join(f"`{x}`" for x in resto))


if __name__ == "__main__":
    main()
