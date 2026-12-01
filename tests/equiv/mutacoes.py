#!/usr/bin/env python3
"""Teste de sensibilidade do replay: mutações nas duas versões.

Uso: python3 -I tests/equiv/mutacoes.py              (todas as mutações)
     python3 -I tests/equiv/mutacoes.py BL1 PA4      (só essas)
     python3 -I tests/equiv/mutacoes.py --lista      (só lista as mutações)

Cada mutação troca um trecho exato do código de uma versão (o trecho tem de
aparecer uma única vez no arquivo, senão o script para). A versão mutada é
copiada para tests/equiv/out/mutacoes/<id>/src/<versão>, com um link para
assets, e roda sob o mesmo módulo de teste do run.sh. O traço de cada roteiro
é comparado com o da OUTRA versão, sem mudança, pelo compare.lua.

Antes das mutações, o script grava os traços de referência das duas versões
(todos os roteiros, com a semente de cada um e com as sementes 2, 3 e 7) e
confere que são iguais: é a suíte de equivalência inteira.

Para cada mutação, os roteiros do minigame vêm primeiro, depois fluxo e
smoke, com a semente de cada roteiro; se nenhum diverge, as sementes 2, 3 e
7. O script para no primeiro roteiro que diverge e anota o quadro.
Resultados: "diverge" (detectada), "erro" (a versão mutada parou com erro:
detectada, mas por queda) ou "igual" (não detectada). A tabela vai para a
saída e para tests/equiv/out/mutacoes.md.
"""
import os
import re
import shutil
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent.parent
EQUIV = RAIZ / "tests/equiv"
OUT = EQUIV / "out/mutacoes"
TRABALHOS = 4

SEMENTES_EXTRA = ["2", "3", "7"]
ROTEIROS = {    # roteiros de cada minigame, na ordem em que são tentados
    "bean_counters": ["bean_counters_jogo", "bean_counters_sobrecarga",
                      "bean_counters"],
    "pega_puffles": ["pega_puffle_cercar", "pega_puffle", "pega_puffle_cerca"],
    "dojo": ["dojo"],
}
GERAIS = ["fluxo", "smoke"]

BC_LUA = "src/lua/screens/minigames/bean_counters/"
BC_ATM = "src/atmos/screens/minigames/bean_counters/"
PP_LUA = "src/lua/screens/minigames/pega_puffles/"
PP_ATM = "src/atmos/screens/minigames/pega_puffles/"
DJ_LUA = "src/lua/screens/minigames/dojo/"
DJ_ATM = "src/atmos/screens/minigames/dojo/"


def M(id, arquivo, categoria, descricao, *trocas, contraparte=""):
    return dict(id=id, arquivo=arquivo, categoria=categoria,
                descricao=descricao, trocas=trocas, contraparte=contraparte,
                versao="lua" if arquivo.startswith("src/lua") else "atm",
                minigame=arquivo.split("/")[-2])


MUTACOES = [
    # Bean Counters, versão Lua (as do teste feito à mão, no código de hoje)
    M("BL1", BC_LUA + "pinguim.lua", "prazo",
      "bloqueio da plataforma conta no passo em que nasce",
      ('    if acesso == "bloqueado" and self.prazo_bloqueio:tempo(dt) then',
       '    if self.acesso == "bloqueado" and self.prazo_bloqueio:tempo(dt) then'),
      contraparte="BA2"),
    M("BL2", BC_LUA + "pinguim.lua", "ordem",
      "bloqueio avança antes da entrega, no mesmo passo",
      ('    if self:colide(self.plataforma) and self.acesso == "livre" and self.carga > 0 then\n'
       '        self:entrega()\n'
       '    end\n'
       '    if acesso == "bloqueado" and self.prazo_bloqueio:tempo(dt) then\n'
       '        self:libera_plataforma()\n'
       '    end\n',
       '    if acesso == "bloqueado" and self.prazo_bloqueio:tempo(dt) then\n'
       '        self:libera_plataforma()\n'
       '    end\n'
       '    if self:colide(self.plataforma) and self.acesso == "livre" and self.carga > 0 then\n'
       '        self:entrega()\n'
       '    end\n')),
    M("BL3", BC_LUA + "bean_counters.lua", "aviso",
      "troca do prazo de lançamento pelo aviso do pinguim ignorada",
      ('    if prazo_lancamento == self.prazo_lancamento and prazo_lancamento:tempo(dt) then',
       '    if prazo_lancamento:tempo(dt) then')),
    M("BL4", BC_LUA + "bean_counters.lua", "prazo",
      "prazo do fim conta no passo em que nasce",
      ('    if fase == "acabando" and self.prazo_fim:tempo(dt) then',
       '    if self.fase == "acabando" and self.prazo_fim:tempo(dt) then'),
      contraparte="BA3"),
    M("BL5", BC_LUA + "bean_counters.lua", "ordem",
      "cargas andam depois do pinguim",
      ('    for _, c in ipairs(self.cargas) do\n'
       '        c:tempo(dt)\n'
       '    end\n'
       '    lista.tira_mortos(self.cargas)\n'
       '    self.pinguim:tempo(dt)\n'
       '    lista.tira_mortos(self.cargas)\n',
       '    self.pinguim:tempo(dt)\n'
       '    lista.tira_mortos(self.cargas)\n'
       '    for _, c in ipairs(self.cargas) do\n'
       '        c:tempo(dt)\n'
       '    end\n'
       '    lista.tira_mortos(self.cargas)\n')),
    M("BL6", BC_LUA + "pinguim.lua", "regra",
      'velocidade sem o "+1" da carga máxima',
      ('    local fator = ((CARGA_MAXIMA + 1) - self.carga) / (CARGA_MAXIMA + 1)',
       '    local fator = (CARGA_MAXIMA - self.carga) / CARGA_MAXIMA'),
      contraparte="BA6"),
    M("BL7", BC_LUA + "pinguim.lua", "ordem",
      "atordoamento acaba antes das colisões do mesmo passo",
      ('    local estado, acesso = self.estado, self.acesso\n',
       '    local estado, acesso = self.estado, self.acesso\n'
       '    if estado == "tonto" and self.prazo_tonto:tempo(dt) then\n'
       '        self:sai_tonto()\n'
       '    end\n'),
      ('    if estado == "tonto" then\n'
       '        if self.prazo_tonto:tempo(dt) then\n'
       '            self:sai_tonto()\n'
       '        end\n'
       '    elseif',
       '    if estado == "tonto" then\n'
       '    elseif')),

    # Bean Counters, versão Atmos (contrapartes e ordem das tarefas)
    M("BA1", BC_ATM + "pinguim.atm", "aviso",
      "sem o aviso de recuperação (:pinguim.recuperado)",
      ('                emit @(jogo) :pinguim.recuperado\n', '')),
    M("BA2", BC_ATM + "pinguim.atm", "prazo",
      "bloqueio da plataforma um passo mais curto",
      ('            await 250ms\n', '            await 234ms\n'),
      contraparte="BL1"),
    M("BA3", BC_ATM + "bean_counters.atm", "prazo",
      "fim um passo mais curto",
      ('    await 0.5s\n    score\n', '    await 484ms\n    score\n'),
      contraparte="BL4"),
    M("BA4", BC_ATM + "pinguim.atm", "ordem",
      "detectores de colisão em ordem trocada (plataforma antes das cargas)",
      ('    spawn XCollidable(task, task, cargas)\n'
       '    spawn XCollidable(task, task, plataforma)\n',
       '    spawn XCollidable(task, task, plataforma)\n'
       '    spawn XCollidable(task, task, cargas)\n')),
    M("BA5", BC_ATM + "bean_counters.atm", "ordem",
      "lançador criado antes do pinguim",
      ('    spawn {\n'
       '        await 0.5s\n'
       '        loop {\n'
       '            watching :pinguim.atordoado {\n'
       '                loop {\n'
       '                    spawn @cargas Carga()\n'
       '                    await (t * 1s) where {\n'
       '                        t = 0.2 + (math.random() * 0.8)  ;; entre 0.2s e 1s\n'
       '                    }\n'
       '                }\n'
       '            }\n'
       '            await :pinguim.recuperado   ;; parado até o pinguim se recuperar\n'
       '        }\n'
       '    }\n', ''),
      ('    pin cargas = tasks()\n',
       '    pin cargas = tasks()\n'
       '    spawn {\n'
       '        await 0.5s\n'
       '        loop {\n'
       '            watching :pinguim.atordoado {\n'
       '                loop {\n'
       '                    spawn @cargas Carga()\n'
       '                    await (t * 1s) where {\n'
       '                        t = 0.2 + (math.random() * 0.8)  ;; entre 0.2s e 1s\n'
       '                    }\n'
       '                }\n'
       '            }\n'
       '            await :pinguim.recuperado   ;; parado até o pinguim se recuperar\n'
       '        }\n'
       '    }\n')),
    M("BA6", BC_ATM + "pinguim.atm", "regra",
      'velocidade sem o "+1" da carga máxima',
      ('val fator = ((carga_maxima + 1) - carga) / (carga_maxima + 1)',
       'val fator = (carga_maxima - carga) / carga_maxima'),
      contraparte="BL6"),
    M("BA7", BC_ATM + "bean_counters.atm", "aviso",
      "lançador ignora o aviso de atordoamento",
      ('            watching :pinguim.atordoado {\n                loop {\n'
       '                    spawn @cargas Carga()',
       '            watching :pinguim.nunca {\n                loop {\n'
       '                    spawn @cargas Carga()')),

    # Pega Puffles, versão Atmos (as do teste feito à mão, no código de hoje)
    M("PA1", PP_ATM + "puffle.atm", "regra",
      "cerca soma a direção deslizada, em vez de substituí-la",
      ('set direcao = slide_cerca(pub.rect, parede, direcao)',
       'set direcao = Vetor.subtract(direcao, Vetor.multiply('
       'slide_cerca(pub.rect, parede, direcao), -1))'),
      contraparte="PL1"),
    M("PA2", PP_ATM + "puffle.atm", "regra", "empurrão com o sinal trocado",
      ('Vetor.subtract(direcao, Vetor.multiply(delta, 0.5))',
       'Vetor.subtract(direcao, Vetor.multiply(delta, -0.5))'),
      contraparte="PL2"),
    M("PA3", PP_ATM + "puffle.atm", "regra", "raio do empurrão 0,06",
      ('if (dist < 0.05) && (dist > 0) {', 'if (dist < 0.06) && (dist > 0) {'),
      contraparte="PL3"),
    M("PA4", PP_ATM + "puffle.atm", "ordem", "teste de fuga depois de andar",
      ('        until (fora_do_mapa(pub.rect))\n', ''),
      ('        set pub.rect.y = pub.rect.y + passo.y\n',
       '        set pub.rect.y = pub.rect.y + passo.y\n'
       '        until (fora_do_mapa(pub.rect))\n'),
      contraparte="PL4"),
    M("PA5", PP_ATM + "puffle.atm", "regra", "passo 1% maior",
      ('VEL * (e.dt / 1s)', 'VEL * 1.01 * (e.dt / 1s)'),
      contraparte="PL5"),
    M("PA6", PP_ATM + "puffle.atm", "regra", "fator da cerca 0,2",
      ('    Vetor.multiply(d, 0.1)\n', '    Vetor.multiply(d, 0.2)\n'),
      contraparte="PL6"),
    M("PA7", PP_ATM + "puffle.atm", "regra",
      "empurra também os puffles que já fugiram",
      ('if (outro != task) && (!outro.pub.fugiu) {', 'if (outro != task) {'),
      contraparte="PL7"),
    M("PA8", PP_ATM + "pega_puffles.atm", "ordem",
      "as duas fases do passo em ordem trocada",
      ('        emit :puffle.direcao\n        emit :puffle.anda [dt = us]\n',
       '        emit :puffle.anda [dt = us]\n        emit :puffle.direcao\n'),
      contraparte="PL8"),

    # Pega Puffles, versão Lua (contrapartes)
    M("PL1", PP_LUA + "puffle.lua", "regra",
      "cerca soma a direção deslizada, em vez de substituí-la",
      ('            d = self:desliza(parede, d)',
       '            d = Vetor.subtract(d, Vetor.multiply(self:desliza(parede, d), -1))'),
      contraparte="PA1"),
    M("PL2", PP_LUA + "puffle.lua", "regra", "empurrão com o sinal trocado",
      ('d = Vetor.subtract(d, Vetor.multiply(delta, 0.5))',
       'd = Vetor.subtract(d, Vetor.multiply(delta, -0.5))'),
      contraparte="PA2"),
    M("PL3", PP_LUA + "puffle.lua", "regra", "raio do empurrão 0,06",
      ('local VIZINHO = 0.05', 'local VIZINHO = 0.06'),
      contraparte="PA3"),
    M("PL4", PP_LUA + "puffle.lua", "ordem", "teste de fuga depois de andar",
      ('    if self:fora_do_mapa() then\n'
       '        self.viva = false\n'
       '        return\n'
       '    end\n', ''),
      ('    self.rect.y = self.rect.y + passo.y\nend\n',
       '    self.rect.y = self.rect.y + passo.y\n'
       '    if self:fora_do_mapa() then\n'
       '        self.viva = false\n'
       '    end\nend\n'),
      contraparte="PA4"),
    M("PL5", PP_LUA + "puffle.lua", "regra", "passo 1% maior",
      ('VEL * (dt / Temporizador.S)', 'VEL * 1.01 * (dt / Temporizador.S)'),
      contraparte="PA5"),
    M("PL6", PP_LUA + "puffle.lua", "regra", "fator da cerca 0,2",
      ('    return Vetor.multiply(r, 0.1)', '    return Vetor.multiply(r, 0.2)'),
      contraparte="PA6"),
    M("PL7", PP_LUA + "puffle.lua", "regra",
      "empurra também os puffles que já fugiram",
      ('if outro ~= self and outro.viva then', 'if outro ~= self then'),
      contraparte="PA7"),
    M("PL8", PP_LUA + "pega_puffles.lua", "ordem",
      "as duas fases do passo em ordem trocada",
      ('    for _, p in ipairs(self.puffles) do\n'
       '        p:calcula_direcao(mouse, self.puffles, self.paredes)\n'
       '    end\n'
       '    for _, p in ipairs(self.puffles) do\n'
       '        p:anda(dt, self.paredes)\n'
       '        if not p.viva then self.fugiram = self.fugiram + 1 end\n'
       '    end\n',
       '    for _, p in ipairs(self.puffles) do\n'
       '        p:anda(dt, self.paredes)\n'
       '        if not p.viva then self.fugiram = self.fugiram + 1 end\n'
       '    end\n'
       '    for _, p in ipairs(self.puffles) do\n'
       '        p:calcula_direcao(mouse, self.puffles, self.paredes)\n'
       '    end\n'),
      contraparte="PA8"),

    # Dojo, nas duas versões
    M("DL1", DJ_LUA + "dojo.lua", "regra", "prêmio do empate 40",
      ('if self.vitorias == self.derrotas then return 50 end',
       'if self.vitorias == self.derrotas then return 40 end'),
      contraparte="DA1"),
    M("DA1", DJ_ATM + "dojo.atm", "regra", "prêmio do empate 40",
      ('player_wins == enemy_wins =>  50', 'player_wins == enemy_wins =>  40'),
      contraparte="DL1"),
    M("DL2", DJ_LUA + "dojo.lua", "prazo", "resultado um passo mais curto",
      ('local DURACAO_RESULTADO = 2 * Temporizador.S',
       'local DURACAO_RESULTADO = (2 * Temporizador.S) - (16 * Temporizador.MS)'),
      contraparte="DA2"),
    M("DA2", DJ_ATM + "dojo.atm", "prazo", "resultado um passo mais curto",
      ('val duracao_resultado = 2s', 'val duracao_resultado = 1984ms'),
      contraparte="DL2"),
]


def cabecalho (roteiro, chave):
    m = re.search(r"^# %s: *(\S+)" % chave, roteiro.read_text(), re.M)
    return m and m.group(1)


def roda (versao, src, roteiro, semente, traco, antes=(), extra=None,
          limite="120"):
    """Roda uma versão (src = pasta src/<versão>) com um roteiro e uma
    semente; devolve (código de saída, erro). antes: argumentos do lua5.4
    antes do script (o cobertura.py usa um -e); extra: mais variáveis."""
    rot = EQUIV / "roteiros" / (roteiro + ".txt")
    sem = semente or cabecalho(rot, "semente") or "1"
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy",
               EQ_ROTEIRO=str(rot), EQ_SEED=sem, EQ_TRACO=str(traco), **(extra or {}))
    env.pop("EQ_TELA", None)
    tela = cabecalho(rot, "tela")
    if tela:
        env["EQ_TELA"] = tela
    run = EQUIV / ("run_lua.lua" if versao == "lua" else "run_atm.lua")
    p = subprocess.run(["timeout", limite, "lua5.4", *antes, str(run)], cwd=src,
                       env=env, capture_output=True, text=True)
    return p.returncode, p.stderr.strip()


def compara (a, b):
    """Devolve (diferentes, primeiro quadro) pelo compare.lua."""
    p = subprocess.run(["lua5.4", str(EQUIV / "compare.lua"), str(a), str(b), "0"],
                       capture_output=True, text=True)
    m = re.search(r"(\d+) diferentes(?: \(primeiro: (\d+)\))?", p.stdout)
    return (int(m.group(1)), m.group(2)) if m else (-1, None)


def ref (versao, roteiro, semente):
    return OUT / "ref" / f"{roteiro}.{semente or 'propria'}.{versao}.trc"


def referencias ():
    (OUT / "ref").mkdir(parents=True, exist_ok=True)
    roteiros = sorted(p.stem for p in (EQUIV / "roteiros").glob("*.txt"))
    tarefas = [(v, r, s) for s in [""] + SEMENTES_EXTRA for r in roteiros
               for v in ("lua", "atm")]
    with ThreadPoolExecutor(TRABALHOS) as ex:
        list(ex.map(lambda t: roda(t[0], RAIZ / "src" /
                                   ("lua" if t[0] == "lua" else "atmos"),
                                   t[1], t[2], ref(*t)), tarefas))
    falhas = []
    for s in [""] + SEMENTES_EXTRA:
        for r in roteiros:
            d, q = compara(ref("lua", r, s), ref("atm", r, s))
            if d != 0:
                falhas.append(f"{r} (semente {s or 'própria'}): {d} diferentes")
    return len(roteiros) * (1 + len(SEMENTES_EXTRA)), falhas


def aplica (m):
    """Copia src/<versão> para out/mutacoes/<id> e aplica as trocas."""
    pasta = "lua" if m["versao"] == "lua" else "atmos"
    base = OUT / m["id"]
    shutil.rmtree(base, ignore_errors=True)
    shutil.copytree(RAIZ / "src" / pasta, base / "src" / pasta)
    (base / "assets").symlink_to(RAIZ / "assets")
    alvo = base / m["arquivo"]
    texto = alvo.read_text()
    for de, para in m["trocas"]:
        n = texto.count(de)
        if n != 1:
            sys.exit(f"{m['id']}: o trecho aparece {n} vezes em {m['arquivo']}:\n{de}")
        texto = texto.replace(de, para)
    alvo.write_text(texto)
    return base / "src" / pasta


def testa (m):
    src = aplica(m)
    outra = "atm" if m["versao"] == "lua" else "lua"
    roteiros = ROTEIROS[m["minigame"]] + GERAIS
    for s in [""] + SEMENTES_EXTRA:
        for r in roteiros:
            traco = OUT / m["id"] / f"{r}.{s or 'propria'}.trc"
            cod, err = roda(m["versao"], src, r, s, traco)
            d, q = compara(ref(outra, r, s), traco)
            if cod != 0 or d < 0:
                linha = err.splitlines()[-1] if err else f"código {cod}"
                return dict(m, resultado="erro", roteiro=r, semente=s,
                            quadro=q or "", erro=linha[:120])
            if d > 0:
                return dict(m, resultado="diverge", roteiro=r, semente=s,
                            quadro=q, erro="")
    return dict(m, resultado="igual", roteiro="", semente="", quadro="", erro="")


def tabela (resultados):
    linhas = ["| Id | Versão | Categoria | Mutação | Resultado | Roteiro (semente) | Quadro | Contraparte |",
              "|---|---|---|---|---|---|---|---|"]
    for r in resultados:
        rot = f"{r['roteiro']} ({r['semente'] or 'própria'})" if r["roteiro"] else "—"
        res = r["resultado"] + (f": {r['erro']}" if r["erro"] else "")
        linhas.append(f"| {r['id']} | {'Lua' if r['versao'] == 'lua' else 'Atmos'} "
                      f"| {r['categoria']} | {r['descricao']} | {res} | {rot} "
                      f"| {r['quadro'] or '—'} | {r['contraparte'] or '—'} |")
    total = {}
    for r in resultados:
        t = total.setdefault(r["versao"], [0, 0])
        t[0] += r["resultado"] != "igual"
        t[1] += 1
    resumo = "; ".join(f"{'Lua' if v == 'lua' else 'Atmos'}: {d} de {n} detectadas"
                       for v, (d, n) in sorted(total.items(), reverse=True))
    return "\n".join(linhas) + "\n\n" + resumo + "\n"


def main ():
    args = sys.argv[1:]
    if args == ["--lista"]:
        for m in MUTACOES:
            print(f"{m['id']:4} {m['versao']:3} {m['categoria']:6} {m['descricao']}")
        return
    escolhidas = [m for m in MUTACOES if not args or m["id"] in args]
    OUT.mkdir(parents=True, exist_ok=True)
    n, falhas = referencias()
    if falhas:
        sys.exit("As versões sem mudança divergem:\n" + "\n".join(falhas))
    print(f"Referência: {n} execuções por versão, todas iguais nas duas versões.\n")
    with ThreadPoolExecutor(TRABALHOS) as ex:
        resultados = list(ex.map(testa, escolhidas))
    texto = tabela(resultados)
    print(texto)
    if not args:
        (EQUIV / "out/mutacoes.md").write_text(texto)


if __name__ == "__main__":
    main()
