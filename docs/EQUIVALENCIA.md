# Equivalência entre as versões Lua e Atmos

Parte 4 do apoio ao TCC: um método reproduzível para verificar se a versão
Atmos (`src/atmos`) e a versão Lua
(`src/lua`) fazem a mesma coisa, inspirado no
replay determinístico do `lua_doom`.

**Situação em 23/11/2026: as duas versões são equivalentes.** Em todos os
roteiros (seção 3), com as sementes 1, 2, 3 e 7, **todos os quadros são
iguais**, inclusive a ordem de desenho. Isso vale para cada tela isolada e
para o jogo inteiro pelos `main.lua` e `main.atm` (menu, personalização,
centro, os três minigames, Escape de dentro de um minigame e "Sair").

**Reconferido em 27/11/2026**, com o código atual, para o Cap. 4 do TCC: os
10 roteiros com a semente de cada um e com as sementes 2, 3 e 7, 40
execuções, todos os quadros iguais e nenhuma diferença de ordem de desenho.

**Reconferido em 01/12/2026**, com o roteiro `pega_puffle_cerca` (seção 4):
11 roteiros, 44 execuções, todos os quadros iguais.

---

## 1. Decisões do usuário (23/11/2026)

| Id | Questão | Decisão |
|---|---|---|
| D1 | Qual versão vale quando as duas têm a mesma regra de jeitos diferentes? | **A do Atmos**, a última feita e aprimorada. O que só o Lua tinha entra no Atmos. A versão Lua passa a ser mais orientada a objetos e encapsulada |
| D1a | Personalização e Pega Puffles, alinhados ao Lua na rodada anterior | **Pega Puffles com as regras do Lua**; **personalização com a escolha por clique do Atmos** |
| D2 | `carga_maxima` no Bean Counters: o 2 da cópia de trabalho ou 5 | **5** (o 2 era teste local) |
| D3 | A defasagem de um quadro nas transições | **Aceitar ±1 quadro** como critério. Com o novo laço do Lua (seção 2), a defasagem sumiu e a comparação estrita passou |
| D4 | A personalização em Lua, que não rodava | **Consertar o Lua** |

A primeira rodada, com o Lua como referência para tudo, está nos commits
`b9bbef0` a `2a5f89d`.

## 2. Método

**Ideia.** As mesmas entradas, numa sequência roteirizada e com o tempo
controlado, devem produzir a mesma saída nas duas versões, quadro a quadro.

**O que se compara.** As versões não têm estruturas de dados em comum
(objetos Lua × tasks e `pub` no Atmos). A interface comum é o que cada uma
*desenha* com o pico-sdl. O traço de um quadro é o conjunto dos desenhos
daquele quadro: cada imagem com o retângulo efetivo (arredondado em 4 casas)
e a rotação, e cada texto com o seu retângulo. Os números do jogo (moedas,
placar, vidas, tempo) entram no traço porque são desenhados. A comparação é
de caixa-preta: não exige mudar o código dos jogos.

**Critério.** Dois quadros são iguais se os conjuntos de desenhos são iguais;
a ordem (sobreposição) é conferida à parte e também bate. O comparador mostra
ainda a "janela de ±1 quadro" aceita em D3, que hoje não é necessária.

**O mesmo laço nas duas versões.** O ambiente `atmos.env.pico` faz, a cada
quadro: emite o tempo decorrido, emite o evento de entrada (se houver) e
emite `:draw`. O `main.lua` agora faz o mesmo: `jogo:tempo(dt)`, depois
`jogo:evento(e)`, depois `jogo:desenha()`, com as trocas de tela imediatas.
Por isso não há mais defasagem de um quadro nas transições.

**Passo fixo.** Cada passo vale o período do quadro que o pico de fato
aplica, o valor que `pico.set.expert` devolve em ms inteiros: 16 ms a 60 fps
(62,5 quadros/s). O número de passos de cada volta do laço vem do tempo real
acumulado, com um teto de 5 (*play catch up*, no Nystrom): o
`pico.input.event()` volta antes do fim do quadro quando chega um evento, e
um passo por chamada aceleraria o jogo a cada movimento do mouse. No teste,
o relógio virtual avança exatamente um período por chamada, então há sempre
um passo por quadro. O `main.lua` faz isso, e o Atmos usa um
ambiente próprio (`src/atmos/ambiente.lua`), igual ao `atmos.env.pico`
instalado, mas com o passo fixo e a 60 quadros/s. É o que Nystrom recomenda no
capítulo *Game Loop*, pelo determinismo: o jogo real faz agora o mesmo que o
teste.

Histórico: o `atmos.env.pico` instalado emite o `ms` devolvido por
`pico.input.event()`, que conta só a espera, não o tempo gasto processando o
quadro (medido: com 5 ms de trabalho por quadro, 1 s real virava 0,67 s de
jogo; com 12 ms, 0,25 s). As duas versões usavam esse valor, e a que gasta
mais por quadro (o Atmos) andava mais devagar no jogo real. A primeira
correção usou o tempo real entre chamadas de `pico.get.now()`; o passo fixo a
substituiu.

**O tempo do Atmos, reproduzido no Lua.** No runtime do Atmos, um `await` de
tempo começa do zero (não herda o excedente do anterior), soma os `:clock`
*seguintes* ao da sua criação e acorda quando a soma alcança o prazo. O
`Temporizador` do Lua conta do mesmo jeito, em microssegundos, e as classes
só avançam um prazo a partir do passo seguinte ao da criação. A ordem dos
passos dentro do quadro segue a ordem em que o Atmos percorre a árvore de
tasks (filhos antes do pai, na ordem do código).

**Fontes de não determinismo e como foram eliminadas** (instrumentação só de
teste, em `tests/equiv/harness.lua`):

| Fonte | No teste |
|---|---|
| relógio real e espera do modo *expert* | as duas versões usam passo fixo (o período devolvido por `pico.set.expert`) e não leem o relógio. O harness troca `pico.set.expert` por uma versão sem espera que devolve o mesmo período, e `pico.get.now` por um relógio virtual (quadro × período), que só o modo de tempo real do ambiente proposto lê |
| `math.random` | `math.randomseed` semeia sempre com `EQ_SEED`. As duas versões semeiam uma vez, no início |
| entrada do usuário | vem do roteiro: um evento por quadro, no máximo; o mouse é posicionado com o `pico.set.mouse` real |
| ordem de `pairs` | o Lua 5.4 sorteia a semente do hash de strings, e a ordem de `pairs` em chaves string pode mudar entre execuções. As paredes do cercado viraram uma lista de ordem fixa nas duas versões (U8); não restou `pairs` sobre estado |
| janela e GPU | o pico-sdl real roda no driver `offscreen` do SDL (sem janela) |

**Isolamento.** `tests/equiv/entrada.lua` e `entrada.atm` começam direto numa
tela (`# tela: <nome>` no roteiro) e terminam quando ela termina.

**Erros.** Se uma das versões para com erro, o comparador escreve `ERRO`
depois do resumo: dois programas que param no primeiro quadro não podem
passar por "todos os quadros iguais".

## 3. Arquivos e como reproduzir

| Arquivo | Papel |
|---|---|
| `tests/equiv/harness.lua` | instrumentação: relógio, entrada, semente, registro do traço, modo controlador e capturas de tela (`EQ_FOTOS`, usadas no README) |
| `tests/equiv/run_lua.lua`, `run_atm.lua` | rodam cada versão sob a instrumentação |
| `tests/equiv/entrada.lua`, `entrada.atm` | entradas de teste que começam numa tela |
| `tests/equiv/compare.lua` | compara dois traços |
| `tests/equiv/run.sh` | roda um roteiro nas duas versões e compara |
| `tests/equiv/roteiros/*.txt` | roteiros |
| `tests/equiv/gen_cercar.py`, `controles/bean.lua`, `controles/cerca.lua` | geradores de roteiros (pastoreio dos puffles; jogador do Bean Counters; puffle empurrado contra a cerca) |
| `tests/equiv/proposta_env/` | `atmos.env.pico` proposto, o `ambiente.lua` que o configura e `medir_tempo.lua` (`PROPOSTA_ENV_PICO.md`); usado com `EQ_AMBIENTE` |
| `tests/equiv/mutacoes.py` | teste de sensibilidade: mutações nas duas versões (seção 4.1) |
| `tests/equiv/cobertura.py`, `cobertura.lua` | cobertura das linhas pelos roteiros (seção 4.2) |
| `tests/equiv/out/` | traços gerados (fora do git) |

```bash
sh tests/equiv/run.sh tests/equiv/roteiros/fluxo.txt
```

```bash
for r in tests/equiv/roteiros/*.txt; do sh tests/equiv/run.sh "$r" "" 0 | grep -E '^(==|RESUMO)'; done
```

Argumentos de `run.sh`: roteiro, semente (vazio: a do roteiro, `# semente: N`,
ou 1) e quantos quadros divergentes mostrar. O código de saída é 0 quando
todos os quadros batem.

Formato do roteiro (o quadro é o número da chamada a `pico.input.event`, a
partir de 1):

```
# tela: dojo          (opcional: começa direto nesta tela)
# semente: 41         (opcional)
1 mouse 0.5 0.5       posiciona o mouse (fração da janela)
10 click 0.9 0.88     clique (mouse.button.dn), posicionando antes
30 key Right          tecla pressionada (key.dn)
90 keyup Right        tecla solta (key.up)
650 quit              encerra
```

**Modo controlador.** Para gerar roteiros que joguem de verdade:
`EQ_CONTROLE=<script.lua>` faz o harness chamar, a cada quadro, uma função
que recebe os desenhos do quadro anterior e devolve o comando do quadro;
`EQ_GRAVA=<arquivo>` guarda o roteiro gerado. O roteiro sai fixo e é rodado
nas duas versões como qualquer outro. Exemplo, da pasta da versão Lua:

```bash
SDL_VIDEODRIVER=offscreen EQ_TELA=bean_counters EQ_SEED=41 EQ_ROTEIRO=roteiro_vazio.txt EQ_TRACO=/tmp/t.trc EQ_CONTROLE=../../tests/equiv/controles/bean.lua EQ_GRAVA=/tmp/gerado.txt lua5.4 ../../tests/equiv/run_lua.lua
```

## 4. Roteiros e resultados

| Roteiro | Tela | O que exercita | Quadros iguais |
|---|---|---|---|
| `smoke.txt` | jogo inteiro | *hover* no menu, "Jogar", entrada no centro | 40/40 |
| `person.txt` | personalização | *hover* sobre cores (sem efeito), clique numa cor, outra cor, "Voltar" | 80/80 |
| `centro.txt` | centro | caminhada, troca de destino, chegada ao Dojo pela hitbox e o Dojo aninhado | 600/600 |
| `dojo.txt` | Dojo | três rodadas até o prêmio (100 moedas) | 525/525 |
| `bean_counters.txt` | Bean Counters | idas e vindas segurando as setas, até perder as vidas | 900/900 |
| `bean_counters_jogo.txt` (semente 83) | Bean Counters | jogador gerado: enche as duas pilhas e vence (110 moedas, 2 vidas); sobrecarrega uma vez | 3876/3876 |
| `bean_counters_sobrecarga.txt` (semente 24) | Bean Counters | jogador gerado: pega o 6º café, é derrubado e perde as 3 vidas | 1908/1908 |
| `pega_puffle.txt` | Pega Puffles | o mouse numa curva: empurrões entre puffles e 3 fugas | 901/901 |
| `pega_puffle_cercar.txt` | Pega Puffles | pastoreio (gerado para a velocidade 0,3 e o passo de 16 ms): paredes, 5 capturas, 1 fuga, fim pelo tempo de 100 s (50 moedas) | 6250/6250 |
| `pega_puffle_cerca.txt` (semente 120) | Pega Puffles | gerado por `controles/cerca.lua`: o puffle roxo nasce sobre o topo da parede esquerda do cercado, e o mouse o empurra contra a parede, sobre o topo e depois pela face de fora, até o canto com a parede de baixo; é o que faz o deslizamento na cerca rodar (seção 4.1) | 260/260 |
| `fluxo.txt` | jogo inteiro | personaliza a cor, ganha o Dojo, volta ao centro, sai do Pega Puffles e do Bean Counters com Escape, "Sair" | 1550/1550 |

Com as sementes 2, 3 e 7, todos os roteiros também dão todos os quadros
iguais (44 execuções).

**Passo fixo (25/11/2026).** Com o passo fixo (seção 2), o tempo de cada
quadro mudou de 16 ou 17 ms para 16 ms exatos (o período do pico a 60 fps).
As duas versões continuaram iguais quadro a quadro, mas os três roteiros
gerados deixaram de chegar ao fim pretendido, porque foram calculados para o
relógio antigo, e foram gerados de novo: `bean_counters_jogo` e
`bean_counters_sobrecarga` com o mesmo controlador (`controles/bean.lua`,
agora com a gravidade por quadro de 16 ms), nas sementes 83 e 24;
`pega_puffle_cercar` com o `gen_cercar.py`. O pastoreio gerado não fecha mais
o cercado antes do fim do tempo (com o passo de 16 ms e intervalos de 20, 30
e 40 quadros): o roteiro agora termina pelo tempo de 100 s, com 5 capturas.
Isso cobre o fim por tempo, que antes não tinha roteiro, mas deixa o fim por
"todos capturados" sem roteiro. As mutações da seção 4.1 foram refeitas em
30/11, com o código atual e por script.

**Recuperação do pinguim (28/11/2026).** No Atmos, o pinguim do Bean
Counters passou a emitir `:pinguim.recuperado` depois dos 2 s atordoado, e o
movimento e o lançador esperam esse aviso em vez de cada um contar 2 s
(`ESTADO_COMPARTILHADO.md`). Os 10 roteiros, com as sementes 1 (ou a do
roteiro), 2, 3 e 7, continuam com todos os quadros iguais (40 execuções).
Mutação de controle: sem o `emit :pinguim.recuperado`, o
`bean_counters_sobrecarga` diverge a partir do quadro 1102.

**Ambiente proposto.** Os roteiros também foram rodados com a versão Atmos
usando o `atmos.env.pico` proposto em `PROPOSTA_ENV_PICO.md`, no lugar do
`ambiente.lua` (`EQ_AMBIENTE`), nos modos de passo fixo e de tempo real:
todos os quadros iguais.

**Vitória no Bean Counters.** Com o movimento contínuo e a hitbox menor
(seção 5.4), o controlador enche as duas pilhas de 10 no roteiro
`bean_counters_jogo`. Antes, a vitória só tinha sido conferida em cópias com
pilhas de 2; foi esse teste que achou no Lua a plataforma que ainda recebia
cafés com as duas pilhas cheias.

### 4.1 Sensibilidade (mutações)

O `tests/equiv/mutacoes.py` aplica 34 mutações, uma de cada vez, 17 em cada
versão. Cada uma troca um trecho exato do código numa cópia da versão; o
script roda os roteiros do minigame, depois `fluxo` e `smoke`, e compara o
traço com o da outra versão sem mudança. Primeiro tenta a semente de cada
roteiro e depois as sementes 2, 3 e 7, parando no primeiro roteiro que
diverge. Antes das mutações, o script grava os traços de referência das duas
versões (todos os roteiros × 4 sementes) e confere que são iguais.

As mutações são as 15 do teste feito à mão em 23/11, levadas ao código de
hoje, e as contrapartes de cada uma na outra versão, onde a linha existe. A
lista completa está no script. Entram ainda mutações de ordem só do Atmos
(a ordem de criação das tarefas e dos detectores de colisão) e duas do Dojo,
nas duas versões. Saiu a da espera de 250 ms da plataforma, que já não
existe no código. Rodada em 01/12/2026, com o código de `src/` sem mudança
desde `b53461f` e já com o roteiro `pega_puffle_cerca`, em cerca de 17 min:

```bash
python3 -I tests/equiv/mutacoes.py
```

| Id | Versão | Categoria | Mutação | Resultado | Roteiro (semente) | Quadro | Contraparte |
|---|---|---|---|---|---|---|---|
| BL1 | Lua | prazo | bloqueio da plataforma conta no passo em que nasce | diverge | bean_counters_jogo (própria) | 258 | BA2 |
| BL2 | Lua | ordem | bloqueio avança antes da entrega, no mesmo passo | diverge | bean_counters_jogo (própria) | 258 | — |
| BL3 | Lua | aviso | troca do prazo de lançamento pelo aviso do pinguim ignorada | igual | — | — | — |
| BL4 | Lua | prazo | prazo do fim conta no passo em que nasce | diverge | bean_counters_jogo (própria) | 3875 | BA3 |
| BL5 | Lua | ordem | cargas andam depois do pinguim | diverge | bean_counters_jogo (própria) | 80 | — |
| BL6 | Lua | regra | velocidade sem o "+1" da carga máxima | diverge | bean_counters_jogo (própria) | 193 | BA6 |
| BL7 | Lua | ordem | atordoamento acaba antes das colisões do mesmo passo | igual | — | — | — |
| BA1 | Atmos | aviso | sem o aviso de recuperação (:pinguim.recuperado) | diverge | bean_counters_jogo (própria) | 2346 | — |
| BA2 | Atmos | prazo | bloqueio da plataforma um passo mais curto | diverge | bean_counters_jogo (própria) | 258 | BL1 |
| BA3 | Atmos | prazo | fim um passo mais curto | diverge | bean_counters_jogo (própria) | 3875 | BL4 |
| BA4 | Atmos | ordem | detectores de colisão em ordem trocada (plataforma antes das cargas) | igual | — | — | — |
| BA5 | Atmos | ordem | lançador criado antes do pinguim | igual | — | — | — |
| BA6 | Atmos | regra | velocidade sem o "+1" da carga máxima | diverge | bean_counters_jogo (própria) | 193 | BL6 |
| BA7 | Atmos | aviso | lançador ignora o aviso de atordoamento | diverge | bean_counters_jogo (própria) | 2226 | — |
| PA1 | Atmos | regra | cerca soma a direção deslizada, em vez de substituí-la | diverge | pega_puffle_cerca (própria) | 1 | PL1 |
| PA2 | Atmos | regra | empurrão com o sinal trocado | diverge | pega_puffle_cercar (própria) | 1 | PL2 |
| PA3 | Atmos | regra | raio do empurrão 0,06 | diverge | pega_puffle_cercar (própria) | 2 | PL3 |
| PA4 | Atmos | ordem | teste de fuga depois de andar | diverge | pega_puffle_cercar (própria) | 1291 | PL4 |
| PA5 | Atmos | regra | passo 1% maior | diverge | pega_puffle_cercar (própria) | 1 | PL5 |
| PA6 | Atmos | regra | fator da cerca 0,2 | igual | — | — | PL6 |
| PA7 | Atmos | regra | empurra também os puffles que já fugiram | igual | — | — | PL7 |
| PA8 | Atmos | ordem | as duas fases do passo em ordem trocada | diverge | pega_puffle_cercar (própria) | 1 | PL8 |
| PL1 | Lua | regra | cerca soma a direção deslizada, em vez de substituí-la | diverge | pega_puffle_cerca (própria) | 1 | PA1 |
| PL2 | Lua | regra | empurrão com o sinal trocado | diverge | pega_puffle_cercar (própria) | 1 | PA2 |
| PL3 | Lua | regra | raio do empurrão 0,06 | diverge | pega_puffle_cercar (própria) | 2 | PA3 |
| PL4 | Lua | ordem | teste de fuga depois de andar | diverge | pega_puffle_cercar (própria) | 1291 | PA4 |
| PL5 | Lua | regra | passo 1% maior | diverge | pega_puffle_cercar (própria) | 1 | PA5 |
| PL6 | Lua | regra | fator da cerca 0,2 | igual | — | — | PA6 |
| PL7 | Lua | regra | empurra também os puffles que já fugiram | igual | — | — | PA7 |
| PL8 | Lua | ordem | as duas fases do passo em ordem trocada | diverge | pega_puffle_cercar (própria) | 1 | PA8 |
| DL1 | Lua | regra | prêmio do empate 40 | diverge | fluxo (3) | 705 | DA1 |
| DA1 | Atmos | regra | prêmio do empate 40 | diverge | fluxo (3) | 705 | DL1 |
| DL2 | Lua | prazo | resultado um passo mais curto | diverge | dojo (própria) | 134 | DA2 |
| DA2 | Atmos | prazo | resultado um passo mais curto | diverge | dojo (própria) | 134 | DL2 |

**Resultado: 26 de 34 detectadas, 13 de 17 em cada versão.** Os 13 pares
de contrapartes dão o mesmo resultado nas duas versões: os dois divergem no
mesmo quadro, ou nenhum dos dois diverge. Nenhuma mutação derrubou a versão
mutada. BA7 não é contraparte de BL3: ignora o atordoamento o tempo todo,
enquanto BL3 só muda o passo em que o prazo de lançamento acaba junto com a
batida. As oito não detectadas são de dois tipos:

- **Cinco não mudam o comportamento.**
  - PA6 e PL6: a direção só é usada normalizada, no passo
    (`Vetor.normalize`, em `puffle.lua:87` e `puffle.atm:54`), e o fator
    0,2 em vez de 0,1 não muda a direção. Era a equivalente do teste feito
    à mão.
  - PA7 e PL7: o puffle que foge sai da lista, na versão Lua (`tira_mortos`,
    em `pega_puffles.lua:46`), ou da *pool*, na versão Atmos, antes da fase
    de direção do passo seguinte, e o teste que a mutação retira nunca é
    falso. Conferido numa cópia instrumentada da versão Atmos: no
    `pega_puffle_cercar`, um puffle foge com as sementes 1 e 2, e o laço do
    empurrão nunca o vê, em nenhuma das quatro sementes.
  - BA5: a carga nasce no caminhão, em (0,85; 0,5), longe da hitbox do
    pinguim (y entre 0,72 e 0,88), e só anda no passo seguinte em qualquer
    ordem, porque a tarefa criada durante uma reação não acorda com o mesmo
    evento.
- **Três só pesam quando dois fatos coincidem num mesmo passo.**
  - BL3: o prazo de lançamento acaba no passo em que o pinguim é atingido.
    No teste feito à mão, ela divergia no quadro 698 do roteiro antigo.
  - BL7: uma carga atinge o pinguim no passo em que o atordoamento acaba.
  - BA4: o pinguim toca a plataforma e uma carga no mesmo passo.

**O deslizamento na cerca.** Na rodada de 30/11, sem o `pega_puffle_cerca`,
as quatro mutações da cerca (PA1, PA6, PL1, PL6) passavam, e o resultado era
24 de 34: a cobertura (seção 4.2) mostrava `Puffle:desliza` e `slide_cerca`
nunca executados. Como o passo que entraria numa parede é bloqueado, um
puffle só fica sobreposto a uma parede se nascer sobre ela, e o
`pega_puffle_cercar` gerado de novo para a velocidade de 0,3 (seção 5.4) não
tem esse caso. No teste feito à mão, com o código antigo, a cerca somando a
direção divergia no quadro 551 do roteiro de então. Com o roteiro novo (semente 120),
PA1 e PL1 divergem no quadro 1; PA6 e PL6 são equivalentes.

**Ordem.** Na versão Lua, trocar a ordem das chamadas no passo foi detectado
três vezes (BL2, BL5, PL8) e uma vez não (BL7, por coincidência). Na versão
Atmos, trocar as fases do Pega Puffles também foi detectado (PA8). Trocar a
ordem de criação de duas tarefas do Bean Counters não mudou nada nos
roteiros: em BA5, porque não há efeito; em BA4, por coincidência.

**Teste anterior, feito à mão (23/11/2026).** Nele, as 15 mutações foram
medidas antes das melhorias da seção 5.4, com os roteiros de então: as do
Pega Puffles só na versão Atmos, e as do Bean Counters só na versão Lua. O
comparador detectou 11, e havia 2 equivalentes e 2 não detectadas. A da
espera de 250 ms da plataforma era equivalente e saiu com a espera, das duas
versões.

### 4.2 Cobertura das linhas

O `tests/equiv/cobertura.py` roda os onze roteiros, com a semente de cada
um, sob um hook de linha (`tests/equiv/cobertura.lua`). O hook é ligado
também em cada corrotina, que é como as tarefas do Atmos executam. O script
conta as linhas executadas sobre as linhas que têm instrução no bytecode
(`luac5.4 -l -l`). No Atmos, essas linhas são as do Lua gerado pelo
compilador, que mantém as linhas do `.atm`. Os programas são os de
`tools/metricas.py`. Rodada em 01/12/2026, já com o `pega_puffle_cerca`
(cerca de 7 min sem `--reusa`):

```bash
python3 -I tests/equiv/cobertura.py --linhas
```

| Programa | Lua: executáveis | executadas | % | Atmos: executáveis | executadas | % |
|---|---|---|---|---|---|---|
| main e jogo (fluxo de telas) | 71 | 71 | 100 | 20 | 20 | 100 |
| menu | 33 | 31 | 94 | 28 | 28 | 100 |
| personalização | 62 | 62 | 100 | 66 | 66 | 100 |
| centro | 144 | 142 | 99 | 114 | 113 | 99 |
| dojo | 143 | 137 | 96 | 87 | 85 | 98 |
| bean counters | 294 | 293 | 100 | 207 | 207 | 100 |
| pega puffles | 142 | 142 | 100 | 139 | 139 | 100 |
| utilitários e componentes | 82 | 82 | 100 | 56 | 56 | 100 |
| **total** | **971** | **960** | **99** | **717** | **714** | **100** |

Sem o `pega_puffle_cerca`, eram 953 linhas na versão Lua (98%) e 708 na
versão Atmos: o deslizamento dos puffles na cerca (`puffle.lua:45-51` e
`:68`; `puffle.atm:118-123`) não rodava em nenhum roteiro.

**O que nenhum roteiro executa**, com a semente de cada roteiro:
- o empate e a derrota no Dojo: `dojo.lua:107-108` e `dojo.atm:63`;
- duas cartas do mesmo elemento em que a do jogador perde ou empata:
  `carta.lua:43-44` e `dojo.atm:106`;
- um clique fora dos botões do menu (`menu.lua:29-30`) e fora das cartas
  (`dojo.lua:90-91`);
- o passo que alcança exatamente o ponto clicado na praça:
  `centro/pinguim.lua:41` e `:72`, e `pinguim.atm:62`;
- o lançamento de uma carga para a direita (`carga.lua:29`).

O empate acontece no `fluxo` com a semente 3, e por isso a mutação DL1 é
detectada lá.

**Na versão Atmos, o número é um limite superior.** O código que fecha um
bloco fica na linha do último token do bloco, e essa linha conta como
executada mesmo quando o corpo não roda. Por exemplo, o braço `else => 0`
do prêmio do Dojo (`dojo.atm:64`) aparece executado, porque a linha também
guarda o fim da tarefa, embora nenhum roteiro perca o Dojo
(`dojo.lua:108` não roda). Na versão Lua, a contagem é exata. A primeira
instrução de cada arquivo (`VARARGPREP`) não dispara o hook e fica fora das
executáveis.

## 5. Divergências encontradas e como foram resolvidas

### 5.1 Erros que o teste encontrou

| Versão | Erro | Commit |
|---|---|---|
| Atmos | Bean Counters: com o pinguim cheio, um `until` dentro do laço de colisões encerrava o laço, e o pinguim ficava imune até o fim | `e2964a8` |
| Atmos | Bean Counters: a integração passo a passo da carga contava a gravidade duas vezes; o café nunca girava (`pub.tipo`) | `b013989` |
| Atmos | Dojo: um prédio clicado no centro, vivo por baixo do minigame, emitia `:clicked`, e o Dojo o tomava por uma carta | `1a3b6f1` |
| Atmos | menu: fundo no tamanho natural da imagem; centro: pinguim parado virado para leste | `7b0b8f2`, `3b24142` |
| as duas | centro: escolher avermelhado, ciano ou vermelho derrubava o jogo (faltam os sprites); `azul_fraco/090.png` estava salvo como `3.png` | `2d7c1df` |
| as duas | Pega Puffles: paredes percorridas com `pairs` (ordem variável) | `3909138`, `bc84248` |
| Lua | personalização não rodava (API antiga do pico, campo `text.fixo`) | `b9bbef0` |
| Lua | Pega Puffles: remover o puffle que fugiu dentro do `ipairs` pulava o seguinte | `3909138` |
| Lua novo | Bean Counters: a plataforma recebia cafés com as duas pilhas cheias | `cdcf1b4` |

### 5.2 Regras que eram diferentes

Com D1, as regras do Atmos passaram para o Lua, e o que só o Lua tinha passou
para o Atmos:

| Tela | Do Atmos para o Lua | Do Lua para o Atmos |
|---|---|---|
| fluxo | minigames dentro do centro; Escape no centro (e num minigame) volta ao menu; a cor escolhida vale no centro | títulos de janela por tela; `grid=false`; 60 quadros/s |
| personalização | escolha da cor por clique | o quadro em grade 7 × 5 (rodada anterior) |
| centro | cafeteria em x = 0,20; chegada pela hitbox (0,08 × 0,10 contra 0,21 × 0,21); pinguim com altura 0,2 | — |
| Dojo | 4 cartas, sem água; 2 s de resultado; mãos rearrumadas na hora da jogada; vitórias por rodada | — |
| Bean Counters | café com o pinguim cheio derruba e tira vida; passo `10·(6 − carga)/6`; primeira carga após 0,5 s; o caminhão para 2 s e volta lançando; fim 0,5 s depois; espera de 250 ms na plataforma; neve atrás das cargas | — |
| Pega Puffles | — | as regras do Lua, em duas fases por quadro (rodada anterior, `bc84248`) |

### 5.3 Organização do Lua (pedido de mais orientação a objetos)

A versão Lua foi reescrita em classes (`dfa8702`, `cdcf1b4`, `a2d041e`):
`Objeto` é a classe base (herança por metatabelas, `extend`/`new`/`init`) com
os ganchos `tempo`, `evento` e `desenha`; `Jogo` guarda o estado entre telas e
as transições; cada tela e cada entidade guarda o próprio estado e só expõe
métodos (antes, os dados de cada tela ficavam em `gameState`, e as telas
mexiam diretamente nos campos das entidades). O pinguim do Bean Counters
avisa o minigame por métodos de um observador (`ao_coletar`, `ao_entregar`,
`ao_ser_atingido`). `timer.lua` (relógio real) e `vetor.lua` saíram.

### 5.4 Melhorias da física e do código (mesmas nas duas versões)

| Melhoria | Onde |
|---|---|
| Pinguim do Bean Counters anda enquanto a seta está pressionada, com `dt` (antes: um passo por repetição de tecla do sistema) | `bean_counters/pinguim` |
| Hitbox do pinguim menor que o sprite (0,08 × 0,16) | `bean_counters` |
| Café gira de forma contínua, pela direção da velocidade; layers das cargas criados uma vez por partida; `G` e `ESCALA_TEMPO` nomeados | `bean_counters/carga`, `bean_counters` |
| Plataforma sem a espera redundante de 250 ms | `bean_counters/plataforma` |
| Pinguim da praça para no ponto quando o passo o alcançaria (antes podia passar do ponto e seguir andando) | `centro/pinguim` |
| Puffles com velocidade por tempo (0,3 da tela por segundo, valor escolhido pelo usuário) e paredes que bloqueiam o passo que entraria nelas | `pega_puffles/puffle` |
| Atmos: `emit` dirigido a uma task (`XClickable(alvo, me)`, `XCollidable(alvo, me, outros)`, `emit @(jogo)`), em vez de níveis numéricos; `Image(rect, path)`; `Image_Hover` em um laço só; `Botao` feito sobre `Predio`; `vetor.atm` só com o que é usado; `cor.atm` removido; Dojo com `pos()` e a tabela `VENCE` | `src/atmos` |
| Lua: o destaque dos botões é decidido no desenho, como no Atmos; dependências do pinguim no construtor; `tira_mortos` em `util/lista.lua` | `src/lua` |

O roteiro `pega_puffle_cercar` foi gerado de novo para a velocidade 0,3; os do Bean Counters foram gerados
de novo com o controlador segurando as setas (`key`/`keyup`).

## 6. Limitações

- Três mutações não equivalentes não são detectadas pelos roteiros atuais
  (seção 4.1): as três pedem uma coincidência num mesmo passo.
- O relógio virtual dá exatamente um passo por quadro, e a recuperação de
  atraso do laço de passo fixo (`MAX_PASSOS`) nunca roda nos roteiros.
- A comparação vê o que é desenhado. Estado que não aparece na tela só é
  conferido pelos efeitos que tem depois (por exemplo, o placar só aparece
  como texto).
