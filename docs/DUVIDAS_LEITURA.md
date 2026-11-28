# Dúvidas da leitura (Nystrom, para a seção 2.1)

Registro das dúvidas que surgirem na leitura dos capítulos essenciais de
*Game Programming Patterns* e das respostas, com o que cada uma traz para o
texto. A seção 2.1 do esqueleto (`esqueleto_tcc.tex`, parágrafos P1 a P5) é
o destino da maior parte.

Formato de cada entrada: a pergunta, a resposta curta (com a evidência no
livro ou no código) e onde entra no texto.

Ordem de leitura: State (p. 97–116 do PDF), Game Loop (p. 133–147), Update
Method (p. 148–163).

## State

### 1. Eu poderia ter usado enums para os estados no Lua, agrupando o comportamento de cada estado, como no exemplo da heroína?

**Resposta.** Sim, em quatro lugares. Hoje esses estados estão implícitos: são
campos que valem `nil` ou um temporizador, e o estado é deduzido de
"existe ou não". O enum dá nome ao estado e impede combinações inválidas, como
o livro propõe em *Enums and Switches*. O Centro já foi convertido assim
(item A1 do `ADEQUACOES_NYSTROM.md`: `fase` = `"praca"` ou `"minigame"`).

| Onde | Estado implícito hoje | Com enum |
|---|---|---|
| Pinguim do Bean Counters (`bean_counters/pinguim.lua`) | `tonto` (nil ou temporizador) e `bloqueio` (nil ou temporizador) | duas máquinas concorrentes (*Concurrent State Machines*): `estado` = `"normal"`/`"tonto"` e `plataforma` = `"livre"`/`"bloqueada"`; as ações de entrada e saída do "tonto", hoje separadas em `pega` e `tempo`, viram `entra_tonto()` e `sai_tonto()` (*Enter and Exit Actions*) |
| Dojo (`dojo/dojo.lua`) | `espera == nil` significa "esperando o clique"; com temporizador, "mostrando o resultado" | `fase` = `"escolhendo"`/`"mostrando"` |
| Carta (`dojo/carta.lua`) | `resultado == nil` significa "na mão"; com valor, "no campo de batalha" | `estado` = `"mao"`/`"jogada"` (o resultado vira só dado) |
| Bean Counters (`bean_counters/bean_counters.lua`) | `lancamento` trocado por um prazo de 2 s (caminhão parado); `fim` nil ou temporizador | `caminhao` = `"lancando"`/`"parado"`, `fase` = `"jogando"`/`"acabando"` |

O pinguim da praça (`ponto == nil` significa parado) também cabe, mas rende
pouco.

**O que o enum não resolve.** O temporizador continua: ele é o dado do
estado (o livro chama isso de estado com dados próprios, em *Where Are the
State Objects?*). As transições continuam espalhadas entre `evento` e
`tempo`, e a ordem dos passos dentro do quadro continua importando. Ou seja:
o enum melhora a leitura, mas o estado continua fora da pilha (*stack
ripping*). No Atmos, o nome do estado é a própria linha do código (`await
2s`).

**Onde entra no texto.**
- 2.1, P4 (máquinas de estados): o exemplo da heroína e o enum, com o
  Centro (`fase`) como caso do jogo.
- Capítulo 5: na comparação do pinguim atordoado e da rodada do Dojo, o
  argumento de que mesmo com a máquina de estados explícita, que é a forma
  que o livro recomenda, o estado e o seu prazo continuam em campos. É a
  mesma comparação do estudo do Pingus (máquina de estados × `await`).
- A conversão entra na revisão segundo Nystrom (Capítulo 4).

**Feito (26/11/2026).** Os quatro casos foram convertidos (item A9 do
`ADEQUACOES_NYSTROM.md`), e as duas versões continuam equivalentes quadro a
quadro. Efeito nas métricas: o Lua ficou mais legível, mas maior (Bean
Counters de 288 para 312 linhas e de 32 para 37 campos; condicionais de 22
para 23, contra 7 no Atmos). Vale como argumento no Capítulo 5: a forma que
o livro recomenda tem um custo de código que o Atmos não paga.

### 2. O padrão State completo (uma classe por estado, como o `DuckingState` com `chargeTime_`) seria engenharia demais no meu projeto?

**Resposta.** Para as máquinas pequenas, sim; para as grandes, o projeto já
usa o padrão.

- **Máquinas pequenas** (o "tonto" e o acesso do pinguim, o lançador, a
  rodada do Dojo, a carta): dois estados cada, com pouco comportamento. Uma
  classe por estado daria cerca de dez classes novas, mais a troca de objetos
  nas transições, para o que hoje é um enum e um prazo. O próprio Nystrom
  avisa que nem todo desvio precisa de despacho dinâmico ("às vezes um `if` é
  tudo de que você precisa", em *The State Pattern*), e o capítulo de
  arquitetura desaconselha abstração que não se paga.
- **Máquinas grandes**: o padrão já está lá. O `Jogo.tela` é o padrão State:
  cada tela (menu, personalização, praça) é um objeto com os seus próprios
  `tempo`, `evento` e `desenha`, e o `Jogo` delega à tela corrente. O
  `Centro.atual` (o pinguim ou o minigame) também. São estados instanciados,
  com dados próprios, como o `DuckingState` com o `chargeTime_` (*Where Are the
  State Objects?*).
- **O `chargeTime_` é o análogo do `prazo_tonto`.** Com uma classe
  `TontoState`, o prazo morreria junto com o estado, o que é elegante; mas ele
  continuaria num campo, agora do objeto de estado, e não na pilha.

**Onde entra no texto.**
- 2.1, P4: o padrão State, com o `Jogo.tela` como exemplo do jogo, e o enum
  para as máquinas pequenas, seguindo a própria recomendação do livro.
- Capítulo 5: o argumento de que nem o padrão completo tira o prazo de um
  campo; o `chargeTime_` do livro é o mesmo problema do `prazo_tonto`. No
  Atmos, a contagem é o `await 2s`.

### 3. "Uma máquina consumir a entrada para a outra não recebê-la": é o problema dos puffles? (p. 112 do PDF)

**Resposta.** Não há um caso assim nos puffles. Lá, todos os puffles reagem
ao mesmo mouse de propósito: cada um foge sozinho, e a entrada deve chegar a
todos. O caso do projeto que encaixa no trecho é outro: **o clique que chega
a duas máquinas ao mesmo tempo**, no Atmos, os prédios da praça e o Dojo.
Os prédios continuavam vivos durante o minigame e recebiam o mesmo
`:clicked`, que chegava ao Dojo como se fosse uma carta. A correção foi um
filtro no próprio receptor (`dojo.atm:35`, `await <:clicked until
(it.me.pub.id == :player)>`), não um consumo da entrada. No Lua, o
problema não aparece porque o Centro só repassa o clique aos prédios na fase
`"praca"` (`centro.lua:74`): o hospedeiro decide quem recebe, o que equivale
a consumir a entrada.

**Onde entra.** Capítulo 5 (erros de alcance do Atmos), como ilustração do
problema que o Nystrom descreve para máquinas concorrentes.

### 4. Comparar Lua e Atmos nas máquinas de estados concorrentes (p. 112)

**Resposta.** O pinguim do Bean Counters tem três máquinas ao mesmo tempo:
o "tonto", o acesso à plataforma e o movimento.

- **Lua** (`bean_counters/pinguim.lua:117`, `tempo`): as máquinas são enums
  (`estado`, `acesso`) num mesmo método, e a coordenação é exatamente o que o
  Nystrom chama de "testes `if` grosseiros no estado da outra máquina": a
  coleta só acontece se `self.estado == "normal"` (`:120`), a entrega só se
  `self.acesso == "livre"` (`:124`), o movimento só se `estado` for normal
  (`:134`).
- **Atmos** (`bean_counters/pinguim.atm`): cada máquina é uma task própria:
  a entrega com `toggle` (`:28-42`), as colisões com `await 2s` (`:48-62`),
  o movimento com `watching :pinguim.atordoado` (`:87-100`). A coordenação
  é por evento (`:pinguim.atordoado`, `:pinguim.coleta`): cada task reage ao
  aviso, em vez de consultar o estado da outra.

Com 2 + 2 estados (e não 2 × 2), as duas versões evitam a explosão de
combinações que o livro mostra (p. 111). A diferença está na coordenação:
`if` no estado da outra máquina (Lua) ou evento (Atmos).

**Onde entra.** 2.1 (uma frase sobre máquinas concorrentes, com o pinguim)
e Capítulo 5 (a comparação).

### 5. Máquinas hierárquicas: "implementar uma vez e reaproveitar em todos os estados" seria como os componentes que fiz no Atmos? Dá para fazer em Lua? (p. 112)

**Resposta.** São coisas diferentes.

- **Hierarquia de estados** é um superestado que trata uma entrada comum a
  vários subestados (no livro, "no chão" trata o pulo para "parado", "andando"
  e "abaixado"). No projeto, o caso é o **Escape do Centro**: vale tanto na
  praça quanto dentro de um minigame. No Atmos, o superestado é estrutural:
  `watching :key.dn until (it.key == :Escape) { loop { ... } }`
  (`centro.atm:38`), que envolve as duas fases. No Lua, o Centro testa o
  Escape antes de repassar o evento à fase corrente (`centro.lua:78`): é o
  "sobe até o superestado" feito à mão, como o livro sugere com herança ou
  com uma pilha.
- **Componentes** (`XClickable`, `XCollidable`, `Image_Hover`) são
  reaproveitamento por composição (o padrão *Component*), não hierarquia de
  estados. Em Lua dá para fazer: um objeto guarda outros objetos que cuidam
  de uma parte (um "clicável", um "colisor") e repassa a eles `tempo`,
  `evento` e `desenha`. O projeto não faz isso; usa herança (`Predio` herda de
  `Botao`). Fazer custaria a ligação entre as partes (quem chama quem), que no
  Atmos vem de graça: cada componente é uma task que reage aos eventos.

**Onde entra.** 2.1 (hierarquia, em uma frase, com o Escape) e Capítulo 5
(composição: componentes do Atmos × herança e classe monolítica no Lua).

### 6. Atmos seria um *planning system*? E os nós de *behavior tree* (sequência, seletor, paralelo, decoradores) seriam como o `par :all`/`par :any`? (p. 115)

**Resposta.**

- **Planning, não.** Um sistema de planejamento procura uma sequência de
  ações que leva a um objetivo (busca num espaço de estados). O Atmos não
  procura nada: executa o código que o programador escreveu. Ele está do lado
  das máquinas de estados e das *behavior trees* (comportamento escrito), não
  do planejamento (comportamento buscado).
- **Behavior trees, sim, há uma correspondência forte:**

| Nó de *behavior tree* | Em Atmos |
|---|---|
| Sequência (filhos em ordem) | código em sequência: `await A` e depois `await B` |
| Seletor ou *fallback* (tenta alternativas até uma dar certo) | `catch` em volta de uma tentativa, ou um laço que tenta a próxima; não há primitiva pronta |
| Paralelo | `par :all` (todos terminam) e `par :any` (o primeiro que terminar) |
| Decorador "repetir" | `loop` |
| Decorador "guarda" (condição que interrompe) | `watching` |
| Decorador que pausa | `toggle` |

  A diferença principal: uma *behavior tree* é percorrida da raiz a cada
  quadro (o *tick*), e cada nó responde "rodando", "sucesso" ou "falha". No
  Atmos não há esse percurso: cada task fica suspensa no seu `await`, e o
  estado de cada nó é a posição no código. "Sucesso" e "falha" também não são
  primitivos (uma task termina com um valor; a falha seria `throw` ou
  `abort`).

**Onde entra.** Capítulo 6 (trabalhos relacionados) ou conclusão, como
continuação natural: o próprio Nystrom diz que a tendência em IA de jogos são
as *behavior trees*, e o Atmos expressa os mesmos nós como estrutura do
código. Não cabe na 2.1.

### 7. "Comportamento assíncrono" (p. 115): é assíncrono por causa da divisão em funções e do desacoplamento?

**Resposta.** Não exatamente. Aqui, "assíncrono" quer dizer comportamento que
avança conforme os eventos chegam ao longo do tempo (entrada, rede, IA), sem
esperar parado por eles. A divisão em funções é a consequência disso no Lua
(o comportamento vira `evento` e `tempo`, o *stack ripping*), não a causa.

**Cuidado no texto:** esse "assíncrono" não é o mesmo da sua seção de
concorrência (processos sem hipótese de tempo, ordem não determinada). O
Atmos é **síncrono** no segundo sentido (reações instantâneas, ordem
determinada) e mesmo assim trata comportamento **assíncrono** no primeiro
(eventos que chegam ao longo do tempo), escrito em sequência com `await`.
Vale uma frase deixando os dois sentidos explícitos.

### O que do capítulo State cabe na 2.1

Dos seus destaques, em ordem:

1. Por que estados importam: ramificação complexa e estado mutável são
   código propenso a erro (p. 100).
2. A definição de máquina de estados finita: estados fixos, um ativo de cada
   vez, entradas, transições (p. 101).
3. De *flags* para enum: só um verdadeiro por vez pede um enum, e estados
   inválidos deixam de existir (p. 102–103). Exemplo do jogo: a fase do
   Centro (`"praca"`/`"minigame"`) e o pinguim (`"normal"`/`"tonto"`).
4. O padrão State: o objeto muda de comportamento trocando o objeto a que
   delega (p. 104–106). Exemplo: `Jogo.tela`. E o limite: "às vezes um `if`
   é tudo de que você precisa" (p. 104), que justifica o enum nas máquinas
   pequenas.
5. Estado com dados próprios (o `chargeTime_`, p. 104): o análogo é o prazo
   (`prazo_tonto`). É a ponte para a 2.3: mesmo com a máquina explícita, o
   prazo continua num campo.
6. Extensões, em uma frase cada: concorrentes (o pinguim), hierárquicas (o
   Escape do Centro), com pilha (p. 114).
7. Quando usar: comportamento que muda com um estado interno, poucos estados
   distintos, resposta a eventos ao longo do tempo (p. 115).

Ficam fora da 2.1 e vão para o Capítulo 5 ou 6: a comparação com o Atmos
(dúvidas 3 a 5), *behavior trees* e planejamento (dúvida 6) e o detalhe dos
sentidos de "assíncrono" (dúvida 7, uma frase na seção de concorrência).

**Um achado para o Capítulo 5 (pilha de estados, p. 114):** no Atmos, a
pilha de chamadas faz o papel do autômato com pilha. O Centro faz `await` do
minigame e, quando ele termina, volta ao mesmo ponto do laço da praça (a
fase anterior é "desempilhada" sozinha). No Lua, o Centro troca o objeto da
fase e cria um pinguim novo (`novo_pinguim`): não guarda histórico, recria.

## Game Loop

Um resumo para ler o capítulo: o jogo tem dois relógios, o **real** (o do
jogador) e o **do jogo** (quanto o mundo do jogo andou). O trabalho do laço,
além de tratar a entrada sem esperar por ela, é manter o relógio do jogo
acompanhando o real, em qualquer máquina. As quatro opções do fim do
capítulo (p. 145–146) são quatro formas de fazer isso. No código do livro
(p. 141), `lag` é o nosso `atraso`, `MS_PER_UPDATE` é o nosso `PERIODO`, e o
`while (lag >= MS_PER_UPDATE)` é o nosso laço interno.

### 1. "Bom citar": o objetivo dos padrões não é enfiar o máximo deles no código (p. 136)

Sim. A frase cabe na 2.1, onde você justifica não usar o State completo nas
máquinas pequenas (dúvida 2 do State): o mesmo autor diz que padrão não é
meta. Uma citação curta, uma vez só no capítulo.

### 2. Biblioteca × *engine* (p. 136): devo citar o pico-sdl na introdução?

Deve. Hoje o texto (fora dos comentários) não cita o pico-sdl em lugar
nenhum, e as duas versões dependem dele. Sugestão:

- **Introdução:** uma frase, ao apresentar o jogo: as duas versões usam a
  mesma biblioteca gráfica, o pico-sdl.
- **2.1, P1:** a distinção do livro serve para mostrar a diferença entre as
  versões. "Com uma biblioteca, você é dono do laço e chama a biblioteca;
  uma *engine* é dona do laço e chama o seu código" (p. 136). O pico-sdl é
  uma biblioteca: no Lua, o `main.lua` escreve o laço e chama o pico. No
  Atmos, o programa não escreve laço nenhum: o ambiente (`ambiente.lua`) é
  dono do laço e emite `:clock`, os eventos e `:draw`, e as tarefas reagem
  com `await`. Fica mais perto de uma *engine*, ainda que o laço do ambiente
  seja curto e seja do próprio projeto.
- **Metodologia (P2 do jogo):** o que o pico-sdl oferece (desenho,
  entrada, modo *expert*), como já está no esqueleto.

### 3. "How do you control gameplay speed?" cabe na 2.1? (p. 145)

Cabe, é o P2 da 2.1. Não precisa das quatro opções em detalhe: basta dizer
que o passo pode ser variável (adapta-se à máquina, mas perde o
determinismo) ou fixo (determinístico), e que o projeto usa o passo fixo
com recuperação do atraso, a última opção do livro. O histórico do projeto
(seção 5 abaixo) não vai na 2.1; se for usado, vai na metodologia, numa
frase sobre o relógio.

### 4. "O jogo pode ficar lento" no passo fixo com sincronização: é o caso da minha implementação em Lua? (p. 146)

**Era, até o commit `f8870a7`.** De 25 a 26/11 (commits `6310795` e
`57aa1b8`), o laço avançava exatamente um passo por volta, e a espera do
pico em modo *expert* era a sincronização. É a opção "passo fixo com
sincronização" do livro, com o defeito que você destacou: se um quadro
demorasse mais que 16 ms, o jogo ficava lento, porque não havia como
recuperar o atraso.

Essa versão tinha ainda um defeito que o livro não descreve, porque vem do
pico: o `pico.input.event()` volta antes do fim do quadro quando chega um
evento. Cada movimento do mouse virava um passo a mais, e o jogo **também
ficava rápido demais** (medido: 6 s de jogo em 3 s reais). A sincronização
falhava justamente na metade que o livro diz que ela resolve ("o jogo não
fica rápido demais").

**Hoje, não.** O laço acumula o tempo real e roda quantos passos couberem.
Um quadro lento é compensado com mais passos antes do próximo desenho; só
com um atraso acima do teto (5 passos, 80 ms) o jogo desacelera. É o
salvaguarda que você destacou na p. 141–142 ("sair do laço interno depois
de um número máximo de iterações; o jogo fica lento, mas…").

### 5. Como era o laço e o tempo antes e como é agora, nas classificações do livro

Nas duas versões o laço sempre foi o mesmo: uma volta espera o próximo
quadro (ou um evento), atualiza, trata o evento e desenha. O que mudou foi o
**tempo**: quanto vale cada atualização e quantas acontecem por volta.

| Período | Commit | O que cada volta fazia com o tempo | Classificação do livro (p. 145–146) |
|---|---|---|---|
| Original (até 23/11) | `2bfe9be` | um passo do tamanho do `ms` devolvido por `pico.input.event` (só a espera, sem o tempo gasto no quadro) | **passo variável**, e medido errado: com trabalho no quadro, o jogo andava mais devagar que o real |
| 23 a 25/11 | `86e9f20` | um passo do tamanho do tempo real desde a volta anterior | **passo variável** correto |
| 25 a 26/11 | `6310795`, `57aa1b8` | exatamente um passo fixo (1/60 s, depois 16 ms) por volta | **passo fixo com sincronização** (a espera do pico é a sincronização); lento com quadros lentos, rápido com eventos |
| Agora | `f8870a7` | de 0 a 5 passos fixos de 16 ms, conforme o tempo real acumulado | **atualização em passo fixo, desenho variável** ("play catch up"), com teto de iterações e sincronização (o pico dorme até o próximo quadro) |

Sobre as outras perguntas do livro:

- **Quem é dono do laço** (p. 143–144): no Lua, "escrevê-lo você mesmo";
  no Atmos, o ambiente é dono (dúvida 2).
- **Consumo de energia** (p. 144–145): "limitar a taxa de quadros". O modo
  *expert* do pico espera o próximo quadro em vez de rodar o mais rápido
  possível.
- **Interpolação** (p. 142–143): o projeto não faz. O desenho mostra o
  estado do último passo e não usa o resto do `atraso` para estimar o
  intermediário. A 62,5 quadros/s, com um passo por quadro no caso normal,
  não há o que interpolar; o livro mesmo chama isso de refinamento.

### 6. O projeto sempre atualiza e desenha, nessa ordem, não é?

Quase. Toda volta desenha uma vez, sempre por último. Duas ressalvas:

1. **A ordem completa é atualizar o tempo, tratar a entrada, desenhar**, e
   não entrada, atualização, desenho como no livro (p. 134). No `main.lua`,
   os passos de tempo (`jogo:tempo`) vêm antes do evento (`jogo:evento`).
   No Atmos é igual: `M.step` emite os `:clock`, depois o evento, depois
   `:draw`. Como as duas versões fazem na mesma ordem, a equivalência não é
   afetada; mas, se o texto disser "entrada, atualização e desenho", vale
   lembrar que aqui a entrada é tratada depois do tempo.
2. **"Atualiza" não é uma vez por volta, são de 0 a 5.** Quando um evento
   faz o `pico.input.event` voltar cedo e ainda não se acumularam 16 ms, a
   volta trata o evento e desenha sem nenhum passo de tempo. Quando um
   quadro atrasa, a volta faz vários passos e desenha uma vez só (é isso
   que "desenho variável" quer dizer). No caso normal, sem eventos e sem
   atraso, é um passo e um desenho por volta.

Para o texto da 2.1 basta "a cada volta, o laço avança o tempo, trata a
entrada e desenha"; o detalhe do 0 a 5 fica na metodologia ou nos
comentários do código.

### 7. Quão diferente está a estrutura do laço em Lua em comparação com a original?

Pouco. O esqueleto da volta é o mesmo (esperar, avançar o tempo, tratar o
evento, desenhar); só o avanço do tempo mudou: a linha
`jogo:tempo(ms * 1000)` virou um laço interno de 6 linhas, com 4 linhas de
preparação antes do laço (`PERIODO`, `PASSO`, `MAX_PASSOS`, `antes` e
`atraso`). O laço passou de 13 para 19 linhas; o tratamento do evento e o
desenho estão idênticos. O resto do jogo não mudou: a interface continua
`jogo:tempo(dt)`, e os objetos não sabem se o `dt` é fixo ou variável.

Isso só foi possível porque o código original lia o relógio em cada tela
(`pico.get.now` no `Centro.update`, no Bean Counters, no Dojo e no
`util/timer.lua`), e a reescrita em classes (`dfa8702`) passou o tempo como
argumento. Desde então, o laço é o único lugar que consulta o relógio.

**Onde entra:** 2.1, P2, ou metodologia, como argumento da separação entre
*Game Loop* e *Update Method*. Comparação lado a lado, código original e
sugestão de texto em `ADEQUACOES_NYSTROM.md`, A8 ("Por que a troca coube
num lugar só").

### 8. Por que o método se chama `tempo` e não `update`, como no livro?

O nome veio da reescrita em classes (`dfa8702`). A `update(state, event)`
original fazia duas coisas, avançar o tempo e tratar a entrada, e foi
dividida em `tempo(dt)` e `evento(e)`, cada um com o nome do que recebe
(e `draw` virou `desenha`). As razões:

1. espelhar o ambiente do Atmos, que emite `:clock`, o evento e `:draw`
   (os três métodos correspondem um a um);
2. com a entrada separada, `update` seria um nome amplo para uma coisa só;
3. português, como o resto do código.

O padrão é o mesmo: `tempo(dt)` é o `update(elapsed)` do *Update Method*,
na variante com o tempo como argumento.

**Onde entra:** na primeira menção do método no texto (2.1, P3, ou a
metodologia), uma vez: "o método `tempo`, que corresponde ao `update` de
Nystrom". Detalhe em `ADEQUACOES_NYSTROM.md`, A8.

### O que do capítulo Game Loop cabe na 2.1

1. A definição do padrão: tratar a entrada sem esperar por ela, atualizar,
   desenhar, e controlar o ritmo pelo tempo (p. 136). É o P1.
2. Biblioteca × *engine* (p. 136), para mostrar quem é dono do laço em cada
   versão (dúvida 2). P1.
3. Determinismo: mesma entrada, mesma saída (p. 139). É o que permite o
   teste de equivalência quadro a quadro; a definição do livro serve de
   apoio quando o texto chegar lá.
4. Passo variável × passo fixo e a recuperação do atraso (p. 139–142), com
   o laço do `main.lua` como exemplo. P2.
5. "O objetivo dos padrões não é enfiar o máximo deles no código" (p. 136),
   uma vez, onde fizer sentido (dúvida 1).

Ficam fora: interpolação, as variações de sincronização e consumo de
energia (no máximo meia frase), o histórico do relógio (metodologia ou
ameaças à validade) e o problema do `pico.input.event`, que é do pico e não
do padrão (vai para `PROPOSTA_ENV_PICO.md`, onde já está).

## Object Pool (fora da ordem de leitura)

### 1. Por que o Object Pool foi dado como "pode pular"?

Porque o problema que o padrão resolve não existe no jogo. A intenção é
"melhorar o desempenho e o uso de memória reaproveitando objetos de uma
pool fixa, em vez de alocar e liberar cada um" (p. 311), e o motivo central
é a fragmentação da memória num console sem coletor de lixo. O próprio
livro diz que pools são menos comuns com coletor de lixo, que já cuida da
fragmentação (p. 315). O jogo roda em Lua, com coletor, e cria poucos
objetos: algumas cargas por vez no Bean Counters, dez puffles, quatro
cartas. Reaproveitar tabelas seria otimização especulativa, o que o livro
desaconselha na introdução, e não toca a pergunta do TCC
(expressividade e tempo de vida, não memória).

**Mas a parte "Keep in Mind" (p. 313–315) tem uma ligação real com o
Atmos**, que vale mais que a introdução:

- `tasks(n)` é uma pool com limite, e o `spawn` numa pool cheia devolve
  `nil` (manual do Atmos, `api.md`, *spawn*). É a estratégia "simplesmente
  não crie o objeto" do livro (p. 314).
- O jogo dimensiona as pools com o tamanho exato (`tasks(3)` para os três
  prédios, `tasks(num_cartas)` para cada mão, `tasks(#path_puffles)` para
  os puffles), o que é a estratégia "impedir de vez" (p. 314): a pool
  nunca enche.
- As pools sem limite (`tasks()` das cargas e da plataforma) e as listas
  do Lua (`cargas`, `puffles`) correspondem a "aumentar o tamanho da pool".
- O que o `tasks(n)` **não** tem do padrão é justamente o principal: ele
  não reaproveita memória. A task que termina sai da pool e é coletada.

Ou seja: a palavra "pool" é a mesma, o objetivo é outro. No Atmos, a pool
serve para limitar e gerenciar o tempo de vida de um grupo de tasks; no
Nystrom, para reaproveitar memória.

**Onde entra:** Cap. 3, ao apresentar `tasks(n)`, numa frase, para o leitor
que conhece o padrão não confundir: "a pool de tasks do Atmos lembra o
Object Pool de Nystrom no limite de tamanho, mas não reaproveita memória;
uma task que termina sai da pool". Se quiser, meia frase com o `nil` da
pool cheia. Não entra na 2.1. Ver também `PADROES.md`, seção 11.

## Update Method

Lembrete de nome: o `update()` do livro é o `tempo(dt)` do jogo (dúvida 8 do
*Game Loop*).

### 1. "Abstração principal do Atmos: abstrair o game loop, ou qualquer laço externo, ao modelar uma entidade." Certo? (p. 149)

Certo, com uma precisão: o laço não some, ele continua no ambiente
(`ambiente.lua`), que emite `:clock`, os eventos e `:draw`. O que o Atmos
abstrai é a **volta ao laço a cada quadro**. No Update Method, o objeto
precisa retornar ao fim de cada quadro, e por isso perde a posição no código
e tem de guardá-la num campo: é o `patrollingLeft` do esqueleto. No Atmos, a
task para no `await` e continua dali no quadro seguinte, e a posição no
código guarda esse estado.

O pinguim derrubado do Bean Counters, nas duas versões:

```lua
-- Lua (bean_counters/pinguim.lua): o estado e o prazo viram campos
function Pinguim:entra_tonto (img)
    self.estado = "tonto"
    ...
    self.prazo_tonto = Temporizador:new(2 * Temporizador.S)
end
-- e, em tempo(dt), a cada quadro:
    if estado == "tonto" then
        if self.prazo_tonto:tempo(dt) then
            self:sai_tonto()
```

```
;; Atmos (bean_counters/pinguim.atm): o código para e continua
set pub.rect.h = 0.15
emit @(jogo) :pinguim.atordoado
await 2s
set img = img_carga(carga)
set pub.rect.h = 0.25
```

`estado`/`prazo_tonto` são o `patrollingLeft` do jogo. É o *stack ripping*
de Adya et al. (ANALISE_TCC, achado 1).

**Onde entra:** 2.1, P3, e a ponte para a 2.3 e a 2.4. É a tese do TCC dita
pelo próprio Nystrom (dúvida 4).

### 2. "Não são de fato concorrentes": no Atmos isso não vale, já que um `emit` acorda na hora as tasks que esperam? Era o "problema" dos puffles? (p. 151)

**No Atmos também vale.** O `emit` acorda as tasks na hora, mas **uma de
cada vez**, numa ordem determinística, e quem emite espera todas chegarem ao
próximo `await` (ADEQUACOES_NYSTROM, 10.1). Enquanto uma task roda, nenhuma
outra roda. É a concorrência síncrona: a lógica é concorrente, mas a
execução é sequencial. O teste `tests/emit/spawn_no_quadro.atm` mostra a
ordem: a task filha reage ao `:quadro` antes da mãe.

```
Mundo: quadro 1
  Nova 1: código inicial roda no spawn
  Nova 1: atualiza no quadro 2
Mundo: quadro 2
```

A diferença entre as versões é **quem define a ordem**. No Lua, é a ordem das
chamadas que você escreve no `tempo`. No Atmos, é o escalonador: a ordem da
árvore de tasks e a ordem no código (EQUIVALENCIA, "filhos antes do pai, na
ordem do código").

**E os puffles são, sim, o exemplo do jogo** para o problema que o livro
descreve logo depois (p. 152–153): a ordem importa quando um objeto lê o
estado de outro. Cada puffle calcula a fuga olhando a posição dos outros.
Se cada um calculasse e andasse em sequência, o segundo veria o primeiro já
movido, e o resultado dependeria da ordem da lista. Por isso as duas versões
dividem o quadro em duas fases:

```lua
-- Lua (pega_puffles.lua)
for _, p in ipairs(self.puffles) do
    p:calcula_direcao(mouse, self.puffles, self.paredes)
end
for _, p in ipairs(self.puffles) do
    p:anda(dt, self.paredes)
end
```

```
;; Atmos (pega_puffles.atm)
loop us on :clock {
    emit :puffle.direcao
    emit :puffle.anda [dt = us]
```

O Atmos não dispensou as fases: o problema é o mesmo, porque a execução é
sequencial nas duas versões.

**Onde entra:** Cap. 5, na comparação. Na 2.1, P3, basta a frase do livro
de que a ordem das atualizações importa.

### 3. "O comportamento de cada objeto é quase independente dos outros": e o problema dos puffles? (p. 151)

É o caso da dúvida 2. Os puffles são **quase** independentes: cada um anda
sozinho, mas a decisão de cada um lê a posição dos outros. O livro diz
"quase", e a parte que não é independente se resolve com as duas fases,
que fazem o papel de um *double buffer* em pequena escala (dúvida 6).

### 4. "Os objetos precisam ser simulados ao longo do tempo": as cargas? (p. 151)

Sim. Cada carga calcula a posição pela trajetória a cada quadro
(`carga.lua`/`carga.atm`). Também os puffles, que andam a cada quadro, o
pinguim (andar, prazo do tonto), o lançador, o bloqueio da plataforma e os
temporizadores de cada minigame. As telas de menu e personalização são o
contrário: quase só reagem a eventos.

### 5. "Pausar e retomar no meio do que está fazendo": `await`/`emit`, bom citar. Corrotinas, "aqui!" (p. 152)

Sim, é a citação mais importante do capítulo para o TCC. Nystrom diz que dá
para ter código em linha reta, que nunca retorna, com vários objetos rodando
ao mesmo tempo, se o código puder pausar e retomar em vez de retornar, e cita
as corrotinas como um dos meios. As tasks do Atmos são corrotinas de Lua, e
as corrotinas entraram em Lua também a pedido de programadores de jogos
(HOPL 2007, 6.7).

Uma precisão: o trecho é sobre o `await`, que pausa e retoma. O `emit` é a
comunicação, e o livro trata disso no *Observer*, não aqui.

O parágrafo seguinte, que você também marcou, fecha o argumento: é preciso
guardar estado para continuar no quadro seguinte, e é por isso que as
máquinas de estados são comuns em jogos (p. 152). São as máquinas explícitas
do Lua (ADEQUACOES A9), com o prazo num campo.

**Onde entra:** no fim do P3 da 2.1, como gancho para a seção de
paradigmas, ou na abertura da 2.4. Uma citação curta, com a página.

### 6. "Não entendi: o pico é double buffer e ainda tem esse problema" (p. 153)

São dois buffers diferentes:

- **O do pico** (e do SDL) é o da **imagem**. O quadro é desenhado num buffer
  escondido (`clear`, desenhos, `present`) e só aparece pronto, então o
  jogador nunca vê uma tela pela metade. Isso não muda nada na lógica.
- **O da nota do livro** é o do **estado do jogo**. Cada objeto leria o
  estado do quadro anterior, e não o já atualizado pelos que vieram antes na
  lista. O jogo não tem isso de forma geral.

O capítulo *Double Buffer* traz os dois exemplos: o *framebuffer*, que é o
caso do pico, e os atores que se estapeiam, que é o caso desta nota. As duas
fases dos puffles fazem o segundo em pequena escala: todos decidem com as
posições do quadro anterior, e só depois todos andam (dúvida 2).

### 7. "Objeto novo age no quadro em que foi criado: no Atmos não acontece, porque a atualização espera um `:clock`. Mas, se houver um comportamento inicial independente, acontece. Não lembro de nada assim no jogo." Analisei certo? (p. 153)

**Certo, e o teste confirma.** No `spawn`, o código antes do primeiro
`await` roda na hora. O `await` só acorda com os eventos **seguintes**, não
com o que está sendo tratado. Em `tests/emit/spawn_no_quadro.atm`, a task
criada no quadro 1 só atualiza no quadro 2 (saída na dúvida 2).

No jogo, o código inicial existe, mas é só preparação, não comportamento. A
`Carga` sorteia o tipo, o destino e o ângulo e calcula a velocidade antes do
`loop us on :clock`. A queda começa no quadro seguinte.

**E há exemplo no jogo, no Lua.** A mesma regra foi reproduzida à mão para
manter a equivalência. No `BeanCounters:tempo`, as cargas são atualizadas
**antes** do lançamento, então a carga nova só anda no passo seguinte:

```lua
function BeanCounters:tempo (dt)
    local prazo_lancamento, fase = self.prazo_lancamento, self.fase
    for _, c in ipairs(self.cargas) do
        c:tempo(dt)                 -- as cargas que já existiam
    end
    ...
    if prazo_lancamento == self.prazo_lancamento and prazo_lancamento:tempo(dt) then
        self:lanca()                -- a carga nova entra depois do laço
    end
```

A comparação `prazo_lancamento == self.prazo_lancamento` faz o mesmo para
os prazos: um prazo criado neste passo só conta a partir do seguinte.

Vale citar, e é um bom exemplo para o Cap. 5: no Atmos, a regra vem do
escalonador; no Lua, vem da ordem das linhas dentro do `tempo`. É o achado
"no Lua, a ordem das chamadas dentro do quadro é semântica" (ANALISE_TCC;
EQUIVALENCIA, seções 2 e 4.1).

O problema seguinte do livro, **remover objetos durante o laço** (p. 153–154),
também tem exemplo. O Lua segue a solução do livro ao pé da letra: marca o
objeto como morto (`viva = false`) e tira os mortos depois do laço
(`lista.tira_mortos`, ADEQUACOES A5). No Atmos, a task que termina sai da
pool sozinha.

### 8. Component: "o que usei no Atmos, para não escrever o mesmo código de entrada várias vezes, numa abstração maior" (p. 157)

Sim. `image_hover`, `xclickable` e `xcollidable` (`src/atmos/util/components/`)
são componentes: cada entidade junta os que precisa. "Abstração maior" é uma
boa forma de dizer: no livro, o componente é um objeto com o seu
`update()`; no Atmos, é uma task criada dentro da entidade, que roda em
paralelo com ela, tem o próprio tempo (`xcollidable` faz `loop on :clock`)
e se comunica por eventos.

No Lua, o reuso é por herança: `Predio` estende `Botao`. O livro não
condena isso. Na nota ao lado (p. 157), Nystrom diz que o pêndulo foi longe
demais contra a herança e que ela pode ser usada com moderação. Uma
hierarquia de dois níveis é moderação.

**Onde entra:** Cap. 5 (reuso de comportamento: herança × componentes como
tasks). Na 2.1, não.

### 9. "Bom citar como motivação para OO em Lua" (p. 158)

Pode citar, sabendo que é a motivação do **Update Method**: cada entidade
traz consigo tudo de que precisa para cuidar de si, como a estátua com o seu
próprio contador. No jogo: cada carga com a sua trajetória e o seu `t`, cada
puffle com a sua direção, o pinguim com o seu `prazo_tonto`. Antes da
reescrita em classes, o estado ficava num `gameState` compartilhado, e as
telas mexiam nos campos das entidades (commit `dfa8702`).

**Onde entra:** 2.2 (OO, com o exemplo do Lua) ou o P3 da 2.1. Escolha uma
das duas para não repetir.

### 10. Coleção só dos objetos vivos (p. 161–162)

No jogo, as listas já são só dos vivos: `lista.tira_mortos` tira os mortos a
cada passo, e no Atmos a pool só tem tasks vivas. A questão de cache e CPU
do livro não pesa com poucos objetos, como no Object Pool.

### O que do capítulo Update Method cabe na 2.1

1. A definição: o mundo mantém uma coleção de objetos, cada um com um método
   que simula um quadro do seu comportamento, e o laço atualiza todos a cada
   quadro (p. 148 e 151). Exemplo: `Jogo` → tela → objetos, com `tempo(dt)`
   (dizer que corresponde ao `update`).
2. O custo: dividir o comportamento em fatias de um quadro deixa o código
   mais complexo e obriga a guardar estado para continuar no quadro
   seguinte (p. 152). Exemplo: `estado`/`prazo_tonto` (dúvida 1).
3. A saída que o próprio Nystrom aponta: código que pausa e retoma, com
   corrotinas (p. 152). É o gancho para a seção de paradigmas (dúvida 5).
4. A ordem importa, e criar ou remover objetos durante a atualização exige
   cuidado (p. 152–154), em uma ou duas frases. Os exemplos (puffles, cargas,
   `tira_mortos`) ficam para o Cap. 5.

Ficam fora: Component (Cap. 5), coleção de vivos e cache, e as decisões de
projeto do fim do capítulo.

## Concorrência estruturada (Smith, Chen e You; para as seções 2.4 e 2.5)

### 1. Por que concorrência estruturada e programação síncrona são seções separadas? O Trio e as suas *nurseries* também não são síncronos?

**Resposta curta.** Não no sentido da 2.5. Os dois conceitos respondem a
perguntas diferentes, e o Trio tem uma resposta e não a outra.

- **Concorrência estruturada** responde *quanto vive cada tarefa*. A
  definição de Sústrik, citada no `sc.html`, é "lifetimes of concurrent
  functions are cleanly nested". A *nursery* garante isso: o bloco só
  termina quando as tarefas filhas terminam.
- **Programação síncrona** responde *como as tarefas avançam no tempo*. No
  `sc.html`, os dois eixos de comparação são o paradigma (procedural ×
  funcional) e a semântica de escalonamento (síncrona × assíncrona). Na
  síncrona, as tarefas "execute in locksteps or time ticks, and can only
  advance together". Na assíncrona, elas "execute independently, and require
  explicit primitives to synchronize".

O Trio é estruturado, mas não síncrono nesse sentido:

1. **É cooperativo.** As tarefas só trocam nos *checkpoints*, ou seja, nos
   `await`. Isso o põe no eixo de tarefas de Adya (cooperativa × preemptiva,
   2.3). O eixo do `sc.html` (síncrona × assíncrona) é outro. Cooperativo
   não quer dizer síncrono.
2. **Não garante a ordem e a embaralha de propósito.** No laço do
   escalonador (`trio/_core/_run.py`, função `unrolled_run`), cada lote de
   tarefas prontas é invertido com 50% de chance ("we randomize the order of
   each batch to avoid assumptions about scheduling order sneaking in"). A
   ordem só fica determinística sob o Hypothesis, nos testes. No Atmos, a
   ordem é a do código (guia 3.1), e é ela que torna possível o teste de
   equivalência por *replay*.
3. **Não tem instante lógico.** O `trio.sleep` mede tempo real: o relógio
   padrão é `time.perf_counter()` mais um deslocamento aleatório. Nada diz
   que todas as tarefas que esperam o mesmo evento reagem num mesmo
   instante. Na hipótese de sincronismo, "time is defined externally to
   programs by the flow of inputs", e as reações levam tempo zero
   (`sc.html`). No Atmos, o próprio tempo é um evento (`:clock`) emitido
   pelo ambiente.

**Cuidado com a palavra "síncrono".** Ela tem pelo menos três sentidos
neste trabalho:
- em Python, o Trio é justamente o lado **assíncrono** (`async def`/`await`);
- no Nystrom, o *Observer* é uma "chamada de método síncrona": o
  observador roda até o fim antes de o emissor continuar, como o `emit` do
  Atmos;
- na 2.5, síncrono é a **hipótese de sincronismo** de Esterel: instantes
  lógicos e reações instantâneas.

Só o terceiro é o tema da 2.5. Vale uma frase no texto para separar os
sentidos.

**Por que separar, se o orientador defende que andem juntas?** O `sc.html`
argumenta exatamente que "SC must be in quadrant C" (procedural e
síncrono), e por isso o título é *Structured (Synchronous) Concurrency*.
O apoio é Berry: "preemption requires a time-dependent model", e as
linguagens independentes do tempo "cannot guarantee safe points of
abortion". Separar as seções não contradiz isso. Monta o argumento em dois
passos:
- a 2.4 apresenta o eixo do tempo de vida, com a literatura das bibliotecas
  assíncronas (Smith, Chen e You);
- a 2.5 apresenta o eixo do tempo lógico, com a literatura das linguagens
  síncronas (Esterel, Berry), que é mais antiga e independente;
- a ponte da 2.4 (P4) e o P3 da 2.5 juntam os dois: cancelar com segurança
  exige o modelo síncrono, e o Atmos é a combinação, "concorrência
  estruturada síncrona".

Juntar tudo numa seção só misturaria as duas linhagens e esconderia por que
a combinação importa.

**Onde entra.**
- 2.4, P4: ponte. O Trio e as bibliotecas citadas por Smith são
  estruturados, mas assíncronos; o cancelamento seguro pede mais.
- 2.5, P1: uma frase separando os sentidos de "síncrono".
- 2.5, P3: o argumento de Berry e do `sc.html`.
- Cap. 3 (escalonamento determinístico): o contraste com a ordem
  embaralhada do Trio pode virar uma nota de rodapé, citando o código-fonte
  do Trio como fonte primária.

### 2. As *threads* do Atmos são síncronas?

**Resposta curta.** Não. São assíncronas, mas estruturadas. O próprio
Atmos mostra que os dois eixos da dúvida 1 são independentes.
Verificado no rock `atmos dev-3` instalado: `doc/README.md`,
`doc/guide.md` 7.2, `doc/api.md` 7 e `atmos/run.lua`, função
`M.thread`. A primitiva entrou na v0.6, mar/26 (`doc/HISTORY.md`).

- **Fora do núcleo síncrono.** O README apresenta o `thread` como
  complemento ao "core synchronous concurrency model", na parte
  "Asynchronous Parallelism".
- **Paralelas e independentes.** O guia (7.2) diz que o `thread` leva uma
  computação para "an isolated OS thread", via LuaLanes, para fazer
  trabalho pesado de CPU "without blocking the Atmos cooperative
  scheduler". Ela roda em paralelo, sem passos sincronizados: é o modelo
  assíncrono do `sc.html`.
- **Isoladas.** A *thread* recebe cópias das *upvalues* e não pode usar
  `await`, `emit` nem `spawn` (guia 7.2; api 7). Sem estado compartilhado,
  ela não interfere nas reações síncronas. Só o valor de retorno volta.
- **Entram no mundo síncrono por instantes.** A task que chama `thread`
  fica suspensa até a *thread* terminar, e as outras tasks continuam
  reagindo normalmente (guia 7.2). Na implementação, a task consulta o
  resultado sem bloquear (`linda:receive(0, "ok")`) e, se ele ainda não
  chegou, espera o próximo evento de tempo (`M.await(M.TIME, true)`). O
  resultado é percebido num instante lógico, como qualquer evento.
  O instante em que isso acontece, porém, depende do tempo real. No
  exemplo do guia, qual das duas *threads* vence é imprevisível.
- **Estruturadas.** Um `defer` cancela a *lane* (`lane:cancel('hard', ...)`)
  quando a task que a criou é abortada. O exemplo do guia aborta a *thread*
  perdedora do `par_any`, e o `watching` abortaria as duas no prazo. O
  README chama isso de "safe abortion and finalization for threads".

**Para o jogo.** Nenhuma task usa `thread` (`grep` em `src/atmos`).
Se usasse, o teste de equivalência por *replay* deixaria de valer, porque
o momento em que o resultado chega dependeria do tempo real.

**Onde entra.** Cap. 3, numa frase ou nota de rodapé: o Atmos tem
paralelismo assíncrono isolado, preso à hierarquia de tasks; o jogo não o
usa. Também serve de ilustração na 2.5: estrutura e sincronismo são eixos
separados.

## Testes do vídeo *Asynchronous vs Synchronous Programming* (`tests/synch*.atm`)

O usuário escreveu, em 27/11/2026, cinco testes em Atmos a partir dos
exemplos de JavaScript do vídeo:
- WEB DEV SIMPLIFIED, *Asynchronous Vs Synchronous Programming*, 27 dez.
  2018, 7 min 33 s, `youtube.com/watch?v=Kpn2ajSa92c`.

Os testes usam as mesmas variáveis (`a = 1`, `b = 2`) e as mesmas
mensagens. Cada um foi rodado com `atmos` (runtime `atmos dev-3`,
`atmos.env.clock`).

### 1. O que cada teste mostra

| Teste | Saída | O que mostra |
|---|---|---|
| `synch.atm`: `spawn { await 1s; print("Asych") }` e depois os `print` | `Synch`, `1`, `2`, e o programa termina em 0,02 s, **sem** `Asych` | a tarefa criada por `spawn` pertence ao bloco em que nasceu e é abortada quando ele termina. Em JavaScript, o *callback* do `setTimeout` roda depois do resto do *script*, porque o laço de eventos continua vivo |
| `synch2.atm`: `pin asynch = spawn {...}` e, no fim, `await(asynch)` | `Synch`, `1`, `2`, `Asych` (1 s) | para a tarefa terminar, o bloco precisa esperar por ela explicitamente |
| `synch3.atm`: `par:all { await 1s; print("Asych") } with { print("Synch") }` e depois os `print` | `Synch`, `Asych`, `1`, `2` | o `par:all` só termina quando os dois ramos terminam; o que vem depois espera |
| `synch4.atm`: como o anterior, com `set a = 10` no primeiro ramo | `Synch`, `10`, `2` | o código depois do `par:all` já vê a mudança. No exemplo do vídeo, o `console.log(a)` logo depois do `setTimeout` mostra 1, porque o *callback* ainda não rodou |
| `synch5.atm`: os `print` dentro do segundo ramo | `Synch`, `1`, `2` | dentro do mesmo instante, os ramos começam na ordem do código e rodam até o primeiro `await`; o segundo ramo lê `a = 1` porque o primeiro está parado no `await 1s` |

Confirmação de `synch.atm`, feita fora do repositório (os arquivos do
usuário não foram alterados):
- com um `defer { print(...) }` dentro do `spawn`, a mensagem do `defer`
  aparece logo depois de `Synch`, então a tarefa é abortada, e não
  esquecida;
- com o `spawn` dentro de um `do { ... }`, a filha é abortada quando o `do`
  termina, antes da linha seguinte.

### 2. O que esses exemplos esclarecem sobre o Atmos

1. **O `spawn` não é um *go statement*.** Smith chama o registro de um
   *callback* de *go statement*: a tarefa sobrevive a quem a criou (2.4). O
   `setTimeout` do vídeo é exatamente isso. No Atmos, a tarefa vive enquanto
   o bloco que a criou executa, como uma variável local. O guia, na seção
   3.2 (*Lexical Hierarchy*), diz: "Tasks form a hierarchy based on the
   source position in which they are spawned. Therefore, the lexical
   structure of the program determines the lifetime of tasks". Quando o
   bloco termina, as tarefas presas a ele são abortadas, e os `defer`
   executam (seção 3.2.1).
2. **Há duas políticas estruturadas, e o Atmos tem as duas.**
   - **Esperar os filhos:** é o que fazem a *nursery* de Smith, o `par:all`
     e o `await` de uma tarefa (`synch2`, `synch3`, `synch4`).
   - **Abortar os filhos:** é o que acontece no fim do bloco, no `par:any`
     e no `watching` (`synch`).

   Nas duas, nenhuma tarefa sobrevive ao bloco. O guia (seção 4): o `par`
   nunca volta, o `par_all` volta quando todos terminam, o `par_any` volta
   quando o primeiro termina.
3. **O que se lê depende da posição no código, não de quando uma fila
   esvazia.** Em `synch4`, o 10 aparece porque a linha vem depois do
   `par:all`. Em `synch5`, o 1 aparece porque o ramo que lê está ao lado do
   que espera.

   Uma ressalva justa: em JavaScript, com `async`/`await` e
   `Promise.all`, também se espera. A diferença é que, no Atmos, uma tarefa
   que não é esperada é abortada, e em JavaScript uma promessa ou um
   `setTimeout` que ninguém espera continua e roda depois.
4. **A ordem no mesmo instante é determinística e vem do código**
   (`synch5`; guia 3.1, *Lexical Scheduling*). É a mesma regra do teste
   `tests/emit/spawn_no_quadro.atm` e o que permite o *replay*.
5. **Outro sentido de "síncrono".** No vídeo, síncrono é o código que
   espera cada linha terminar, e assíncrono é o que deixa algo para depois
   (o sentido de JavaScript e do `async` do Python). No Atmos, `await 1s`
   parece código que espera, mas só suspende a tarefa; as outras continuam.
   É comportamento assíncrono, no sentido do vídeo, escrito como código
   sequencial. "Síncrono" no Atmos é outra coisa: a hipótese de sincronismo
   da 2.5. Ver a dúvida 1 de concorrência estruturada e a dúvida 7 de State.

### 3. Casos parecidos no jogo

- **`synch.atm`, o `await(false)` no fim das tarefas.** `Predio`
  (`screens/centro/predio.atm:13`), `Plataforma` (`plataforma.atm:31`) e o
  pinguim do Bean Counters (`pinguim.atm:110`) criam filhas com `spawn`
  (`Image_Hover`, `XClickable`, as pilhas) e terminam com `await(false)`. Sem
  essa linha, a tarefa chegaria ao fim e abortaria as próprias filhas.
- **`synch2.atm`, esperar uma tarefa e usar o resultado.** O jogo escreve
  isso como `await Tarefa(...)`: `var v = await Menu()` (`main.atm:21`),
  `val v = await Pinguim(...)` e
  `set moedas = moedas + match v { :BEAN => await BeanCounters() ... }`
  (`centro.atm:41-48`). É a passagem de continuação do Pingus
  (`PADROES.md`, seção 4).
- **O contrário do `par:all`.** O menu espera os três botões com `par:any`
  (`menu.atm:17`): o primeiro botão clicado termina o `par:any` e aborta os
  outros dois. O jogo não usa `par:all`.
- **Abortar uma subárvore.** O `watching` do Escape no `Centro`
  (`centro.atm:38`) aborta a caminhada ou o minigame inteiro, com as suas
  tarefas (`PADROES.md`, seção 5).
- **O outro lado da regra.** Os prédios criados no corpo do `Centro`, fora
  do laço, continuam vivos durante o minigame (`ANALISE_TCC.md`, seção 2):
  a tarefa vive tanto quanto o bloco, e o bloco era largo demais.
- **`synch5.atm`, a ordem no mesmo instante.** As duas fases dos puffles
  (`emit :puffle.direcao` antes de `emit :puffle.anda`) existem porque a
  ordem dentro do instante importa (Update Method, dúvida 2).

### 4. Como citar

**Onde.** No Cap. 3 (*Tarefas, Hierarquia e Tempo de Vida*; *Compostos*),
que já prevê "cada conceito com um trecho do jogo". O par JavaScript ×
Atmos do primeiro teste explica o tempo de vida léxico em poucas linhas. Os
casos do jogo (`await(false)`, `await Tarefa()`, `par:any`) vêm logo
depois. No Cap. 2, não: seria exemplo precoce.

**Como.**
- **O vídeo** entra só como origem do exemplo: "Listagem adaptada do
  exemplo em JavaScript de Web Dev Simplified (2018)". O conceito vem das
  fontes primárias: Smith, para o *callback* como *go statement*, e o guia
  do Atmos, seções 3.2 e 4, para o tempo de vida e os compostos. Um vídeo
  de tutorial é fonte fraca para afirmar conceitos.
- **Os testes** entram como artefatos do repositório, como os de
  `tests/emit/` no `ADEQUACOES_NYSTROM.md`: "teste `tests/synch.atm` do
  repositório deste trabalho". A saída cabe numa listagem ao lado do
  código.

**Referência ABNT** (NBR 6023:2018, documento audiovisual *online*):

> WEB DEV SIMPLIFIED. **Asynchronous vs synchronous programming**. [*S. l.*:
> *s. n.*], 27 dez. 2018. 1 vídeo (7 min 33 s). Disponível em:
> https://www.youtube.com/watch?v=Kpn2ajSa92c. Acesso em: 27 nov. 2026.

Entrada para a `ref.bib` (o canal como autor coletivo, entre chaves duplas
para a ABNT não inverter o nome):

```bibtex
@misc{webdev-async,
    author  = {{WEB DEV SIMPLIFIED}},
    title   = {Asynchronous vs Synchronous Programming},
    year    = {2018},
    note    = {1 vídeo (7 min 33 s), publicado em 27 dez. 2018},
    url     = {https://www.youtube.com/watch?v=Kpn2ajSa92c},
    urlaccessdate = {27 nov. 2026}
}
```

## Esterel (Berry e Gonthier, 1992; para a seção 2.5)

São 27 marcações do usuário em `ESTEREL.pdf`, nas páginas 2 a 6 do PDF
(88 a 92 da revista), com 9 notas. As marcações sem nota estão no lugar
certo para o texto:
- p. 2 (88): sistemas reativos, *control automata*, *video games* e "the
  input-driven character of reactive programs";
- p. 5 (91): a reação "atomic"; "a reaction takes no time with respect to
  the external environment"; "subprocesses react instantly to each other";
  "it allows to reconcile concurrency and determinism";
- p. 6 (92): "dissociate the logic of a system from
  implementation-dependent features such as reaction times".

### 1. "The interface and data handling must be specified in some host language": "problema lá do Doom" (p. 3, rev. 89)

**Resposta.** Esterel não é uma linguagem completa. Ele programa só o
**núcleo reativo**, e a interface com o ambiente e o tratamento de dados
ficam numa linguagem hospedeira (C), como o YACC faz com os analisadores
(seção 1.1: interface, núcleo reativo, dados). O Atmos faz a mesma divisão:
- as tarefas e os eventos são o núcleo;
- o Lua faz os cálculos e guarda os dados;
- o pico-sdl e o `ambiente.lua` são a interface.

Pichon-Pharabod (2025, seção 5) defende a mesma separação: a linguagem
síncrona por fora, a de cálculo por dentro.

Se o problema do Doom foi a fronteira entre as tarefas e o código
imperativo que guarda o próprio estado, é esse o custo da divisão. **Falta
o usuário confirmar qual foi o problema**, para registrar certo; `lua_doom`
não foi consultado.

**Onde entra.** 2.5, P4, ou o limite do modelo, numa frase. Cap. 3 (o
Atmos sobre Lua).

### 2. "Physical time is considered as an input among others": "tempo como um input, organizador, outros eventos submetidos a ele" (p. 3, rev. 89)

**Resposta.** A primeira metade está certa, a segunda é o contrário do que
Esterel propõe. O tempo físico é **uma entrada como as outras**, não o
organizador. O que organiza o programa é a **sequência de instantes**
(reações), definida pelas entradas. O tempo é só um dos sinais:
- "each signal is thought of as defining an independent time scale" (seção
  1.5, p. 93), e por isso existem `every 1000 MILLIMETER` e
  `await 30 MILLISECOND`;
- Berry (1993, seções 2.2 e 3.1): "time" pode ser "generated by the
  repetition of any signal", e os instantes lógicos não precisam ter
  relação com um relógio físico (numa interface, são as teclas e os
  cliques).

No jogo, a impressão de "organizador" vem do laço de jogo, e não da
linguagem. O ambiente emite os `:clock` antes da entrada e do `:draw`. O
`await 2s` do Atmos é açúcar sobre os `:clock`, que são eventos como os
outros. A ordem "tempo, entrada, desenho" é uma política do ambiente
(`ambiente.lua`).

**Onde entra.** 2.5, P1: o tempo como entrada liga ao *replay*, porque com
o tempo controlado como entrada, as mesmas entradas dão as mesmas saídas.

### 3. "Determinism does not mean sequentiality…": "bom de citar, talvez integralmente" (p. 3, rev. 89)

**Resposta.** Sim, é a frase que responde ao "como ter concorrência sem
perder o determinismo". Citação curta sugerida:

> "o determinismo não significa sequencialidade: a maioria dos sistemas
> reativos pode, de fato, ser decomposta em subsistemas concorrentes
> determinísticos que cooperam de modo determinístico" (BERRY; GONTHIER,
> 1992, p. 89, tradução nossa).

Junto com a definição do parágrafo anterior ("produces identical output
sequences when fed with identical input sequences"), é a base do teste de
equivalência.

**Onde entra.** 2.5, P1.

### 4. "Isolate their deterministic reactive subsystems": "caso de threads no Atmos e o tempo lógico como ligação, mas não sei se está no escopo" (p. 3, rev. 89)

**Resposta.** A leitura está certa. É exatamente o desenho do `thread` do
Atmos (concorrência, dúvida 2):
- a parte assíncrona fica isolada numa *thread* do sistema operacional;
- o resultado entra no mundo síncrono num instante lógico (a tarefa
  consulta a cada `:clock`).

Os autores chamam isso de *Asynchronously Communicating Deterministic
Reactive Systems*. Mas o jogo não usa *threads*. **Fora do escopo da 2.5.**
Cabe no máximo numa nota no Cap. 3, ou nos trabalhos futuros.

### 5. As desvantagens dos autômatos: "bem explicado, mas já foi discutido no texto, né?" (p. 4, rev. 90)

**Resposta.** Em parte. A 2.1 trata da máquina de estados (Nystrom) e de o
estado ficar em campos. O trecho do Esterel traz três coisas que o texto
**não** tem:
- uma pequena mudança na especificação pode exigir mudanças profundas no
  autômato;
- as ações se repetem em muitas transições;
- os autômatos são sequenciais: "combining concurrent automata into a single
  automaton is never an easy task".

A terceira é a mais útil: é o pinguim do Bean Counters com duas máquinas
coordenadas por `if` (State, dúvida 4). Para não repetir o argumento
central (avaliação, item 8), usar só essa frase, se usar.

### 6. Tarefas num sistema operacional de tempo real: "também já discutido, né?" (p. 4, rev. 90)

**Resposta.** Sim, quase tudo. O não determinismo das tarefas preemptivas
já está na 2.3.2 (Adya; de Moura). O custo de execução e a falta de
ferramentas de depuração não importam para o argumento. Não usar.

### 7. "All the available techniques force the user to choose between determinism and concurrency": "aquilo que o não sei quem et al. falava, né? Pilha manual (determinístico), pilha automática (não determinístico)???" (p. 4, rev. 90)

**Resposta.** O autor é Adya et al. (2002), mas a ligação é com o **outro
eixo**:
- **O determinismo depende da gerência de tarefas** (cooperativa ×
  preemptiva), não da pilha. A preemptiva troca de tarefa em qualquer
  ponto, e a ordem varia. A cooperativa só troca nos pontos de cessão, e,
  com um escalonador que segue sempre a mesma ordem, a intercalação é
  determinística (2.3.2).
- **A pilha** (manual × automática) diz onde fica o estado de quem espera:
  em campos ou na pilha. Pilha automática não quer dizer não determinismo:
  as corrotinas de Lua têm pilha automática e são cooperativas.

O "modelo de implementação assíncrono" de Berry, em que os processos
competem pelos recursos, corresponde à gerência preemptiva de Adya. As
linguagens síncronas vão além da cooperação: dão uma semântica para a
simultaneidade (instantes e difusão), e por isso conciliam concorrência e
determinismo. Note que o texto de Berry (1992) é anterior ao de Adya
(2002).

**Onde entra.** 2.5, P1, numa frase que liga à Tabela 1 da 2.3.

### 8. "Instantaneous propagation": "boa definição, propagação instantânea" (p. 6, rev. 92)

**Resposta.** Cuidado: aí não é uma definição, é uma **analogia com a
física**. Os autores dizem que hipóteses de sincronismo são clássicas: a
interação instantânea entre corpos na mecânica de Newton e a "instantaneous
propagation of electricity" nas leis de Kirchhoff simplificam o raciocínio
dentro do seu domínio. As definições estão na seção 1.4:
- "each reaction is assumed to be instantaneous — and therefore atomic in
  any possible sense";
- "inter-process communication is done by instantly broadcasting events".

A analogia serve numa frase, para explicar a hipótese ao leitor.

**Onde entra.** 2.5, P1.

### 9. No Doom, faço como o Esterel sugere (Atmos, depois Lua, depois C); o Lua ainda tem lógica, mas vai virar só ponte. E o Atmos, comparado ao Esterel, tem mais recursos, de vários paradigmas. Correto?

**Resposta.** A segunda parte está certa. A primeira, só em parte.

- **O Atmos tem mais recursos: certo.** O Esterel se apresenta como
  incompleto: "ESTEREL is not a full-fledged programming language, but rather
  a program generator used to program reactive kernels" (seção 1.1, p. 89).
  O Atmos é uma linguagem completa. O manual (*DESIGN*) lista tipagem
  dinâmica, comandos como expressões, tabelas, `defer`, exceções e
  integração com Lua, além das *streams* funcionais e das *threads*. Junta
  programação estruturada imperativa, concorrência síncrona, *streams* à la
  ReactiveX e paralelismo assíncrono.
- **Mas isso tem custo, e vale dizer.** As restrições do Esterel são o que
  permite compilá-lo para autômatos e circuitos, verificar a causalidade e
  ter memória e tempo de reação limitados. Já o Céu, mais próximo do Atmos,
  "implies an implementation with a runtime stack and a sequential
  scheduler", o que impede compilar para hardware e dificulta calcular o
  tempo de reação de pior caso (Céu, p. 2). O Atmos vai mais longe nessa
  direção: memória dinâmica, tabelas e o coletor de lixo de Lua. Mais
  recursos, menos garantias estáticas.
- **"Como o Esterel sugere": só a camada de interface coincide.** Na divisão
  do Esterel, o núcleo reativo fica em Esterel, e a interface e os dados
  ficam na linguagem hospedeira.
  - No Doom, o C (e o pico-sdl) fazem o papel da interface. Isso bate.
  - O plano de tirar toda a lógica do Lua e deixá-lo só como ponte vai na
    direção oposta à do Esterel quanto aos dados: o Esterel deixa o cálculo
    na hospedeira porque não consegue fazê-lo; o Atmos consegue, por ser uma
    linguagem completa.

  Então o Doom segue a separação "núcleo reativo × interface" do Esterel,
  mas não a separação "núcleo reativo × dados". `lua_doom` não foi
  consultado; a análise se baseia na descrição do usuário.

**Vale citar na 2.5?** Pouco. A comparação Esterel × Atmos (gerador de
núcleo reativo × linguagem completa, e o custo em garantias) é boa para o
Cap. 3 (*Visão geral*) ou o Cap. 6 (linhagem Esterel, Céu, Atmos). O Doom
fica fora do escopo da 2.5; se entrar, é como estudo complementar no Cap. 5
ou 6 (seção 5 desta análise).

Na 2.5, a frase "Algo próximo acontece no Atmos…" é a parte mais fraca. Dá
para cortá-la e deixar só a remissão: "O Atmos, inspirado em Esterel e em
Céu, é apresentado no Capítulo 3".

## Kotlin (Elizarov, Belyaev, Akhin e Usmanov, Onward! 2021; para o Cap. 6)

PDF mandado pelo usuário em 28/11 (`3486607.3486751.pdf`), lido inteiro. O
que entrou no Cap. 6 e onde está:
- **A concorrência estruturada** (2.5.2, p. 72): "if task A starts task B,
  the lifetime of B cannot exceed the lifetime of A", o que troca a relação
  *caller-callee* pela *launcher-launchee*. O artigo atribui o nome a
  Sústrik (2018), não a Smith; o texto do TCC não toca nisso.
- **Fica numa biblioteca** (4.3.5, p. 77): "is not built into the language
  and is a part of kotlinx.coroutines library", e cancela com
  `CancellationException`, porque a biblioteca não muda o código gerado.
- **A máquina de estados gerada** (4.3.2, p. 76): cada lambda suspensível
  vira uma classe "with fields representing its local variables, and an
  integer field for current state"; "putting each suspension point in its
  own state". É o *stack ripping* da 2.5 feito pelo compilador, e é a mesma
  divisão da rodada do Dojo em Lua (Listagem 4.2).
- **Objetos e corrotinas** (6.3, p. 80): a relação é "quite a complex one";
  construtores, destrutores, herança e polimorfismo; "Kotlin designers have
  not found it yet". Isso matizou a frase do plano de que objetos e tarefas
  "não se excluem".
- **Android** (5.3, p. 79): "Kotlin first" desde 2019, com as corrotinas
  como "recommended solution for asynchronous programming".

Fora do texto: Lua aparece entre as poucas linguagens com corrotinas
*stackful* (3.1, p. 73), e o Kotlin as tem *stackless* por limitação da JVM.
