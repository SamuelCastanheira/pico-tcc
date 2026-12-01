# ❄️ Ilha Geladeira

Jogo 2D de pinguins com três minigames, escrito duas vezes, com o mesmo
comportamento quadro a quadro:

- em **Lua**, no estilo imperativo com orientação a objetos: um laço de jogo
  que, a cada quadro, avança o tempo, trata a entrada e desenha;
- em **[Atmos](https://github.com/atmos-lang/atmos)**, com concorrência
  estruturada síncrona: tasks, `await`, `par`, `watching` e eventos.

É o projeto prático do TCC *Desenvolvimento de Jogos: Uma Análise Comparativa
entre Orientação a Objetos com Laço de Atualização e Concorrência Estruturada
Síncrona* (UERJ, 2026), sob orientação de Francisco Sant'Anna. O fonte do
texto está em [`tcc/`](tcc/). As duas versões usam o
[pico-sdl](https://github.com/fsantanna/pico-sdl) para desenho e entrada, e
um teste de replay determinístico confirma que elas fazem exatamente a mesma
coisa ([`docs/EQUIVALENCIA.md`](docs/EQUIVALENCIA.md)).

**Apresentação:** [slides do TCC no Google Slides](https://docs.google.com/presentation/d/1b9pi8_CCGibbmdOCn9KtNe3x_WmrdizbpoNp7znRpds/edit).

![Menu](docs/imgs/menu.jpg)

## O jogo

### Menu e personalização

O menu leva à praça (**Jogar**), à escolha da cor do pinguim
(**Personalizar**) ou fecha o jogo (**Sair**). Na personalização, clique numa
cor do quadro de gelo; a cor vale também na praça.

![Personalização](docs/imgs/personalizacao.jpg)

### Praça (centro)

Clique no chão para o pinguim andar até lá. Clique num prédio para entrar
nele: o pinguim caminha até a porta e o minigame começa. Ao fim de cada
minigame, as moedas ganhas aparecem no canto. **Escape** volta ao menu, da
praça ou de dentro de um minigame.

| Prédio | Minigame |
|---|---|
| Coffee (cafeteria) | Bean Counters |
| Pet shop | Pega Puffles |
| Dojo | Dojo (cartas) |

![Praça](docs/imgs/centro.jpg)

### Dojo

Três rodadas de cartas contra o inimigo. Clique numa carta da sua mão (à
direita); o inimigo joga uma ao acaso. Fogo vence gelo, gelo vence água e água
vence fogo (o baralho atual tem cartas de fogo e de gelo); com o mesmo
elemento, vence o número maior. Quem vencer mais
rodadas ganha 100 moedas; empate vale 50.

![Dojo](docs/imgs/dojo.jpg)

### Bean Counters

O caminhão lança sacos de café e objetos. Ande com **←** e **→**: pegue os
sacos de café (até 5 de uma vez; quanto mais carga, mais devagar) e leve-os à
plataforma, à esquerda. Pegar vale 2 pontos e entregar vale 3. Um objeto, ou
um café com o pinguim já cheio, derruba o pinguim e tira uma vida. O jogo
acaba quando as duas pilhas enchem ou as três vidas acabam, e o placar vira
moedas.

![Bean Counters](docs/imgs/bean_counters.jpg)

### Pega Puffles

Os puffles fogem do mouse. Use o mouse para empurrá-los para dentro do
cercado em 100 segundos; quem sai do mapa foge. Cada puffle capturado vale 10
moedas.

![Pega Puffles](docs/imgs/pega_puffles.jpg)

## Como rodar

### Requisitos

- Lua 5.4 (`lua5.4`) e [LuaRocks](https://luarocks.org);
- SDL2 com as extensões gfx, image, mixer e ttf;
- [pico-sdl](https://github.com/fsantanna/pico-sdl) (binding Lua `pico-lua`),
  versão de desenvolvimento;
- [Atmos](https://github.com/atmos-lang/atmos) (`atmos-lang`), versão de
  desenvolvimento, só para a versão Atmos.

No Ubuntu/Debian:

```bash
sudo apt install lua5.4 liblua5.4-dev luarocks libsdl2-dev libsdl2-gfx-dev libsdl2-image-dev libsdl2-mixer-dev libsdl2-ttf-dev
```

```bash
sudo luarocks --lua-version=5.4 install --dev pico-sdl
```

```bash
sudo luarocks --lua-version=5.4 install --dev atmos-lang
```

O projeto foi testado com Lua 5.4.6, `pico-sdl dev-2` e `atmos-lang dev-4`
(CLI `atmos v0.8`, runtime `atmos dev-3`).

### Versão Lua

```bash
lua src/lua/main.lua
```

(ou `pico-lua src/lua/main.lua`)

### Versão Atmos

```bash
atmos src/atmos/main.atm
```

As duas versões rodam de qualquer pasta: os módulos e as imagens
(`assets/`) são procurados a partir da pasta do código
(`src/<versão>/util/caminhos.lua`).

## Estrutura

```
src/
  lua/        versão Lua: main.lua, jogo.lua, screens/ (telas e minigames), util/
  atmos/      versão Atmos: main.atm, screens/ (telas e minigames), util/
assets/       imagens do jogo, compartilhadas pelas duas versões
tests/equiv/  teste de equivalência por replay determinístico (Lua x Atmos),
              mutações (mutacoes.py) e cobertura dos roteiros (cobertura.py)
tests/emit/   testes do emit e dos erros do Atmos, citados em ADEQUACOES_NYSTROM.md
tests/atmos/  testes de tempo de vida, watching e temporizadores (CAPITULO3_ATMOS.md)
tools/        metricas.py: métricas de comparação entre as duas versões
docs/         ANALISE_TCC.md, EQUIVALENCIA.md, PADROES.md, ADEQUACOES_NYSTROM.md,
              PROPOSTA_ENV_PICO.md e capturas
tcc/          fonte LaTeX do texto do TCC (sh tcc/compila.sh gera tcc/_build/main.pdf)
```

| Tela | Lua (`src/lua/`) | Atmos (`src/atmos/`) |
|---|---|---|
| fluxo de telas | `main.lua`, `jogo.lua` | `main.atm` |
| menu | `screens/telas_menu/menu.lua` | `screens/telas_menu/menu.atm` |
| personalização | `screens/telas_menu/personalizacao.lua` | `screens/telas_menu/personalizar.atm` |
| praça | `screens/centro/` | `screens/centro/` |
| Dojo | `screens/minigames/dojo/` | `screens/minigames/dojo/` |
| Bean Counters | `screens/minigames/bean_counters/` | `screens/minigames/bean_counters/` |
| Pega Puffles | `screens/minigames/pega_puffles/` | `screens/minigames/pega_puffles/` |

## Teste de equivalência

O teste roda as duas versões sem janela (driver `offscreen` do SDL), com o
mesmo roteiro de entradas, passo fixo e semente fixa, e compara o que
cada uma desenha em cada quadro:

```bash
sh tests/equiv/run.sh tests/equiv/roteiros/fluxo.txt
```

```bash
for r in tests/equiv/roteiros/*.txt; do sh tests/equiv/run.sh "$r" "" 0 | grep -E '^(==|RESUMO)'; done
```

Hoje todos os roteiros dão todos os quadros iguais. O método, os roteiros e
as divergências encontradas (e corrigidas) estão em
[`docs/EQUIVALENCIA.md`](docs/EQUIVALENCIA.md).

Para saber se o teste perceberia uma diferença pequena, o script de mutações
confere primeiro a suíte inteira (os 11 roteiros com 4 sementes) e depois
aplica 34 mutações, 17 em cada versão, uma de cada vez; o de cobertura mede
as linhas que os roteiros executam:

```bash
python3 -I tests/equiv/mutacoes.py
```

```bash
python3 -I tests/equiv/cobertura.py
```

Os resultados (26 de 34 mutações detectadas; 99% das linhas da versão Lua)
estão nas seções 4.1 e 4.2 de [`docs/EQUIVALENCIA.md`](docs/EQUIVALENCIA.md).

## Métricas

```bash
python3 tools/metricas.py
```

Mede, por tela, linhas de código, funções e tasks, condicionais, estado
mutável e as construções de concorrência do Atmos. A análise está na seção 6
de [`docs/ANALISE_TCC.md`](docs/ANALISE_TCC.md).

## Documentos

- [`docs/ANALISE_TCC.md`](docs/ANALISE_TCC.md): leituras, achados, sequência de
  leitura, correções no artigo, estrutura do texto, inventário e métricas.
- [`docs/EQUIVALENCIA.md`](docs/EQUIVALENCIA.md): o teste de equivalência
  entre as versões Lua e Atmos.
- [`docs/PADROES.md`](docs/PADROES.md): padrões de jogos (Nystrom; estudo do
  Pingus em Céu) no código, com diagramas das duas versões.
- [`docs/ADEQUACOES_NYSTROM.md`](docs/ADEQUACOES_NYSTROM.md): correções feitas
  para seguir os padrões de Nystrom, com o código antes e depois.
- [`docs/esqueleto_tcc.tex`](docs/esqueleto_tcc.tex): esqueleto do texto do
  TCC, parágrafo a parágrafo.
- [`docs/CAPITULO3_ATMOS.md`](docs/CAPITULO3_ATMOS.md): material para o
  capítulo sobre o Atmos (manual, guia, testes e trechos do jogo).
- [`docs/PROPOSTA_ENV_PICO.md`](docs/PROPOSTA_ENV_PICO.md): proposta de
  correção do relógio e de passo fixo no `atmos.env.pico`, com a medição e o
  teste de equivalência.

## Licença

[MIT](LICENSE).
