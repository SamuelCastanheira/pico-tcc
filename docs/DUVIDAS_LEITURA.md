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

_(nenhuma dúvida ainda)_
