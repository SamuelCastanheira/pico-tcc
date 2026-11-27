# Material para o Capítulo 3 (A Linguagem Atmos)

Reunido em 27/11/2026 para escrever o Cap. 3. Junta:
- o manual, o guia e o README do Atmos no GitHub;
- o que já estava nos outros `.md` do repositório;
- os testes de `tests/` e os trechos do jogo.

A ordem segue as seções do `02-Atmos.tex` e do `esqueleto_tcc.tex`.

**Versões.** É preciso declará-las no texto, porque o Atmos é experimental
e o manual muda.
- **Documentação lida:** `atmos-lang/atmos`, ramo `main`, commit `a06998a`
  (21/10/2026): `doc/manual.md`, `doc/guide.md` e `README.md`. É o mesmo
  commit conferido em 23/11 (`ANALISE_TCC.md`).
- **Versão usada no jogo:** `atmos-lang dev-4` (CLI `atmos v0.8`), sobre o
  *runtime* `atmos dev-3` (`lua-atmos`).
- **Diferença encontrada.** O guia atual descreve temporizadores que herdam
  o excedente dentro do mesmo passo (3.1.1, *Synchronous Timers*). A versão
  instalada não faz isso (3.3 abaixo; `tests/atmos/temporizadores.atm`). O
  texto deve descrever a versão usada.
- **Seções do manual ainda como `TODO`:** *Integration with Lua*,
  *Environments*, *Bidimensional Stack Traces* e *Complementary Concurrency
  Models*. Para esses temas, citar o guia.

**Regra para o texto** (memória do projeto): cada conceito com a fonte; o
exemplo do jogo entra aqui, e a comparação Lua × Atmos fica para o Cap. 5.
Conferir que a frase inteira está na fonte antes de citar.

---

## 3.1 Visão geral e ambiente

**O que o Atmos é** (manual, *DESIGN*):
- "a programming language that reconciles Structured Concurrency and
  Event-Driven Programming, extending classical structured programming" com
  duas funcionalidades: *Structured Deterministic Concurrency* e *Event
  Signaling Mechanisms*;
- "Atmos is inspired by synchronous programming languages like Céu and
  Esterel";
- "tightly connected with Lua: It mimics most of the semantics of Lua with
  respect to values, types, declarations, and expressions. In addition, it
  compiles to Lua and relies on lua-atmos for its concurrency runtime";
- "Atmos is in **experimental stage**";
- as tarefas são construídas sobre corrotinas de Lua, com semântica "run to
  completion": "tasks execute uninterruptedly up to explicit await
  operations" (*Structured Deterministic Concurrency*). Isso liga às
  corrotinas da 2.3.3.

**Comparação entre abordagens, não entre linguagens.** O Atmos compila para
Lua e imita a sua semântica. A diferença medida no Cap. 5 é a organização
(objetos com laço × tarefas), não a linguagem de base (`ANALISE_TCC.md`,
seção 2).

**Esterel × Atmos.** Saiu da 2.5; ver `DUVIDAS_LEITURA.md`, Esterel, dúvida
9. Cabe aqui ou no Cap. 6.
- **Esterel é um núcleo reativo; o Atmos, uma linguagem completa.** O
  Esterel "is not a full-fledged programming language, but rather a program
  generator used to program reactive kernels" (Berry e Gonthier, 1992,
  p. 89). O Atmos tem tipagem dinâmica, tabelas, comandos como expressões,
  `defer`, exceções, integração com Lua, *streams* funcionais e *threads*
  (manual, *DESIGN*).
- **O custo são as garantias estáticas.** As restrições do Esterel permitem
  compilar para autômatos e circuitos, verificar a causalidade e limitar
  memória e tempo de reação. O Céu já perde parte disso, porque a sua
  semântica "implies an implementation with a runtime stack and a sequential
  scheduler", o que impede compilar para hardware e dificulta o tempo de
  reação de pior caso (Céu, p. 2). O Atmos, com memória dinâmica e o coletor
  de lixo de Lua, vai mais longe.

**O ambiente.** O guia, seção 2, diz que o ambiente "bridges input events
from the real world into an Atmos application" e "internally executes a
continuous loop that polls external events from the real world and forwards
them to Atmos through `emit` calls". O corpo principal do programa é uma
tarefa anônima. É a inversão de controle da 2.3.1, e o dono do laço é o
ambiente, como numa *engine* (2.1; *Game Loop*, dúvida 2).
- **No jogo:** `src/atmos/ambiente.lua`. Cada passo emite o tempo
  (`emit(periodo * 1000)`, linha 42), depois a entrada (`emit(e)`, linha 46),
  depois `draw` (linha 52), com passo fixo e acúmulo do tempo real
  (`ADEQUACOES_NYSTROM.md`, A8).
- **Por que um ambiente próprio:** o `atmos.env.pico` instalado mede o tempo
  sem o processamento do quadro. Com 12 ms de trabalho por quadro, 1 s real
  vira 0,24 s de programa. A proposta de correção e de passo fixo está em
  `PROPOSTA_ENV_PICO.md`.
- **O fluxo de telas é um laço com `await`:** `main.atm:20-25`,
  `loop { var v = await Menu() ... :CENTRO => await Centro() ... }`.

## 3.2 Tarefas, hierarquia e tempo de vida

**Conceito (manual, *Structured Deterministic Concurrency*):** "tasks in
Atmos are treated in the same way as local variables of structured
programming: When a block of code terminates or goes out of scope, all of
its local variables become inaccessible to enclosing blocks. In addition,
all of its pinned tasks are aborted and properly finalized by deferred
statements." Liga à regra dos blocos da 2.2.1 e à concorrência estruturada
da 2.4.

**Os três tipos (manual, *Tasks*):** `task` (protótipo), `xtask`
(instância) e `tasks` (*pool*). Formas de criar:
- `spawn T(...)` devolve a referência;
- `spawn @ts T(...)` cria a tarefa numa *pool*;
- `spawn { ... }` cria uma tarefa transparente, sem referência;
- `pin t = spawn { ... }` promove o bloco a tarefa normal.

**O que prende a tarefa ao bloco não é o `pin`.** "A task or pool is always
lexically attached to an enclosing block, which on termination,
automatically aborts its owned tasks and pools. A pin assignment, which is
mandatory for pools, explicitly attaches the reference to the declaration
block. By default, an unassigned spawn attaches the new task to the
enclosing block" (manual, *Tasks*). Ver `ANALISE_TCC.md`, seção 2.

**Tarefas transparentes:** "A transparent task has no own identity and is
owned by its enclosing non-transparent task. In addition, it delegates pub
and emit operations to its owner". O `par` e o `watching` também usam
tarefas transparentes por dentro. Isso explica o alcance do `emit` de um
bloco anônimo (3.4).

**Hierarquia léxica (guia, seção 3.2):** "Tasks form a hierarchy based on
the source position in which they are spawned. Therefore, the lexical
structure of the program determines the lifetime of tasks." O exemplo do
guia mostra a tarefa de fora que termina e aborta a de dentro.

**Testes:**
- `tests/synch.atm`: um `spawn { await 1s; ... }` seguido de `print`; o
  programa termina em 0,02 s sem imprimir, porque a tarefa é abortada com o
  bloco. O contraste com o `setTimeout` de JavaScript está em
  `DUVIDAS_LEITURA.md`, testes do vídeo.
- `tests/atmos/abortada_no_fim.atm` e `dentro_de_bloco.atm`: o `defer` mostra
  que a tarefa é abortada, e não esquecida.
- `tests/synch2.atm`: para esperar a tarefa, `pin t = spawn {...}` e
  `await(t)`.

**`pub` (manual, *Pub*):** um único campo público, lido de fora como
`t.pub`. No jogo, `carta.atm:10` e o `pub.vidas` do pinguim
(`bean_counters.atm:76`).

**Pools (manual, *Tasks*; guia, 5.2):**
- `tasks()` sem argumento não tem limite ("If the limit is omitted, the pool
  is unbounded"); `tasks(n)` guarda no máximo `n` tarefas, e "if the pool
  becomes full, further spawns fail and return nil". A *pool* agrupa tarefas
  relacionadas ("groups related tasks as a collection"), que não precisam ser
  do mesmo tipo. O usuário corrigiu isso no texto em 27/11;
- quando a *pool* sai de escopo, as tarefas são abortadas;
- uma tarefa que termina "is automatically removed from the pool but only
  between environment steps" (guia, 5.2). É um detalhe a conferir antes de
  afirmar;
- no jogo:
  - `pin predios = tasks(3)` (`centro.atm:18`);
  - `pin playerDeck = tasks(num_cartas)` e `enemyDeck` (`dojo.atm:30, 32`);
  - `pin puffles = tasks(#path_puffles)` (`pega_puffles.atm:30`);
  - `pin cargas = tasks()` e `plataforma` (`bean_counters.atm:30, 34`);
- relação com o *Object Pool* de Nystrom: limite de tamanho e ciclo de vida,
  mas sem reaproveitar memória (`PADROES.md`, seção 11; `DUVIDAS_LEITURA.md`,
  Object Pool).

**`await(false)` no fim das tarefas que criam filhas.** `Predio`
(`predio.atm:13`), `Plataforma` (`plataforma.atm:31`) e o pinguim do Bean
Counters (`pinguim.atm:110`) terminam com `await(false)`. Sem essa linha, a
tarefa chegaria ao fim e abortaria as próprias filhas (`Image_Hover`,
`XClickable`, as pilhas). É a consequência direta de `tests/synch.atm`.

**Esperar uma tarefa e usar o resultado (passagem de continuação).** Pelo
manual (*Await*), "A bare call (e.g., `await T()`) spawns the given task and
awaits its termination, evaluating to the task final value". No jogo:
- `var v = await Menu()` (`main.atm:21`);
- `val v = await Pinguim(...)` e
  `set moedas = moedas + match v { :BEAN => await BeanCounters() ... }`
  (`centro.atm:41-48`).

É o padrão *Continuation Passing* do Pingus (`PADROES.md`, seção 4).

**Hierarquias de tempo de vida (estudo do Pingus).** Saiu da 2.4; o usuário
pediu para citá-lo junto com o Atmos.
- "Entities typically form a lifespan hierarchy in which a terminating
  container entity automatically destroys its managed children".
- Em C++, cada `add` num contêiner pede o `remove` correspondente. A
  entidade esquecida continua a ser atualizada, mesmo com coletor de lixo
  (*lapsed listener*).
- Em Céu, as entidades que coexistem ficam no mesmo bloco, e "lexical
  lifespan never requires containers, allocation and deallocation, or
  explicit references", "similarly to stack-allocated local variables". As
  instâncias dinâmicas saem da *pool* quando terminam.
- Fonte: `pingus-ceu` (`fsantanna.github.io/pingus`, seção 4).
- No jogo: o Escape aborta o minigame inteiro (`PADROES.md`, seção 5).

**A armadilha.** Os prédios criados no corpo do `Centro`, fora do laço,
continuam vivos durante o minigame. Desenham por baixo dele e emitem
`:clicked`, e um clique onde fica um prédio chegava ao Dojo como carta
(`ANALISE_TCC.md`, seção 2; `PADROES.md`, seção 5). A tarefa vive tanto
quanto o bloco, e o bloco era largo demais. Aqui pode ficar só anunciada; a
discussão é do Cap. 5.

**Ligação com a 2.4:** a tarefa do Atmos faz o papel do escopo de Chen e
You. A árvore de tarefas é a árvore de escopos, e abortar uma tarefa aborta
a subárvore.

## 3.3 Escalonamento determinístico

**Regras (guia, 3.1, *Lexical Scheduling*):**
- "deterministic: When multiple tasks spawn or awake concurrently, they
  activate in the order they appear in the source code";
- "cooperative: When a task spawns or awakes, it takes full control of the
  application and executes until it awaits or terminates".

O exemplo do guia imprime sempre `1, a1, 2, b1, 3, a2, b2, 4`.

**Exemplo do manual (*Structured Deterministic Concurrency*):** um
`par :any` entre `await 10s` e um contador `loop on 1s` sempre imprime 9; com
os ramos invertidos, sempre 10.

**A ordem de percurso de um `emit` (manual, *Event Signaling Mechanisms*,
figura `bcast.png`):** primeiro o bloco ativo da tarefa; depois as tarefas
desse bloco, em sequência; depois o bloco aninhado; e só então a própria
tarefa, no seu ponto de espera. As filhas reagem antes da mãe, na ordem do
código (`EQUIVALENCIA.md`, seção 2). A figura pode ser redesenhada e citada.

**Testes:**
- `tests/emit/spawn_no_quadro.atm`: o código antes do primeiro `await` roda
  no `spawn`, e o `await` só acorda com os eventos seguintes, então uma
  tarefa criada num quadro só atualiza no próximo (*Update Method*, dúvida
  7);
- `tests/synch5.atm`: no mesmo instante, os ramos rodam na ordem do código
  até o primeiro `await`.

**No jogo:** as duas fases dos puffles, `emit :puffle.direcao` e depois
`emit :puffle.anda [dt = us]` (`pega_puffles.atm:84-87`). A ordem dentro do
instante importa (*Update Method*, dúvida 2). A versão Lua reproduz a ordem
do escalonador à mão, e as mutações da `EQUIVALENCIA.md`, seção 4.1, mostram
que esses detalhes são detectados.

**Temporizadores: atenção à versão.** A seção 3.1.1 do guia atual diz que os
temporizadores "awake in perfect synchrony, regardless of the granularity of
ticks". No exemplo, um único `emit 30ms` faz expirar `await 10ms` e depois
`await 15ms`, e imprime `10ms` e `15ms`. No Atmos instalado, o mesmo exemplo
imprime `30ms` (`tests/atmos/temporizadores.atm`). Um `await` de tempo
começa do zero e não herda o excedente do anterior, e o `Temporizador` do Lua
reproduz isso (`EQUIVALENCIA.md`, seção 2). No texto, descrever a versão
usada e, se for o caso, citar a mudança da documentação numa nota.

**Por que importa:** o determinismo é o que permite o teste de equivalência
por *replay* (`EQUIVALENCIA.md`). Liga à 2.5: o tempo como entrada e as
mesmas entradas dando as mesmas saídas.

## 3.4 Eventos

**`await` (manual, *Await*):**
- espera valores e eventos (`:X`, `:X [...]`), tempo (`1s`, `:clock`), o fim
  de uma tarefa ou de uma *pool* (`T()`, `:any ts`, `:all ts`), condições
  (`until (c)`, `while (c)`) e combinações dentro de `<...>`
  (`<:X && :Y>`, `<!:X>`);
- o padrão é avaliado uma vez, quando o `await` começa, mas o
  `until`/`while` é reavaliado a cada evento;
- no jogo:
  - o filtro `await <:clicked until (it.me.pub.id == :player)>`
    (`dojo.atm:38`), que corrigiu o clique dos prédios;
  - `await <:plataforma.cheia || until (pinguim.pub.vidas == 0)>`
    (`bean_counters.atm:76`);
  - `await until (pub.rect.y > CHAO)` (`carga.atm:58`).

**`emit` é síncrono (manual, *Event Signaling Mechanisms*):** "An emit
statement traversal runs to completion before proceeding to the next
statement, just like a function call".
- **Testes:** `tests/emit/emit_sync.atm` e `emit_task.atm`
  (`ADEQUACOES_NYSTROM.md`, 10.1).
- **Para o texto:** o `emit` é o *Observer* síncrono de Nystrom como
  primitiva da linguagem, e não uma fila de eventos (*Event Queue*). Ver
  `ADEQUACOES_NYSTROM.md`, 10.2 e 10.4, que tem sugestões de texto prontas.

**Alcance (manual, *Emit*):** o alvo entre `@` pode ser:
- `:task` (o padrão), a tarefa corrente;
- `:parent`;
- `:global`;
- uma tarefa;
- um número `n`, para subir `n` níveis.

O padrão alcança a tarefa que emite e as suas descendentes, mas não as
irmãs (`emit_task.atm`). Um bloco anônimo é transparente e emite pela
tarefa nomeada que o contém (`erro_captura.atm`; manual, *Tasks*).
- **No jogo:**
  - `emit @(jogo) :pinguim.coleta` (`pinguim.atm:51`);
  - `XClickable(alvo, me)`, com `emit @(alvo) :clicked [me = me]`
    (`xclickable.atm:3-6`);
  - `XCollidable` emite `:collided` para o alvo (`xcollidable.atm:4-7`);
  - `emit @(player_card.me) :present [...]` (`dojo.atm:55-56`);
  - resta um `emit @2 :puffle.fugiu` (`puffle.atm:69`), com nível numérico.
- **Os dois erros reais de alcance** (o `:clicked` dos prédios no Dojo; o
  `until` que encerrava o laço de colisões) ficam para o Cap. 5
  (`EQUIVALENCIA.md`, 5.1).

**Tags hierárquicas (manual, *Hierarchical Tags*):** `:pinguim.coleta`,
`:pinguim.atordoado` e `:puffle.anda` são subtipos de `:pinguim` e
`:puffle`, comparados com `??`.

## 3.5 Compostos

**Manual (*Parallel*; *Watching*; *Loop*; *Toggle*):**
- `par` nunca volta; `par :all` volta quando todos terminam; `par :any` volta
  quando o primeiro termina e aborta os outros;
- `watching P { B }` "is equivalent to a `par :any`" entre `await P` e `B`;
- `loop on P` espera `P` a cada volta;
- `toggle t(false)` desliga uma tarefa, e `toggle on :T { ... }` liga e
  desliga um bloco por evento.

**O `watching` na classificação de Berry (1993, seção 4.1).** Testes novos:
- **Forte** (`tests/atmos/watching_forte.atm`): no instante em que `:X`
  ocorre, o corpo é abortado sem reagir a esse `:X`.
- **Atrasado** (`tests/atmos/watching_atrasado.atm`): um `watching :X`
  criado durante a reação a `:X` não termina com esse `:X`, só com o
  seguinte.

É o mesmo que o `do p watching s` de Esterel (aborto forte e atrasado).
Liga à 2.5.

**No jogo:**
- **`par :any`:** o menu espera os três botões, e o primeiro clicado aborta
  os outros (`menu.atm:17`). O jogo não usa `par :all`; os testes
  `tests/synch3.atm` e `synch4.atm` mostram o `par :all`.
- **`watching` com evento:**
  - o Escape do `Centro` aborta a caminhada ou o minigame
    (`centro.atm:38`);
  - a carta espera `:present` (`carta.atm:24`);
  - o lançador e o movimento do pinguim param com `:pinguim.atordoado`
    (`bean_counters.atm:55-63`; `pinguim.atm:89`).
- **`watching` com tempo:** `watching(r.dur)` (`carta.atm:32`). A duração
  numa variável pede parênteses (`ADEQUACOES_NYSTROM.md`, A10).
- **`toggle`:** a entrega bloqueada por 250 ms
  (`toggle entrega(false); await 250ms; toggle entrega(true)`,
  `pinguim.atm:40-42`).
- **`loop on`:** os componentes `loop on :draw` (`image_hover.atm:3`) e
  `loop on :clock` (`xcollidable.atm:4`), e o movimento
  `loop us on :clock` (`pinguim.atm:90`; `pega_puffles.atm:84`).
- **As máquinas de estados como posição no código:** a tabela 6.3 do
  `ANALISE_TCC.md` e os diagramas do `PADROES.md`, seção 3. O detalhe vai
  para o Cap. 5; aqui basta um exemplo, de preferência o pinguim atordoado.

**Para o Cap. 6, opcional:** a correspondência com os nós de *behavior
trees* (sequência, paralelo, repetição, guarda, pausa;
`DUVIDAS_LEITURA.md`, State, dúvida 6).

## 3.6 Finalização, aborto e erros

**Manual (*Defer*; *Abort*; *Blocks*; *Escape*):**
- o `defer` executa quando o bloco termina ou é abortado, em ordem inversa;
- `abort(t)` aborta a tarefa e as filhas, e os `defer` executam;
- `escape(:Tag)` aborta o bloco marcado com a tag.

No jogo: `abort(ret.oth)` remove a carga pega ou atingida (`pinguim.atm:54,
57`).

**Exceções (manual, *Exceptions*; guia, seção 6):**
- `throw` aborta os blocos até o `catch` correspondente; o `catch` casa pela
  tag com `??`, ou com `true` para qualquer erro;
- os erros seguem a hierarquia das tarefas: "a parent task catches errors
  from child tasks" (guia, seção 6);
- **o erro vai para quem criou a tarefa, e não para quem emitiu o evento**
  (`tests/emit/erro_captura.atm`; `ADEQUACOES_NYSTROM.md`, 10.3);
- **não documentado, visto em teste:** o `catch` não captura erros do Lua
  (`error()`, indexar `nil`), que abortam o programa
  (`tests/emit/erro_lua.atm`).

Liga à 2.4: a exceção sobe pela árvore, como em Chen e You.

**Traço bidimensional (guia, 6.1; a seção do manual é `TODO`):** uma
dimensão segue os `emit` entre tarefas, e a outra mostra onde cada tarefa
foi criada.
- **Testes:** `tests/emit/erro_cadeia.atm`, comparado com
  `erro_cadeia.lua`.
- **No jogo:** o erro do `periodo` nulo no `ambiente.lua` produziu um traço
  assim (`ADEQUACOES_NYSTROM.md`, 10.3).
- **Para o texto:** é a resposta do Atmos ao custo do *Observer* que Nystrom
  aponta (seguir uma cadeia de notificações).

## 3.7 Modelos complementares (uma frase cada; o jogo não usa)

- ***Streams* funcionais**, "à la ReactiveX" (guia, 7.1).
- **`thread`** (manual, *Thread*; guia, 7.2): "executes a block in a real OS
  thread". As *threads* são isoladas, "cannot use Atmos standard primitives
  like await, emit, or spawn", e a tarefa que chama fica suspensa até a
  *thread* terminar. São assíncronas, mas estruturadas
  (`DUVIDAS_LEITURA.md`, concorrência, dúvida 2). Liga ao "isolate their
  deterministic reactive subsystems" do Esterel (dúvida 4 do Esterel).
- Nos trabalhos futuros: usar *streams* e *threads* num jogo maior.

---

## Pontos de cuidado

1. Descrever a versão instalada, citar o manual com versão e data de acesso,
   e marcar o que só os testes mostram ("não documentado; visto em teste").
2. "Síncrono" tem vários sentidos (`DUVIDAS_LEITURA.md`, concorrência, dúvida
   1; testes do vídeo). No Cap. 3, usar no sentido da 2.5.
3. O `pin` não é o que prende a tarefa ao bloco; ele dá nome à referência e
   é obrigatório para *pools*.
4. O manual diz que o alcance padrão do `emit` é a tarefa corrente
   (`:task`). Os testes mostram que isso inclui as descendentes. Dizer as
   duas coisas.
5. **Figuras sugeridas:**
   - a árvore de tarefas do Bean Counters (`PADROES.md`, seção 2, segundo
     diagrama) para a 3.2;
   - a ordem de percurso do `emit`, adaptada da figura `bcast.png` do
     manual, para a 3.3 ou a 3.4.
6. **Tamanho previsto:** 6 a 7 páginas (esqueleto). Escolher um exemplo do
   jogo por conceito, e não todos os desta lista.
