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

_(nenhuma dúvida ainda)_

## Update Method

_(nenhuma dúvida ainda)_
