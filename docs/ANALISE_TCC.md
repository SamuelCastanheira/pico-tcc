# Análise de apoio ao TCC

Apoio ao TCC *Desenvolvimento de Jogos: Uma Análise Comparativa entre
Orientação a Objetos e Concorrência Estruturada* (UERJ, 2026):

1. o que vale a pena ler;
2. os achados que valem análise no texto;
3. a sequência de leitura;
4. correções no artigo atual;
5. estrutura do texto e tópicos;
6. o repositório como base da comparação (inventário e métricas).

Documentos relacionados: [`EQUIVALENCIA.md`](EQUIVALENCIA.md) (o teste que
prova que as versões Lua e Atmos fazem a mesma coisa) e
[`PADROES.md`](PADROES.md) (padrões de jogos no código, com diagramas).

Referências conferidas em 23/11/2026 contra o artigo `TCC___Samuel-26.pdf`,
o Atmos `atmos-lang dev-4` (CLI v0.8; repositório `atmos-lang/atmos` em
`a06998a`) e o código do `pico-tcc`.

---

## 1. O que vale a pena ler

| Referência | O que traz para o TCC | Leitura conferida | Prioridade |
|---|---|---|---|
| Manual e guia do Atmos (`github.com/atmos-lang/atmos`, `doc/manual.md` e `doc/guide.md`) | Modelo de execução, tasks, hierarquia, `pin`/`tasks`, `par`/`watching`/`toggle`, `emit`/`await`, `defer`/`abort`, escalonamento determinístico. É a fonte primária: não há artigo que formalize o Atmos | texto integral | essencial |
| SANT'ANNA, F. *Structured Synchronous Reactive Programming for Game Development — Case Study: On Rewriting Pingus from C++ to Céu*. SBGames, 2018 (`fsantanna.github.io/pingus`) | O trabalho mais próximo do seu: reescrita da lógica de um jogo para uma linguagem síncrona, com cinco padrões de controle e as variáveis de estado como sintoma | texto integral | essencial |
| NYSTROM, R. *Game Programming Patterns*. Genever Benning, 2014 (`gameprogrammingpatterns.com`) | Game Loop, Update Method, State, Observer, Component: o vocabulário para descrever a versão Lua | capítulos citados | essencial |
| ADYA, A. et al. Cooperative Task Management Without Manual Stack Management. *USENIX Annual Technical Conference*, 2002 | Separa gerenciamento de tarefas de gerenciamento de pilha; nomeia o *stack ripping*. É a moldura teórica da comparação | texto integral | essencial |
| SMITH, N. J. *Notes on structured concurrency, or: Go statement considered harmful*. Blog, 2018 (`vorpus.org`) | A motivação mais citada da concorrência estruturada (*nurseries*; "go statements are a form of goto statement") | texto integral | alta |
| CHEN, Y.-A.; YOU, Y.-P. Structured Concurrency: A Review. *ICPP Workshops '22*, ACM, 2022, p. 1–8. DOI 10.1145/3547276.3548519 | Revisão da área; defende que a concorrência estruturada nasce das corrotinas | resumo e referências (texto integral bloqueado pela ACM) | alta |
| DE MOURA, A. L.; IERUSALIMSCHY, R. Revisiting Coroutines. *ACM TOPLAS*, 31(2), 2009. DOI 10.1145/1462166.1462167 | Corrotinas assimétricas completas, com o poder das continuações *one-shot*: a base das tasks do Atmos, que são corrotinas de Lua | texto integral (relatório técnico PUC-Rio MCC 15/04) | alta |
| SANT'ANNA, F. *Structured (Synchronous) Concurrency* (`fsantanna.github.io/sc.html`) | Concorrência estruturada comparada a threads, MapReduce, Esterel e FRP em dois eixos; defende que ela deve ser síncrona | texto integral | alta |
| BERRY, G. Preemption in Concurrent Systems. *FSTTCS*, LNCS 761, 1993, p. 72–93. DOI 10.1007/3-540-57529-4_44 | Preempção (aborto) segura exige um modelo dependente do tempo: o argumento central do `sc.html` | resumo | média |
| BERRY, G.; GONTHIER, G. The Esterel synchronous programming language: design, semantics, implementation. *Science of Computer Programming*, 19(2):87–152, 1992 | Hipótese de sincronismo, composição paralela, preempção (só as seções iniciais) | texto integral | média |
| SANT'ANNA, F. et al. The Design and Implementation of the Synchronous Language CÉU. *ACM TECS*, 16(4):1–26, 2017. DOI 10.1145/3035544 | A linhagem Esterel → Céu → Atmos: *trails*, ordem léxica, verificação de concorrência, finalização | texto integral | média |
| SANTOS, R. C. M. et al. A Memory-Bounded, Deterministic and Terminating Semantics for the Synchronous Programming Language Céu. *LCTES*, 2018. DOI 10.1145/3211332.3211334 | Semântica formal de Céu (determinismo, memória limitada, terminação) | texto integral | complementar |
| IERUSALIMSCHY, R.; DE FIGUEIREDO, L. H.; CELES, W. The evolution of Lua, continued. *Journal of Computer Languages*, 83, 101326, 2025 | Lua em jogos ("one of the leading scripting languages in game development"); corrotinas na linguagem | texto integral | média |
| IERUSALIMSCHY, R.; DE FIGUEIREDO, L. H.; CELES, W. The Evolution of Lua. *HOPL III*, ACM, 2007, p. 2-1–2-26 | Seção 6.8: delegação "introduced by Self", "mechanisms, not policy", fallbacks → tag methods → metatabelas, `__index` como tabela para delegação. Seção 6.7: corrotinas pedidas por programadores de jogos ("suspend a character and continue it later"), multitarefa cooperativa no Grim Fandango | seções 6.7 e 6.8 | alta |

Os textos da ACM ficaram atrás de uma verificação anti-robô; nesses casos, a
leitura foi da versão aberta dos autores ou, sem ela, do resumo e dos
metadados (Crossref).

## 2. Achados que valem análise no texto

| Achado | Evidência | Onde usar |
|---|---|---|
| A versão Lua é o caso "cooperativo com pilha manual" e a Atmos, o "cooperativo com pilha automática" | Adya et al. (2002): as duas dimensões; no código, o estado de cada comportamento Lua vira campo de objeto (`estado`/`prazo_tonto`, `acesso`/`prazo_bloqueio`, `fase`/`prazo_resultado`), o *stack ripping*, mesmo com as máquinas de estados explícitas | Cap. 2 (moldura) e 5 |
| A concorrência estruturada nasce das corrotinas, não da programação estruturada | Chen & You (2022), contra a visão corrente | Cap. 2 (concorrência estruturada) |
| A ideia de tarefas com escopo léxico e cancelamento seguro é antiga: as linguagens síncronas a usam desde os anos 1980 | `sc.html`: "lexically-scoped tasks with safe cancellation" | Cap. 2 e 6 (linhagem Esterel → Céu → Atmos) |
| A concorrência estruturada deve ser síncrona, e jogos cabem na hipótese de sincronismo | `sc.html`, apoiado em Berry (1993); o post cita os video games entre as aplicações que satisfazem a hipótese | Cap. 2 (programação síncrona) e 3 |
| As tasks do Atmos são corrotinas de Lua e se comportam como variáveis locais: o escopo do código define o tempo de vida | manual do Atmos, *Structured Deterministic Concurrency* ("tasks in Atmos are treated in the same way as local variables"); guia, seção 3 ("the lexical organization of tasks determines their lifetimes and also how they are scheduled"); de Moura & Ierusalimschy (2009) | Cap. 3 |
| O escalonamento é determinístico, na ordem do código | guia, seção 3.1 ("deterministic and cooperative") | Cap. 3 e 4 (é o que torna o teste de equivalência possível) |
| `pin` não é o que prende a task ao escopo: toda task criada por `spawn` já fica presa ao bloco; o `pin` dá nome à referência e é obrigatório para pools | manual, *Tasks* ("By default, an unassigned `spawn` attaches the new task to the enclosing block") | Cap. 3 |
| O alcance padrão do `emit` é a task corrente e seus descendentes; o alcance errado causou dois erros reais no projeto | manual, *Emit*; `EQUIVALENCIA.md`, seção 5.1 (o `:clicked` dos prédios chegando ao Dojo; o `until` que encerrava o laço de colisões) | Cap. 5 (custo do Atmos) |
| No Atmos, um escopo largo demais deixa tasks vivas além do que deveriam: os prédios da praça são criados no corpo do `Centro`, fora do laço, e por isso continuam vivos (desenhando e emitindo `:clicked`) enquanto o minigame roda dentro do `Centro`; um clique onde fica um prédio chegava ao Dojo como se fosse uma carta | `src/atmos/screens/centro/centro.atm:17-48` (a pool `predios` no bloco do `Centro`; o minigame no `await` dentro do laço); filtro em `dojo.atm:34`; no Lua, o `Centro` repassa cada evento só à fase corrente, e é o `Pinguim` que trata o clique num prédio (`centro/pinguim.lua`, `evento`). Correção estrutural possível: criar os prédios num bloco `do { ... await Pinguim(...) }` dentro do laço, para morrerem quando o pinguim chega (exige ajustar o Lua para manter a equivalência) | Cap. 5 (tempo de vida segue o escopo: vantagem e armadilha do Atmos; contraste com o repasse explícito do Lua) |
| No Lua, a ordem das chamadas dentro do quadro é semântica, e um prazo criado num passo só pode contar no seguinte; no Atmos, isso vem do escalonador | `EQUIVALENCIA.md`, seções 2 e 4.1 (seis de oito mutações detectadas são desses detalhes) | Cap. 5 (custo do Lua) |
| As duas versões fazem exatamente a mesma coisa, quadro a quadro | `EQUIVALENCIA.md`: todos os roteiros, quatro sementes, todos os quadros iguais | Cap. 4 e 5 (validade da comparação) |
| Com versões limpas e equivalentes, o tamanho fica parecido (1041 × 905 linhas), mas as condicionais caem onde há fases (Bean Counters 23 × 7) | seção 6.2 | Cap. 5 |
| O jogo estudado tem os cinco padrões do Pingus | `PADROES.md` (máquinas de estados, continuação, despacho, tempo de vida, sinalização, com diagramas) | Cap. 4 (critérios) e 5 |
| A comparação é entre abordagens, não entre linguagens: o Atmos compila para Lua e imita a sua semântica | manual do Atmos, *DESIGN* ("mimics most of the semantics of Lua") | Cap. 1 e 4 |
| Céu verifica a concorrência em tempo de compilação, ordena as *trails* pelo código e gerencia memória pelo escopo léxico | TECS 2017; manual do Céu v0.30, *Overview* | Cap. 6 |
| Esterel: o paralelo termina quando todos os ramos terminam | Berry & Gonthier (1992) | Cap. 2 e 3 (origem do `par :all`) |
| O ambiente `atmos.env.pico` media o tempo sem o processamento do quadro: com 12 ms de trabalho por quadro, 1 s real virava 0,24 s de programa, e a versão mais cara (Atmos) andava mais devagar. O trabalho propõe uma correção e uma opção de passo fixo; com ela, o jogo dispensa o ambiente próprio e segue equivalente | `PROPOSTA_ENV_PICO.md` (medição e teste) | Cap. 3 (ambiente) ou 4 (metodologia) |
| A política de tempo do jogo mudou quatro vezes (passo variável medido errado, variável, fixo com sincronização, fixo com acúmulo) mexendo só no laço: no Lua, uma linha virou seis, e nenhum objeto mudou. No código original, cada tela lia o relógio (`pico.get.now`), e a troca exigiria mexer em quatro arquivos; a reescrita em classes passou o tempo como argumento (`tempo(dt)`, o `update` de Nystrom) | `ADEQUACOES_NYSTROM.md` A8; `DUVIDAS_LEITURA.md`, *Game Loop* 5, 7 e 8; commits `2bfe9be`, `dfa8702`, `f8870a7` | Cap. 2 (2.1, separação entre *Game Loop* e *Update Method*) ou 4 |
| O `emit` do Atmos é síncrono: quem emite espera as tasks acordadas chegarem ao próximo `await`. É o Observer síncrono do Nystrom como primitiva, e não um Event Queue | manual, *Event Signaling Mechanisms* ("runs to completion before proceeding to the next statement"); guia 3.1; `tests/emit/emit_sync.atm`, `emit_task.atm`; `ADEQUACOES_NYSTROM.md` 10.1 e 10.2 | Cap. 3 e 5 (sinalização) |
| O custo do Observer que Nystrom aponta (seguir uma cadeia de notificações só pela execução) tem resposta no Atmos: o traço bidimensional segue os `emit`s entre tasks e mostra onde cada uma foi criada; no Lua, o traceback comum já mostra a cadeia, porque o observador é uma chamada | guia 6.1; `tests/emit/erro_cadeia.atm` e `erro_cadeia.lua`; `ADEQUACOES_NYSTROM.md` 10.3 | Cap. 5 (depuração da comunicação) |
| No Atmos, o erro sobe pela hierarquia de quem criou a task, não volta para quem emitiu; o `catch` captura `throw`, mas não erros do Lua (`error()`, indexar `nil`), que abortam o programa (não documentado) | guia 6; manual, *Exceptions*; `tests/emit/erro_captura.atm`, `erro_lua.atm` | Cap. 3 (erros) e 5 |
| Um bloco anônimo (`spawn { }`) é transparente: o seu `emit` padrão alcança a árvore da task nomeada que o contém, não só o próprio bloco | `tests/emit/erro_captura.atm`; `ADEQUACOES_NYSTROM.md` 10.2 | Cap. 3 (alcance do `emit`) |
| Lua oferece o mecanismo do Self (delegação pelo `__index`), e o jogo o usa no estilo de classes, como Nystrom diz ser comum em JavaScript; os autores de Lua atribuem a delegação ao Self e resumem o projeto como "mechanisms, not policy" (o `Objeto` é a política do jogo) | HOPL 2007, seção 6.8; Nystrom, *Prototype*; `ADEQUACOES_NYSTROM.md` seção 11 | Cap. 2 (2.2) |
| As corrotinas entraram em Lua também a pedido de programadores de jogos, para "suspender um personagem e continuá-lo depois" (Grim Fandango); as tasks do Atmos são corrotinas de Lua | HOPL 2007, seção 6.7 | Cap. 1 e 2 (2.4) |
| No Atmos, uma task criada por `spawn` e não esperada é abortada quando o bloco que a criou termina (o `defer` executa); por isso as tasks do jogo que criam filhas terminam com `await(false)`. Em JavaScript, o `setTimeout` que ninguém espera roda depois: é o *go statement* de Smith | `tests/synch*.atm` (exemplos adaptados de Web Dev Simplified, 2018); guia 3.2 e 3.2.1; `predio.atm:13`, `plataforma.atm:31`, `bean_counters/pinguim.atm:110`; `DUVIDAS_LEITURA.md`, testes do vídeo | Cap. 3 (tarefas e tempo de vida; compostos) |
| Estado compartilhado entre máquinas: no Atmos, um estado guardado como posição não pode ser consultado e chega aos outros só como eventos (borda: falha com quem não está esperando, está fora do alcance, nasce depois, ou se a saída não sai); no Lua, o campo é um nível sempre legível (falha com a ordem do passo e com testes esquecidos). Sem caso errado no jogo; o pinguim tonto é o exemplo | `ESTADO_COMPARTILHADO.md` (28/11/2026) | Cap. 5 (Tabela 6, 5.1, 5.4), se for levado ao texto |
| O Atmos é experimental e não tem artigo próprio | manual ("Atmos is in **experimental stage**") | Cap. 3 (citar o manual com versão e data) |

## 3. Sequência de leitura

| Ordem | Leitura | O que tirar | Onde entra |
|---|---|---|---|
| 1 | Manual e guia do Atmos (manual: *DESIGN*, *Tasks*, *Task Operations*, *Exceptions*; guia: seções 1 a 6, com 6 *Errors* e 6.1 *Bidimensional Stack Traces*) | Modelo de execução, hierarquia, compostos, eventos, finalização, erros e traço bidimensional | Cap. 3 |
| 2 | Sant'Anna, Pingus (2018) | Os cinco padrões; variáveis de estado como sintoma; LOC "densas" | Cap. 4 e 6 |
| 3 | Nystrom (2014): *Game Loop*, *Update Method*, *State*, *Observer*, *Component* | O vocabulário da versão Lua | Cap. 2 e 4 |
| 4 | Adya et al. (2002) | Tarefas × pilha; *stack ripping* | Cap. 2 (moldura da comparação) |
| 5 | Smith (2018) e Chen & You (2022) | Definição e origem da concorrência estruturada | Cap. 2 |
| 6 | de Moura & Ierusalimschy (2009) | Corrotinas assimétricas completas | Cap. 2 e 3 |
| 7 | Sant'Anna, `sc.html`, e Berry (1993) | Concorrência estruturada síncrona; preempção; jogos e a hipótese de sincronismo | Cap. 2 |
| 8 | Berry & Gonthier (1992), seções iniciais | Hipótese de sincronismo, paralelo, preempção | Cap. 2 |
| 9 | Céu: TECS 2017 (LCTES 2018 como complemento) | A linhagem até o Atmos | Cap. 6 |
| 10 | Ierusalimschy et al. (2025) | Lua em jogos | Cap. 1 e 2 |
| 11 | Ierusalimschy et al. (2007, HOPL), seções 6.7 e 6.8 | Objetos por delegação (do Self) e "mechanisms, not policy"; corrotinas a pedido de jogos | Cap. 2 (2.2 e 2.4) e 1 |

### 3.1 Leitura para a 2.3 e a 2.4 (eventos e corrotinas)

O tamanho das seções não é restrição (o que sobrar pode ir para os
capítulos sobre Lua e Atmos). A base são dois artigos, já no `ref.bib` e nos
Downloads, mais o que já foi lido do HOPL; a pesquisa de 27/11 acrescentou
duas fontes ligadas a jogos (fim desta seção). Páginas do PDF.

**Adya et al. (2002)**, `adyahowell.pdf`, cerca de 6 páginas:

| Ler | Páginas | O que tirar |
|---|---|---|
| Resumo e 1 *Introduction* | 2 | a tese: "orientado a eventos" e "com threads" misturam dois eixos |
| 2.1 *Task management* e 2.2 *Stack management* | 3 | os dois eixos: preemptiva × cooperativa; pilha manual × automática; o exemplo da tarefa dividida em tratadores |
| 2.4 *Conflict management* (curta) | 3–4 | na cooperativa, o código entre duas cessões é atômico: é o argumento do determinismo, que volta na 2.6 |
| 2.6 *How the concepts relate* e a Figura 1 | 4–5 | a matriz e o "sweet spot" (cooperativa com pilha automática), que é onde o Atmos fica |
| 3.1 *Automatic versus manual* e 3.2 *Stack Ripping* | 5–7 | a definição de *stack ripping*: o que seria variável local vira estado guardado entre chamadas |

Pular: 2.3 e 2.5 (E/S e particionamento de dados, de servidores) e a seção
4 (a implementação híbrida no Windows). A 3.3 (*Hidden concurrency
assumptions*, p. 7) é opcional: o risco da pilha automática é uma função
ceder o controle sem que quem a chama saiba. Vale uma frase se o texto
quiser mostrar o custo do outro lado; no Atmos, o `await` é explícito e só
existe dentro de tasks.

**de Moura e Ierusalimschy (2009)**, `1462166.1462167.pdf`, cerca de 9
páginas:

| Ler | Páginas | O que tirar |
|---|---|---|
| 1 *Introduction* | 1–3 | por que as corrotinas sumiram das linguagens e por que voltar a elas (cita eventos e multitarefa cooperativa) |
| 2 *A Classification of Coroutines* (2.1 a 2.4) | 3–6 | simétricas × assimétricas, de primeira classe, *stackful*; "corrotina completa" |
| 3.1 *Coroutine Operators* | 6–7 | `create`, `resume`, `yield` |
| 4.1 *An Example...* (Lua) | 10–11 | as corrotinas de Lua como caso concreto |
| 4.4 *Cooperative Multitasking* | 15–17 | na multitarefa cooperativa, a intercalação é determinística e não há condições de corrida; cita Adya. Este trecho pode substituir quase todo o texto antigo sobre concorrência assíncrona da 2.4 |
| 6 *Final Remarks* | 27–28 | o resumo da tese, para citar |

Pular: 3.2 (semântica operacional), 4.2 e 4.3 (geradores e programação
orientada a objetivos) e a seção 5, da qual basta a frase de que as
corrotinas assimétricas completas têm o mesmo poder das continuações
*one-shot* (início da seção 5, p. 17).

**Já lido, só citar:** HOPL 2007, seção 6.7 (corrotinas pedidas por
programadores de jogos, Grim Fandango) e Nystrom, *Update Method* (a
citação das corrotinas já está na 2.1; a 2.4 remete a ela).

**Pesquisa de 27/11: o que vale acrescentar.**

| Fonte | Por que entra | O que ler | Onde |
|---|---|---|---|
| MAGGIORE, G.; BUGLIESI, M.; ORSINI, R. *Monadic Scripting in F# for Computer Games*. TTSS 2011, publicado nas *Electronic Notes in Theoretical Computer Science* (volume a confirmar no ScienceDirect). Cópia aberta: `academia.edu/108447293` | É o único artigo encontrado que liga diretamente as duas pontas do TCC em jogos: os scripts de personagens costumam ser escritos como máquinas de estados, os projetistas pensam em sequências de ações, e as linguagens de script (Lua à frente) usam corrotinas para construir essas máquinas implicitamente. Não li o texto integral, só o resumo e trechos; em 27/11, as três cópias (scispace, academia.edu, página do autor) estavam inacessíveis, e o artigo ficou fora do texto até ser lido | introdução e motivação (as primeiras páginas) | 2.4 (corrotinas em jogos) e Cap. 6 (trabalhos relacionados: outra linguagem que troca a máquina explícita por sequência) |
| Unity, manual, *Coroutines* (`docs.unity3d.com/Manual/Coroutines`) | Documentação, não artigo, mas mostra o uso em um motor de jogos de grande uso: corrotinas para "espalhar tarefas por vários quadros", e `WaitForSeconds` como alternativa a pôr a tarefa no `Update`. É o *Update Method* × corrotina dito pelo próprio motor | a página inteira (curta) | 2.4, uma frase; citar com versão e data de acesso |
| DE MOURA, A. L.; RODRIGUEZ, N.; IERUSALIMSCHY, R. *Coroutines in Lua*. *Journal of Universal Computer Science*, 10(7):910–925, 2004. DOI 10.3217/jucs-010-07-0910 | Opcional: o artigo específico sobre as corrotinas de Lua (assimétricas, completas). Só se o texto quiser uma citação própria para Lua; o TOPLAS 2009 e o HOPL 6.7 já cobrem | seções iniciais | 2.4 |

**Encontradas e deixadas de fora:** Lauer e Needham, *On the Duality of
Operating System Structures* (1979), a origem do debate eventos × threads,
que o Adya resume; Gallaba et al., *Don't Call Us, We'll Call You:
Characterizing Callbacks in JavaScript* (ESEM 2015), empírico e sobre
JavaScript; Krohn et al. (*Tame*, 2007) e Cunningham e Kohler (2005), que
tratam do mesmo custo de dividir funções em *callbacks*, já coberto pelo
*stack ripping* de Adya; von Behren et al. (2003) e Ousterhout (1996).
Elizarov et al., *Kotlin Coroutines: Design and Implementation* (Onward!
2021, DOI 10.1145/3486607.3486751), é candidato para a 2.5 (concorrência
estruturada numa linguagem de grande uso), não para a 2.4.

**Uma troca no `ref.bib`.** O texto antigo da 2.4 cita as notas de aula de
Waterloo (`waterloo_concurrent_programming`) para memória compartilhada e
passagem de mensagens. Com o texto reduzido a um contraste, essa parte pode
sair; se ficar, citar o Raynal (`book`), que já está no texto, em vez de
notas de aula.

### 3.2 Leitura para a 2.4 (concorrência estruturada)

O usuário lê antes de o texto ser escrito, para validar.

**Smith (2018)**, *Notes on structured concurrency* (blog, `vorpus.org`):

| Ler | O que tirar |
|---|---|
| *What is a go statement anyway?* | o que conta como "go": threads, *callbacks*, *futures* (registrar um *callback* equivale a iniciar uma tarefa em segundo plano) |
| *go statement considered harmful* | a analogia com o `goto`; a tarefa sobrevive a quem a criou; a limpeza automática de recursos e o tratamento de erros quebram |
| *Nurseries: a structured replacement for go statements*, com as subseções *Nurseries preserve the function abstraction*, *Automatic resource cleanup works* e *Automated error propagation works* | o bloco só termina quando todas as tarefas dentro dele terminaram |

Pular ou passar rápido: a história do `goto` (a 2.2 já tem Dijkstra) e
*Nurseries in practice*.

**Chen e You (2022)**, `3547276.3548519.pdf` (páginas do PDF):

| Ler | Pág. | O que tirar |
|---|---|---|
| Introdução, só o segundo parágrafo | 1 | a definição: o tempo de vida das tarefas preso a uma construção com uma entrada e uma saída |
| 3.1 (início) e as quatro regras (3.1.1 a 3.1.4) | 2–4 | o cancelamento uma a uma antes; o escopo; a árvore de escopos |
| 3.1.5 *Exception Handling with Scopes* | 4 | o erro cancela as irmãs e sobe pela árvore; o contraste com o Pthread |
| 3.2.2 *Coroutine 2.0* | 6 | corrotinas com laço de eventos e o `async`/`await` |
| 3.2.3 *The Birth of Structured Concurrency* | 7 | o código de cancelamento que vira máquina de estados; Sústrik e a libdill |

Pular: a tese da origem nas corrotinas (resumo e fim da introdução), a 3.2.1
(o debate threads × eventos, já coberto pelo Adya) e a 3.2.4 (aplicativos
móveis).

**Sant'Anna**, `sc.html`: só para a ponte com a 2.5 (tarefas com escopo
léxico e cancelamento seguro já existem nas linguagens síncronas); a leitura
completa é da 2.5.

### 3.3 Leitura para a 2.5 (programação síncrona)

Roteiro de 27/11/2026. O usuário lê antes de o texto ser escrito, para
validar. A 2.5 segue o esqueleto:
- P1, a hipótese de sincronismo;
- P2, o paralelo e a preempção em Esterel;
- P3, Berry e o `sc.html`: a preempção segura pede um modelo dependente do
  tempo, e os jogos cabem na hipótese;
- P4, a linhagem Esterel, Céu e Atmos.

O Pingus fica para o Cap. 3.

**Ordem sugerida (27/11/2026).** São cerca de 25 páginas no total. Cada
leitura prepara a seguinte.

1. **Esterel 1992** (item 1 abaixo; ~7 p.): a hipótese de sincronismo, o
   paralelo e o `watching`. É a base de tudo.
2. **Berry 1993** (item 3; ~6 p.): o que é preempção, *may* × *must*, por que
   ela pede um modelo dependente do tempo, e o instante definido pelas
   entradas.
3. **`sc.html`** (item 2; curto): junta a 2.4 e a 2.5, com os dois eixos e
   "SC must be in quadrant C".
4. **Pichon-Pharabod 2025** (item 6; ~6 p.): a preempção como conceito
   central dos jogos, o custo de codificá-la com *flags* e os limites do
   modelo.
5. **Céu 2017** (item 4; ~3 p.): a linhagem Esterel, Céu e Atmos, e o tempo
   definido por eventos externos.
6. Opcional: **Benveniste 2003** (item 5; 2 p.).

**Perguntas para ler com olho crítico:**
- **A hipótese vale para o jogo?** Ela exige que cada reação termine antes
  da próxima entrada. O Céu (p. 6) diz que, se não terminar, os atrasos se
  acumulam. No jogo, o Atmos gasta mais por quadro que o Lua
  (`PROPOSTA_ENV_PICO.md`, seção 2). Qual é a folga dentro dos 16 ms?
- **O que é um instante no Atmos?** Em Esterel, o instante vem de um relógio
  ou de sinais. Em Céu, cada evento externo é um instante (seção 4). No
  jogo, o ambiente emite de 0 a 5 `:clock` por volta, depois a entrada,
  depois `:draw`. Então uma volta do laço tem vários instantes?
- **O `watching` do Atmos é aborto forte ou fraco, imediato ou atrasado**,
  nos termos de Berry 1993 (seção 4.1)? O `await` só acorda com eventos
  seguintes (Update Method, dúvida 7), o que sugere aborto atrasado. Conferir
  no manual antes de escrever o Cap. 3.
- **Pichon-Pharabod é manifesto.** Ele argumenta que o modelo síncrono
  "combina com a intuição", mas sem dados. O que o TCC pode dizer, com o seu
  jogo, que um manifesto não diz (os números da seção 6.2, os erros da
  `EQUIVALENCIA.md`)? E o que o TCC também não prova (um só programador, um
  só jogo)?
- **Os limites do modelo:**
  - o cálculo longo não cabe numa reação (Esterel 1992, seção 1.4; Céu,
    p. 2; Pichon-Pharabod, seção 5);
  - o tempo contínuo também não cabe (Pichon-Pharabod, *cyberphysical*). No
    jogo, a física avança em passos fixos de 16 ms.
  
  O Atmos separa o controle (Atmos) do cálculo (Lua), como sugere
  Pichon-Pharabod.
- **Determinismo e causalidade.** Esterel precisa de análise de causalidade
  (seções 6 a 8 de 1992; Berry 1993, p. 82). O Céu diz que a semântica de
  Esterel é não determinística dentro de uma reação e escolhe outro caminho
  (p. 1). O Atmos usa a ordem do código (guia 3.1). Isso troca o problema de
  causalidade por uma ordem que o programador precisa conhecer?
- **Cuidado com a palavra "síncrono"**: ver a dúvida 1 de concorrência e os
  testes do vídeo em `DUVIDAS_LEITURA.md`. "Preempção", em Berry, quer dizer
  abortar uma tarefa, e não multitarefa preemptiva.

**1. Berry e Gonthier (1992)**, *The Esterel synchronous programming
language* (`esterel` no `.bib`). O PDF já está nos Downloads, como
`ESTEREL.pdf` ou `1-s2.0-016764239290005V-main.pdf`. São 66 páginas, das
quais bastam umas 7. A página do PDF difere da página da revista em 86.

| Ler | PDF (revista) | O que tirar | Onde |
|---|---|---|---|
| 1.1 *Reactive systems* | 2 (88) | sistema reativo: mantém interação permanente com o ambiente, reagindo às entradas; os *video games* estão entre os exemplos típicos | P1 e P3 (jogos são reativos) |
| 1.2 *Deterministic reactive programs* | 3 (89) | determinismo: mesmas entradas, mesmas saídas, "se o tempo físico for considerado uma entrada como as outras"; determinismo não é sequencialidade; a concorrência determinística só existe nas linguagens síncronas | P1; liga ao *replay* (Cap. 4) e ao tempo como evento (`:clock`) |
| 1.3, só do "Quite amazingly" ao fim | 4–5 (90–91) | os três problemas da concorrência assíncrona: reações que competem, primitivas de tempo sem significado preciso, cada processo vendo o ambiente de um jeito | P1 (contraste; opcional) |
| 1.4 *The synchrony hypothesis* | 5–6 (91–92) | **o centro da seção**: cada reação é instantânea e, por isso, atômica; os processos reagem instantaneamente uns aos outros; comunicação por difusão instantânea; "statements take time if and only if they say so" (`await 30 MILLISECOND` dura exatamente 30 ms) | P1 |
| 1.5, só os três primeiros parágrafos | 6–7 (92–93) | o estilo imperativo de Esterel; sinais com difusão instantânea; o exemplo do `do ... watching 100 METER`, em que o corpo é morto pelo `watching` | P2 |
| 3.3, só os itens do `watching` e do paralelo | 16–17 (102–103) | `watching`: o corpo é morto, sem executar, no instante em que o sinal ocorre; paralelo: termina quando os dois ramos terminam | P2 (origem do `watching` e do `par :all`) |

Pular as seções 2 (módulos), 4 (instruções derivadas), 6 a 8 (semânticas e
causalidade) e 9 (compilação). A seção 5 é opcional: um exemplo completo,
que é um jogo (o *reflex game*, p. 25–27 do PDF).

**2. Sant'Anna, `sc.html`** (`sc-sant-anna`). É curto: ler inteiro. Já foi
lido em parte para a dúvida 1 de concorrência, em `DUVIDAS_LEITURA.md`.
- **Os dois eixos:** o paradigma (procedural × funcional) e a semântica de
  escalonamento (síncrona × assíncrona). Os quatro quadrantes são *threads*,
  *map-reduce*, Esterel e FRP.
- **As duas frases iniciais de Berry**, citadas no post: a preempção "deals
  with controlling the life and death of concurrent processes" e "requires a
  time-dependent model". Aqui, preempção quer dizer abortar um processo, e
  não multitarefa preemptiva. Vale uma frase no texto para separar os dois
  sentidos.
- **A preempção "may" × "must":** as linguagens independentes do tempo não
  garantem pontos seguros de aborto (o processo pode estar no meio de uma
  operação, segurando uma trava ou prestes a receber uma mensagem).
- **A hipótese de sincronismo:** o tempo é definido pelo fluxo de entradas,
  e a contabilidade interna leva tempo zero.
- **Onde a hipótese vale:** "GUIs, video games, and I/O-bound networked
  applications".
- **A conclusão:** "SC must be in quadrant C".

**3. Berry (1993)**, *Preemption in Concurrent Systems*
(`berry-preemption`, LNCS 761, p. 72–93). O usuário achou o texto integral
em 27/11/2026. Está nos Downloads como `PDF.js viewer.pdf`, com uma cópia
de nome `berry1993_preemption.pdf`. É uma impressão sem camada de texto: a
página *n* do PDF é a página 71+*n* dos anais. Com o texto em mãos, a
citação deixa de ser indireta (não precisa mais do "apud Sant'Anna").

Basta ler umas 5 das 22 páginas (as seções 1 a 3.1 e a conclusão). Da
3.2 em diante é o cálculo formal.

| Ler | Anais (PDF) | O que tirar | Onde |
|---|---|---|---|
| Resumo | 72 (1) | "Process preemption deals with controlling the life and death of concurrent processes"; mecanismos bem definidos são essenciais na programação reativa, e "accurate handling of preemption requires a time-dependent model"; primitivas de preempção ortogonais à sequência e à concorrência | P3 |
| 1 *Introduction* | 72–73 (1–2) | preempção é negar a um processo o direito de trabalhar, para sempre (aborto) ou por um tempo (suspensão); as linguagens concorrentes estudaram muito menos a preempção que a comunicação | P2 |
| 2 *What Preemption is about* | 73 (2) | o `^C` (abortar) e o `^Z` (suspender) do Unix como as duas formas; *watchdogs* em controle de processos; "Controlling the life and death of computation and input-output tasks appears to be the most difficult problem in control-dominated reactive systems" | P2 e P3; liga ao tempo de vida da 2.4 |
| 2.1 *Must and May Preemption* | 74 (3) | a preempção "may" (o pedido de abortar pode levar um tempo arbitrário) é a única possível em formalismos independentes do tempo (Unix, CSP, CCS); sistemas reativos precisam da "must" (abortar já) | P3; o cancelamento por pedido das bibliotecas assíncronas × o aborto imediato |
| 2.2 *Preemption Primitives and Orthogonality* | 75 (4) | "a process p should not know when and why it gets preempted"; sem primitiva, seria preciso alterar o código de p acrescentando testes por toda parte, o que "would violate all good programming principles"; `abort p when a do q`; ortogonalidade: abortar ou suspender qualquer instrução, a qualquer momento, por qualquer razão; o tempo como um sinal qualquer ("abort after 30 meter") | P2 e P3; é o mesmo custo descrito por Pichon-Pharabod e o da versão Lua (os testes de fase em cada método) |
| 3 e 3.1 *The Zero-Delay Paradigm* | 75–77 (4–6) | acrescentar preempção a uma linguagem independente do tempo "does not really work", porque há contradição entre ser independente do tempo e preciso no tempo; o tempo é definido de fora pelo fluxo de entradas, e a contabilidade interna leva tempo zero; os instantes lógicos não precisam ter relação com um relógio físico (numa interface, são as teclas e os cliques); no paralelo, os processos veem as mesmas entradas no mesmo instante, por difusão; a hipótese só é abandonada na implementação final, que deve ter desempenho de pior caso previsível | P1 e P3; liga ao ambiente do Atmos, que emite o relógio e a entrada como eventos |
| 4.1, só a parte informal | 83–84 (12–13) | aborto fraco (o processo ainda reage no instante do aborto) × forte (não reage); imediato × atrasado; `do p watching s` é o aborto forte e atrasado | Cap. 3 (comparar com o `watching` do Atmos) |
| 6 *Conclusion* | 91 (20) | mecanismos parecidos em Reactive C, Statecharts e nas linguagens de fluxo de dados (o `when` de Lustre e Signal é próximo da suspensão); "Abortion makes no sense in data-flow languages" | P4 (opcional) |

**4. Sant'Anna et al. (2017)**, Céu (`ceu-tecs`). A versão aberta é o
*preprint* `ceu-lang.org/chico/ceu_tecs17_pre.pdf`, com 26 páginas, das
quais se leem 4. Os autores do *preprint* conferem com o `.bib`, o que
resolve o TODO da lista de autores.

| Ler | Pág. | O que tirar | Onde |
|---|---|---|---|
| 1 *Introduction*, só o primeiro parágrafo | 1 | as duas famílias de linguagens síncronas, a de controle e imperativa (paralelo, repetição, preempção) e a de fluxo de dados; Esterel foi a primeira de controle e influenciou várias outras | P4 |
| Início da seção 2 e a Figura 1 | 2–3 | em Céu, o programa avança numa sequência de reações discretas a eventos externos; o `await` é a única instrução que leva tempo; todo laço precisa de um `await`; Esterel e Céu lado a lado (`par/and` termina quando os dois ramos terminam, `par/or` aborta o outro) | P2 e P4 |
| 4 *Related work*, só o primeiro parágrafo | 21 | a diferença para Esterel: em Céu, cada evento externo, e não um relógio, define a unidade de tempo | P4 (é o modelo do Atmos: o `:clock` é um evento) |

Ficam para o Cap. 3 ou o Cap. 6: os eventos internos em pilha (2.2,
p. 6–8; é o `emit` síncrono do Atmos), as verificações estáticas, a
finalização e os temporizadores de primeira classe (2.5, p. 11).

**5. Opcional: Benveniste et al. (2003)**, *The Synchronous Languages 12
Years Later*, *Proc. IEEE* 91(1):64–83 (cópia aberta em
`cs.columbia.edu/~sedwards/papers/benveniste2003synchronous.pdf`). Só a
seção I até o início da I.B, nas p. 1–2 do PDF (64–65 da revista):
- no sincronismo, o tempo avança em passos, junto com um ou mais relógios;
- o programa progride por reações atômicas sucessivas;
- a Figura 1 mostra os dois esquemas de execução, guiado por eventos e por
  amostragem, que lembram o laço de jogo.

Serve de segunda fonte para o P1, se o Esterel de 1992 parecer pouco. Não
está no `.bib`.

**6. Pichon-Pharabod (2025)**, *Synchronous Programming for Kids: A
Manifesto*, *Onward! '25* (ACM, 12 p., DOI 10.1145/3759429.3762617, acesso
aberto, CC-BY). Indicado pelo usuário em 27/11/2026 ("muito bom"); PDF nos
Downloads como `3759429.3762617.pdf`.

É um manifesto, não um estudo empírico: o autor avisa que o cenário da
seção 2 "is supported by no statistics", e que a base é a experiência dele
com crianças de 8 a 12 anos num Code Club com Scratch. Serve como argumento
e como ponte, não como evidência.

O ponto forte para o TCC: o artigo descreve, em jogos feitos em Scratch,
o mesmo custo que a 2.1 a 2.3 descrevem na versão Lua, e propõe como saída
uma linguagem síncrona no estilo de Esterel.

| Ler | Pág. | O que tirar | Onde |
|---|---|---|---|
| 1.1 *The Problem* | 1–2 | as crianças descrevem o jogo com concorrência, sinais e preempção ("once A and B have happened, do C and D, until E happens…"), mas o ambiente as obriga a codificar a estrutura de controle em estado compartilhado: *flags* para cada condição, "often the program counter" incluído, e um laço que executa o passo atômico certo conforme as *flags*; "tedious and error-prone" | P3; é o *stack ripping* e a máquina de estados da 2.1 vistos de fora |
| 1.2, a tese | 2 | linguagens síncronas no estilo de Esterel combinam melhor com a intuição e apoiam melhor a programação de pequenos jogos; Berry já propunha refazer o Scratch sobre Esterel | P3 |
| 2.1, só *Dynamics* | 2 | no Scratch, o programa executa a cada quadro (1/30 s), e os tratadores que passam de um quadro se sobrepõem aos seguintes | P1 (contraste com o instante lógico) |
| 2.4 *Preemption and Atomicity* | 3–4 | "A central concept in video games is preemption"; sem preempção primitiva, é preciso testar a condição entre cada passo, e o que atravessa vários quadros vira um contador, ou seja, uma máquina de estados; a transformação "is abstraction-breaking: code that was not written to be preempted cannot be preempted as is" | P2 e P3 |
| 2.6 *Sequencing Concurrency* | 4 | `(A1 \|\| B1) ; (A2 \|\| B2)`, a fase de um jogo; sem composição sequencial da concorrência, cada objeto testa uma variável de fase | P2 |
| 2.8 *Time* e 2.9 *Summary* | 4–5 | tempo implícito (um laço não se comporta como o seu desenrolar); "reactive systems can be implemented using automata. But that does not mean that it is how they should be programmed" | P1 e P3 |
| 3.1 e 3.2 | 5 | o núcleo de Esterel (`pause` delimita os passos; `\|\|`; `signal`, `emit`, `present`; `trap`/`exit`); com `do … watching`, "the code in the body does not need to be modified to be preempted" | P2 (preempção ortogonal, o ponto de Berry) |
| 5, *Transformational vs. synchronous programming* | 6 | linguagens síncronas não servem para a parte de cálculo; "an inner, transformational language for the computational aspects, and an outer, synchronous language for the event-based aspects", como Esterel e Lustre são usadas | P4 e o limite do modelo (avaliação, item 10); é o desenho do Atmos sobre Lua |
| 5, *Hierarchical state machines* | 8 | "Esterel is a language to write hierarchical state machines, by composing them sequentially, concurrently, synchronising them with signals, and preempting them"; o `setup`/`loop` do Arduino guarda o autômato em variáveis globais | P2; liga às máquinas de estados da 2.1 |

Pular: 1.2 (desafios das crianças), o resto da 2, a 4 (protótipo) e a 7
(trabalhos futuros). A 6 é opcional (FRP e linguagens de fluxo de dados,
que também exigem codificar a estrutura de controle).

Entrada para a `ref.bib`:

```bibtex
@inproceedings{pichon-kids,
    author    = {Pichon-Pharabod, Jean},
    title     = {Synchronous Programming for Kids: A Manifesto},
    booktitle = {Proceedings of the 2025 ACM SIGPLAN International Symposium on New Ideas, New Paradigms, and Reflections on Programming and Software (Onward! '25)},
    publisher = {ACM},
    address   = {New York},
    year      = {2025},
    doi       = {10.1145/3759429.3762617}
}
```

**Já anotado em `DUVIDAS_LEITURA.md`:** os sentidos de "síncrono"
(concorrência estruturada, dúvida 1, e State, dúvida 7); o Trio como
concorrência estruturada sem sincronismo; as *threads* do Atmos como
paralelismo assíncrono preso à hierarquia (dúvida 2).

## 4. Correções no artigo atual (`TCC___Samuel-26.pdf`)

| Ponto do artigo | Problema | Correção |
|---|---|---|
| [1] Ramadan & Widyani (2013), citado para definir "jogo" | O artigo propõe um ciclo de desenvolvimento de jogos (GDLC), não uma definição de jogo | Usar uma fonte de *game studies* para a definição, como Salen & Zimmerman (*Rules of Play*, 2004) ou Juul (*Half-Real*, 2005) (não conferidas aqui) |
| [2] *The evolution of Lua, continued* | Falta o terceiro autor | IERUSALIMSCHY, R.; DE FIGUEIREDO, L. H.; CELES, W. *Journal of Computer Languages*, v. 83, 101326, 2025 |
| [3] Cormen et al., citado para o Observer e como "Nystrom [3]" | Referência errada | NYSTROM, R. *Game Programming Patterns*, 2014. Para o Observer original: GAMMA, E. et al. *Design Patterns*, 1994. A ideia de OO sem classes está no capítulo *Prototype* de Nystrom |
| [4] Chen & You, "Association for Computing Machinery, 2023" | Veículo e ano errados | *ICPP Workshops '22*, ACM, 2022, p. 1–8 |
| [5] e [7] Notas CS442 de Waterloo | Corretas, mas são notas de aula | Se possível, completar com um livro de linguagens de programação |
| [6] Raynal (2013) | Correta | Springer, 2013. DOI 10.1007/978-3-642-32027-9 |
| Seções 2.1.1 e 2.1.2 | Os dois primeiros parágrafos da 2.1.2 copiam os da 2.1.1 | Reescrever a 2.1.2 com o que é próprio de OO: encapsulamento, mensagens, herança por metatabelas (a classe base `Objeto` do jogo) |
| Seção 2.1.3 (concorrência) | Descreve a concorrência assíncrona e não determinística; o Atmos é o oposto | Encurtar e apresentar como contraste: escalonamento cooperativo, determinismo, comunicação por eventos |
| Palavras-chave ("Orientação a Eventos") × título ("Orientação a Objetos") | Inconsistentes | Alinhar (título sugerido na seção 5) |
| Resumo: "As implementações (de que?)" | Lacuna | Os minigames da Ilha Geladeira (Dojo, Bean Counters, Pega Puffles), a praça e os menus, em Lua e em Atmos |
| Introdução | Afirmações sem referente ("essas características", "essa abordagem", "determinadas estruturas"); o problema só no condicional; sem contribuições | Abrir com um exemplo concreto do jogo (a rodada do Dojo nas duas versões) e fechar com as contribuições numeradas |
| Seção 2.1, fim do segundo parágrafo | Marcador "como: ......" | Completar ou cortar |

## 5. Estrutura do texto e tópicos

Título sugerido, mais fiel ao que o projeto compara: *Desenvolvimento de
Jogos: Laço de Atualização com Objetos × Concorrência Estruturada Síncrona*.
Se preferir manter "Orientação a Objetos", explique no capítulo 1 que a
versão Lua é um laço de jogo com objetos sobre metatabelas.

O esqueleto completo, parágrafo a parágrafo, com fontes, material do
repositório e rótulos, está em [`esqueleto_tcc.tex`](esqueleto_tcc.tex): é a
estrutura a seguir para não reescrever capítulos inteiros.

Checklist da escrita (atualizado em 27/11/2026). `[x]` texto escrito;
`[ ]` falta escrever. "Material pronto" indica o que já está no repositório
e só precisa virar texto.

- [x] **Título e palavras-chave**: mantido "Orientação a Objetos"; a
  introdução explica que a versão Lua é um laço de jogo com objetos.
- [x] **Resumo**, reescrito segundo os achados.
- [x] **1. Introdução**
  - [x] jogos como sistemas interativos e o laço de jogo, com a definição de
    *comportamento* (sequência de ações que se estende por vários quadros);
  - [x] problema, com o exemplo da rodada do Dojo e o *stack ripping* (Adya);
  - [ ] pergunta explícita: como as duas abordagens diferem em
    expressividade, correção e custo, para o mesmo comportamento? (hoje está
    implícita em "comparamos essas duas formas");
  - [x] contribuições, em prosa: o mesmo jogo nas duas abordagens, a
    equivalência por replay, a análise por padrões e métricas e os erros que
    a comparação revelou;
  - [x] organização do texto.
- [ ] **2. Fundamentação teórica**
  - [x] 2.1 Jogos: laço, atualização e estados (rascunho de 27/11, no zip
    `TCC___Samuel_alterado_2`): laço e dono do laço, passo fixo, *Update
    Method*, máquinas de estados e *State*, com três listagens e citações
    das anotações do Nystrom;
  - [x] 2.2 Programação estruturada e orientada a objetos: blocos, pilha,
    objetos em Lua, protótipos e, desde 27/11, a subseção *Padrões de
    Projeto* (Observer, Flyweight/Type Object, ausentes) com exemplos do
    jogo (seção 5.1);
  - Em 27/11 (zip `TCC___Samuel_alterado_5`), o Cap. 2 foi enxugado: os
    exemplos do jogo cedo demais saíram para o Cap. 4 (listagens prontas em
    `docs/listagens_tcc.tex`); ficaram três listagens (laço, `compara`,
    `Objeto`) e a tabela de Adya. O capítulo foi de 9 para 5 páginas.
  - [x] 2.3 Eventos, corrotinas e a pilha (rascunho curto de 27/11, no zip
    `TCC___Samuel_alterado_5`): junta as antigas 2.3 e 2.4; Adya, de Moura,
    HOPL 6.7; listagens da partida do Dojo com pilha manual e como corrotina;
  - [x] 2.4 Concorrência estruturada (rascunho de 27/11, ~2,3 p., no zip
    `TCC___Samuel_alterado_7`): 2.4.1 Tarefas sem estrutura (Smith: o *go*
    como `goto`, a *nursery*); 2.4.2 Escopos e hierarquia (definição de Chen
    e You, as quatro regras, o escopo errado só visto no depurador, as
    exceções pela árvore contra o Pthread); 2.4.3 Cancelamento (cancelar uma
    a uma; corrotinas com laço de eventos e `async`/`await`; a fragmentação
    em máquina de estados; Sústrik e a libdill) e a ponte para a 2.5
    (`sc.html`). Sem a tese da origem nas corrotinas e sem aplicativos
    móveis. Na `ref.bib`, `sc-sant-anna` ganhou o ano 2022 (primeiro commit
    de `sc.md` no repositório do autor, 29/03/2022), o que tira o aviso de
    ano vazio do bibtex. Ainda em 27/11 (zip `TCC___Samuel_alterado_8`),
    reescrita enxuta, a pedido do usuário, no estilo das seções 2.1 a 2.3:
    cerca de 1 página, quatro parágrafos sem subseções nem lista, citações
    sem número de página (como no resto do texto), sem o escopo errado no
    depurador e sem a história do `async`/`await` em C\#. O usuário apontou
    que essa versão perdeu informação e não se ligava ao resto do texto; a
    versão do zip `TCC___Samuel_alterado_9` (~2,6 p.) devolve o conteúdo
    da alterado_7 no estilo das seções anteriores e abre com a subseção
    *O Tempo de Vida das Entidades*: as hierarquias de tempo de vida do
    Pingus (todas as entidades têm um tempo de vida; em C++, cada inserção
    num contêiner pede a remoção correspondente, e a entidade esquecida
    continua sendo atualizada, mesmo com coletor de lixo), a remoção de
    objetos do *Update Method* e o *lapsed listener* do *Observer*
    (Nystrom: "the hard part isn't doing it, it's remembering to do it").
    As outras ligações: Dijkstra (2.2.1), a regra dos blocos, a tabela de
    Adya, a máquina de estados da 2.1, a pergunta da 2.3.3 e, na ponte, o
    tempo de vida léxico de Céu no Pingus ("similarly to stack-allocated
    local variables"). Ainda grande e com estilo diferente: a versão do zip
    `TCC___Samuel_alterado_10` tem ~690 palavras, cinco parágrafos sem
    subseções e ~25 palavras por frase, como a 2.1 (~690) e a 2.3 (~640).
    Os parágrafos abrem pelo conceito, e não pelo autor. Mantém as
    ligações (Pingus, *Update Method*, *lapsed listener*, corrotinas,
    `goto`, regra dos blocos, Adya, máquina de estados, Céu, `sc.html`).
    Saíram: o escopo errado no depurador, a árvore fora do aninhamento e a
    história do C\#. Na versão do zip `TCC___Samuel_alterado_11` (~570
    palavras, quatro parágrafos), saíram os detalhes da Trio, a história
    Sústrik/libdill/Trio/Kotlin (confundia a cronologia) e o Pingus, que
    passou para o Cap. 3 (P2b de *Tarefas, Hierarquia e Tempo de Vida* no
    esqueleto). O *lapsed listener* com coletor de lixo agora vem só do
    Nystrom. Mas a alterado_11 reescreveu o primeiro parágrafo, e o usuário
    tinha pedido só cortes: a versão do zip `TCC___Samuel_alterado_12` é o
    texto da alterado_10 só com os três cortes e as trocas mínimas de
    coesão. O Pingus continua no primeiro parágrafo;
  - [x] 2.5 Programação síncrona (rascunho de 27/11, ~400 palavras, menos de
    uma página, no zip `TCC___Samuel_alterado_14`): Esterel 1992, Berry 1993
    (citado direto), Pichon-Pharabod 2025 (Listagem `lst:gato`), `sc.html` e
    o manual do Atmos. Na `ref.bib`, entrou `pichon-kids`. Com ela, o Cap. 2
    está completo em rascunho.
- [x] **3. A linguagem Atmos** (rascunho de 27/11; versão atual no zip
  `TCC___Samuel_alterado_18`, ~1500 palavras e 11 listagens, 7 p.: todo
  exemplo citado aparece em código, a pedido do usuário; material em
  `CAPITULO3_ATMOS.md`):
  - [x] visão geral (inspirado em Céu e Esterel, compila para Lua, tarefas
    sobre corrotinas; Esterel × Atmos) e ambiente (Listagem `lst:main`);
  - [x] tarefas, hierarquia e tempo de vida: `spawn`, `pin`, `pub`, pools,
    `await T()`, o `await(false)` do `Predio` (Listagem `lst:predio`), as
    hierarquias de tempo de vida do Pingus e a armadilha dos prédios
    anunciada;
  - [x] escalonamento determinístico, as duas fases dos puffles, o
    `spawn_no_quadro` e os temporizadores da versão usada (nota de rodapé);
  - [x] eventos: `await` com padrões, `emit` síncrono (Observer, *lapsed
    listener*), alcance e `emit` dirigido;
  - [x] compostos, o `watching` como aborto forte e atrasado e o lançador de
    cargas (Listagem `lst:lancador`);
  - [x] finalização, aborto, erros e traço bidimensional;
  - integração com Lua: só a frase da visão geral (o manual está como
    `TODO` nessa seção).
  - Na `ref.bib`, o `atmos-manual` ganhou o commit `a06998a` e a nova data
    de acesso; o TODO da versão saiu.
- [x] **4. Metodologia e implementações** (rascunho de 27/11; versão atual
  no zip `TCC___Samuel_alterado_20`, feito a partir do download do projeto
  do orientador; ~10 p., dez listagens e duas figuras; detalhes no
  `esqueleto_tcc.tex`). A pedido do usuário, sem histórico do código: as
  versões aparecem como estão, pelos padrões, com implicações e achados:
  - [x] 4.1 O jogo, com a figura das seis telas (capturas de `docs/imgs/`
    reduzidas), e o pico-sdl;
  - [x] 4.2 A versão Lua: hierarquia de despacho e retorno a cada quadro;
    *State* com objetos e superestado do Escape (`lst:telas`); a rodada do
    Dojo com enumeração e prazo (`lst:dojo-lua`) e as máquinas concorrentes
    do pinguim (`lst:pinguim-lua`), com os diagramas da Figura
    `fig:maquinas`; o *Observer* síncrono e a ordem semântica do passo
    (`lst:bean-lua`); *Type Object* e *Flyweight* (`lst:tipos`); herança e
    padrões que o jogo não usa;
  - [x] 4.3 A versão Atmos: telas como tarefas (`lst:menu`), continuação e
    superestado estruturais, os prédios vivos durante o minigame, os
    estados como posições no código, o pinguim em tarefas coordenadas por
    eventos (`lst:pinguim-atmos`), *pools*, `abort` e `await(false)`
    (`lst:bean-atmos`), componentes, `emit` síncrono e alcance, e o porquê
    do ambiente próprio (`lst:env-pico`);
  - [x] 4.4 Equivalência por replay (`lst:roteiro`), reconferida em 27/11:
    40 execuções, todos os quadros iguais;
  - [x] 4.5 Critérios: os cinco padrões do Pingus, as métricas e a
    confiabilidade pelos erros encontrados.
- [ ] **5. Resultados e discussão**
  - [ ] por padrão, com os pares Lua × Atmos da seção 6.3 (material pronto:
    os diagramas do `PADROES.md`);
  - [ ] métricas (material pronto: seção 6.2 e `tools/metricas.py`);
  - [ ] erros que a comparação revelou, nas duas versões (material pronto:
    seção 2 deste documento e `EQUIVALENCIA.md`, incluindo os prédios vivos
    durante o minigame);
  - [ ] custo de execução (o Atmos gasta mais por quadro; ver o relógio na
    seção 2 do `EQUIVALENCIA.md`);
  - [ ] ameaças à validade (versões escritas em momentos diferentes, por
    autores diferentes; um só jogo).
- [ ] **6. Trabalhos relacionados**: Pingus em Céu; Esterel e Céu;
  concorrência estruturada em Kotlin, Swift e Trio; o caso do Doom (abaixo).
- [ ] **7. Conclusão**: respostas, limitações, trabalhos futuros (*streams*,
  threads, um estudo maior).
- [ ] **Referências**: entradas novas (`adya-cooperative`, `atmos-manual`,
  `pingus-ceu`, `bohm-jacopini`, `dijkstra-goto`, `booch-ooad`,
  `programming-in-lua`, `gamma-design-patterns`) e as correções da seção 4
  (`game-cycle`, Chen & You, terceiro autor de Lua, Nystrom).

**O que se mantém, o que muda, o que falta no artigo atual.**
Mantêm-se a introdução, em linhas gerais (com as correções da seção 4), a
seção 2.1.1 e a base da 2.1.3. Mudam a 2.1.2, as referências [1] a [4], o
título ou as palavras-chave, e a posição dos trabalhos relacionados (depois
dos resultados). Faltam concorrência estruturada, eventos e inversão de
controle, programação síncrona, o capítulo do Atmos, a metodologia com o
`pico-tcc` e a equivalência, e os resultados.

**O caso do Doom (`lua_doom`).** Convém usar como estudo complementar e
curto, numa seção do capítulo 5 ou 6. Ele tem o que falta ao `pico-tcc`:
escala (a lógica inteira de um jogo comercial), migração passo a passo com
tags e equivalência provada por replay contra a versão imperativa com
*thinkers*. Dois cuidados: é um port de um port (Python → Lua), então a
comparação é entre as duas versões Lua do port, não com o Doom original; e é
um projeto ainda em correção, então fixe uma tag e use só os números dela.

---

### 5.1 Acréscimos à 2.2 a partir das leituras (26/11/2026)

**Aplicados em 27/11** no zip `TCC___Samuel_alterado_2`: os itens 1, 4, 5
e 6 na 2.2; os itens 2 e 3 foram para a 2.1, que agora está escrita (a
frase das máquinas de estados e o `tempo` como `update` aparecem lá, e a
2.2 remete a ela).

Conferido contra a 2.2 do zip alterado (`01-Background.tex`). Em ordem de
prioridade:

1. **Correção (obrigatória).** Em "Nos jogos, esse modelo encontra um
   limite", o texto cita os campos `rodada` e `espera` do Dojo. Depois da
   A9, `espera` não existe mais: o Dojo tem `fase` (`"escolhendo"` ou
   `"mostrando"`) e `prazo_resultado` (`dojo.lua:37-38`). Trocar por:
   "os campos \texttt{fase} e \texttt{prazo\_resultado}".
2. **Máquinas de estados (State, p. 152).** No mesmo parágrafo, depois da
   frase do Dojo, uma frase que liga à 2.1: "Nystrom observa que é por isso
   que as máquinas de estados são comuns em jogos: elas guardam o que é
   preciso para continuar, no quadro seguinte, de onde o comportamento
   parou~\cite{game_program_patters}." A citação do custo de retornar
   (Update Method, p. 152) e das corrotinas fica na 2.1, P3, para não
   repetir.
3. **`tempo` é o `update` (Update Method).** No parágrafo depois da
   Listagem do `Objeto`: "\texttt{tempo}, que corresponde ao método
   \texttt{update} de Nystrom," na primeira menção.
4. **O aviso é síncrono (Observer).** No parágrafo do Bean Counters, uma
   oração: "o método do observador executa por inteiro antes de o pinguim
   continuar". Prepara a comparação com o `emit` síncrono do Atmos
   (ADEQUACOES 10.4) sem antecipá-la.
5. **Opcional: herança com moderação (Update Method, p. 157).** Depois de
   "A classe \texttt{Predio} herda de \texttt{Botao}": "uma hierarquia
   rasa, uso moderado da herança que o próprio Nystrom defende, embora
   prefira a composição em hierarquias
   grandes~\cite{game_program_patters}". Só se o Cap. 5 for comparar com
   os componentes do Atmos (DUVIDAS, Update Method 8).
6. **Opcional: a motivação do Update Method (p. 158).** Em "Em jogos, cada
   entidade da cena vira um objeto", o porquê em meia frase: "cada uma traz
   o que precisa para cuidar de si, e acrescentar entidades fica mais
   fácil". Usar aqui ou na 2.1, não nas duas.

Não entram na 2.2: Command, Flyweight e Type Object (não são paradigma; o
Type Object aparece só na metodologia, se aparecer), Object Pool e o Self,
que já está.

## 6. O repositório como base da comparação

Situação em 24/11/2026. As duas versões são equivalentes quadro a quadro
([`EQUIVALENCIA.md`](EQUIVALENCIA.md)), então as métricas comparam programas
que fazem exatamente a mesma coisa.

### 6.1 Inventário

As duas versões usam as mesmas telas e os mesmos recursos (`assets/`).
Desenho, colisão e entrada vêm do pico-sdl, instalado no sistema.

| Programa | Versão Lua (`src/lua`) | Versão Atmos (`src/atmos`) |
|---|---|---|
| fluxo de telas | `main.lua` (laço: `tempo`, `evento`, `desenha`) e `jogo.lua` (classe `Jogo`: moedas, cor do pinguim, troca de telas) | `main.atm` (`loop { await Menu() ... }`) e `ambiente.lua` (relógio, entrada e `draw`) |
| menu | `screens/telas_menu/menu.lua` + `util/botao.lua` | `screens/telas_menu/menu.atm` + `util/components/botao.atm`, `image_hover.atm`, `xclickable.atm` |
| personalização | `screens/telas_menu/personalizacao.lua` | `screens/telas_menu/personalizar.atm` |
| praça (com os minigames dentro) | `screens/centro/centro.lua`, `pinguim.lua`, `predio.lua` | `screens/centro/centro.atm`, `pinguim.atm`, `predio.atm` |
| Dojo | `screens/minigames/dojo/dojo.lua`, `carta.lua` | `screens/minigames/dojo/dojo.atm`, `carta.atm` |
| Bean Counters | `screens/minigames/bean_counters/bean_counters.lua`, `pinguim.lua`, `carga.lua`, `tipos.lua`, `pilha.lua`, `plataforma.lua` | `.../bean_counters.atm`, `pinguim.atm`, `carga.atm`, `tipos.atm`, `pilha.atm`, `plataforma.atm` |
| Pega Puffles | `screens/minigames/pega_puffles/pega_puffles.lua`, `puffle.lua` | `.../pega_puffles.atm`, `puffle.atm` |
| base | `util/objeto.lua` (classe base), `util/temporizador.lua` (tempo do jogo), `util/lista.lua`, `util/vetor.lua`, `util/caminhos.lua` (pasta das imagens) | `util/vetor.atm`, `util/caminhos.lua`, `util/components/image.atm`, `xcollidable.atm` |

```bash
cd src/lua && lua main.lua
```

```bash
cd src/atmos && atmos main.atm
```

A versão Lua é orientada a objetos: `Objeto` é a classe base (herança por
metatabelas: `extend`, `new`, `init`) com três ganchos (`tempo`, `evento`,
`desenha`); cada tela e cada entidade guarda o próprio estado e só expõe
métodos (`carta:joga(r)`, `plataforma:recebe()`);
o pinguim do Bean Counters avisa o minigame como um observador
(`ao_coletar`, `ao_entregar`, `ao_ser_atingido`); cada carga aponta para o
seu tipo, uma tabela compartilhada com imagem, se é café e a imagem do
pinguim atingido (`tipos.lua`; *Type Object* e *Flyweight*; o Atmos tem o
mesmo em `tipos.atm`); o `Temporizador` conta o tempo do jogo. As telas terminam devolvendo a
próxima em `tempo`/`evento`, e o Centro guarda a fase num campo só
(`ADEQUACOES_NYSTROM.md`).

### 6.2 Métricas (`python3 tools/metricas.py`)

Contagens léxicas, sem linhas em branco nem comentários. Ficam de fora o
`ambiente.lua` (cópia do `atmos.env.pico` com passo fixo) e o
`util/caminhos.lua` das duas versões (só calcula a pasta das imagens); o
script avisa se algum outro arquivo de `src/` não for contado.

| Programa | LOC Lua | LOC Atmos | Atmos/Lua | funções Lua | tasks + funcs Atmos | if/elseif Lua | if/ifs Atmos |
|---|---:|---:|---:|---:|---:|---:|---:|
| main e jogo (fluxo de telas) | 78 | 23 | 0,29 | 7 | 0+0 | 8 | 0 |
| menu | 34 | 37 | 1,09 | 3 | 1+0 | 1 | 0 |
| personalização | 69 | 81 | 1,17 | 6 | 1+2 | 4 | 1 |
| praça | 158 | 144 | 0,91 | 16 | 4+2 | 12 | 3 |
| Dojo | 153 | 112 | 0,73 | 15 | 2+4 | 16 | 12 |
| Bean Counters | 312 | 269 | 0,86 | 35 | 5+2 | 23 | 7 |
| Pega Puffles | 153 | 175 | 1,14 | 12 | 2+4 | 12 | 11 |
| base e componentes | 84 | 64 | 0,76 | 20 | 5+6 | 2 | 4 |
| **total** | **1041** | **905** | **0,87** | | | | |

Estado que dura mais que uma chamada (Lua) ou uma reação (Atmos) e muda
depois de criado, em categorias que se correspondem (refeito em 28/11/2026,
a pedido do usuário). A contagem anterior punha os campos de `self` ao lado do
`var` e do `set` do Atmos, mas não eram comparáveis. O `set` também cria
globais, quando o nome não foi declarado; o manual só diz que o Atmos imita os
globais de Lua, e o teste confirmou. Os alvos de `set` misturavam quatro
coisas:
- locais já contadas em `var`;
- campos de `pub`;
- globais;
- índices.

Do lado Lua, os campos incluíam dados atribuídos só no `init`. As regras estão
no topo do `tools/metricas.py`; `--listas` mostra cada nome.

| Programa | Lua: campos só no init | Lua: campos alterados | Lua: controle | Atmos: locais que atravessam espera | Atmos: campos de `pub` | Atmos: globais do jogo | Atmos: total | Atmos: controle |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| main e jogo | 0 | 4 | 2 | 0 | 0 | 2 | 2 | 0 |
| menu | 4 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| personalização | 4 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| praça | 6 | 9 | 2 | 2 | 5 | 0 | 7 | 0 |
| Dojo | 5 | 10 | 6 | 2 | 1 | 0 | 3 | 0 |
| Bean Counters | 17 | 20 | 9 | 5 | 8 | 0 | 13 | 0 |
| Pega Puffles | 7 | 6 | 1 | 4 | 3 | 0 | 7 | 2 |
| base e componentes | 5 | 1 | 1 | 0 | 0 | 0 | 0 | 0 |
| **total** | **48** | **50** | **21** | **13** | **17** | **2** | **32** | **2** |

O que entra em cada categoria:
- **Globais do jogo:** `moedas` e `cor_pinguim` contam uma vez, no `main.atm`,
  que as cria. A praça e a personalização as alteram diretamente; no Lua, as
  duas são campos do `Jogo`, alterados por `ganha_moedas` e `escolhe_cor`.
- **Ficam de fora nas duas versões:**
  - as locais de uma só chamada ou reação (no Atmos, `setor`, `i`, `usadas`,
    `x`, `d`, `passo`, `img`);
  - as globais de configuração (`pico`, `package.path`);
  - as locais do laço de jogo do `main.lua` (`antes`, `atraso`), cujo
    equivalente Atmos está no `ambiente.lua`.
- **Controle:** a regra é por nome (estado, fase, acesso, lancador, tela,
  atual, fim, rodada, viva, fugiu, decorrido, prazo\*). No Lua dá 21:
  - Bean Counters: 9;
  - Dojo: 6;
  - `tela`, `fim`, `fase` e `atual` no fluxo e na praça;
  - `viva` nos puffles;
  - `decorrido` no `Temporizador`.

  No Atmos dá 2, os dois no Pega Puffles: o relógio `decorrido`, porque o
  tempo restante aparece na tela, e a marca `pub.fugiu`.
- **Limite:** uma local redeclarada a cada volta de um laço, como o `ponto`
  da praça, não é alterada por `set` e não entra.

#### Os nomes de cada categoria, por programa (para o orientador e a banca)

Saída de `python3 tools/metricas.py --listas`, com o código do commit
`0ed3499`, organizada por papel. Cada linha põe lado a lado o que faz o mesmo
papel nas duas versões.
- **Dados que mudam:** o estado alterado que não é controle de fase.
- **Controle:** os nomes que a regra `CONTROLE` do script separa.
- **Dados fixos:** os campos Lua atribuídos só no `init`. No Atmos, o mesmo
  papel é das constantes (`val`) e dos parâmetros das tarefas, que nenhuma
  das duas contagens inclui.
- **Fora da contagem:** as locais de uma só chamada ou reação, temporárias
  como as locais de um método Lua.

**Fluxo de telas** (`main.lua`, `jogo.lua` × `main.atm`): dados 2 × 2,
controle 2 × 0.

| Papel | Lua | Atmos |
|---|---|---|
| dados que mudam | `self.moedas`, `self.cor_pinguim` (campos do `Jogo`) | globais `moedas`, `cor_pinguim` (criadas no `main.atm`) |
| controle | `self.tela` (a tela corrente, padrão *State*), `self.fim` | — (a tela corrente é a posição no `loop` do `main.atm`; o fim é o `break()`) |
| à parte | globais de configuração `pico`, `package.path`; locais do laço de jogo `antes`, `atraso` (`main.lua`) | globais de configuração `pico`, `package.path`; o laço de jogo está no `ambiente.lua`, fora da contagem |

**Menu e personalização:** nada muda depois da criação nas duas versões.

| Papel | Lua | Atmos |
|---|---|---|
| dados fixos | menu: `self.botoes`, `self.fundo`, `self.jogo`, `self.logo`; personalização: `self.fundo`, `self.jogo`, `self.r_pinguim`, `self.voltar` | (constantes e parâmetros) |
| alterado fora do próprio programa | a personalização chama `jogo:escolhe_cor` | a personalização faz `set cor_pinguim` direto na global |

**Praça** (`centro.lua`, `pinguim.lua`, `predio.lua` × os `.atm`): dados
7 × 7, controle 2 × 0.

| Papel | Lua | Atmos |
|---|---|---|
| dados que mudam | `self.destino`, `self.ponto`, `self.vel`, `self.rect.x`, `self.rect.y`, `self.hitbox.x`, `self.hitbox.y` | `pub.dest`, `d` (vetor até o ponto), `vel`, `pub.rect.x`, `pub.rect.y`, `pub.hitbox.x`, `pub.hitbox.y` |
| controle | `self.fase` (`"praca"` ou `"minigame"`), `self.atual` (o objeto da fase) | — (as fases são o `await Pinguim(...)` e o `await` do minigame no laço do `Centro`) |
| dados fixos | `self.fundo`, `self.hitbox`, `self.jogo`, `self.moeda`, `self.predios`, `self.rect` | (constantes e parâmetros) |
| alterado fora do próprio programa | o `Centro` chama `jogo:ganha_moedas` | o `Centro` faz `set moedas = moedas + ...` direto na global |
| fora da contagem | — | `setor` (local da `func get_direcao`) |

Observação: o `ponto` do Atmos é uma `var` redeclarada a cada clique, nunca
alterada por `set`, e por isso não entra; o `d` faz o papel mais próximo.

**Dojo** (`dojo.lua`, `carta.lua` × `dojo.atm`, `carta.atm`): dados 4 × 3,
controle 6 × 0.

| Papel | Lua | Atmos |
|---|---|---|
| dados que mudam | `self.vitorias`, `self.derrotas`, `self.rect` (posição da carta na mão), `self.resultado` (resultado guardado na carta) | `player_wins`, `enemy_wins`, `c.pub.rect` (o Dojo reposiciona a carta) |
| controle | `self.fase` e `self.prazo_resultado` (a rodada), `self.rodada`, e na carta `self.estado`, `self.prazo`, `self.viva` | — (a rodada é o `loop in num_cartas` com as duas esperas; a carta fica na mão até o `:present` e termina com o `watching(r.dur)`, a duração que o Dojo manda, 2 s) |
| dados fixos | `self.batalha`, `self.dono`, `self.fundo`, `self.mao`, `self.tipo` | (constantes e parâmetros) |
| fora da contagem | — | `i` (`func ordenaCartas`), `usadas` (`func sorteiaCartas`); no Lua, o mesmo `usadas` é local de método |

Observação: no Atmos, o resultado da carta chega no evento
`:present [resul = ...]` e fica no `val r` da tarefa da carta
(`carta.atm:24`), não como estado alterado; no Lua, a carta passa de
`estado = "mao"` a `"jogada"` e guarda o `resultado` (`carta.lua:51-52`).

**Bean Counters** (6 arquivos de cada lado): dados 11 × 13, controle 9 × 0.

| Papel | Lua | Atmos |
|---|---|---|
| dados que mudam | `self.placar`, `self.carga`, `self.dir`, `self.img`, `self.vidas`, `self.qnt` (pilha), `self.t` (carga), `self.rect.x`, `self.rect.y`, `self.rect.h`, `self.hitbox.x` | `score`, `carga`, `dir`, `img`, `pub.vidas`, `pub.qnt`, `t`, `pub.rect.x`, `pub.rect.y`, `pub.rect.h`, `pub.hitbox.x`, e ainda `pub.rect` e `pub.hitbox` (retângulos trocados inteiros) |
| controle | `self.estado` e `self.prazo_tonto`, `self.acesso` e `self.prazo_bloqueio`, `self.lancador` e `self.prazo_lancamento`, `self.fase` e `self.prazo_fim`, `self.viva` (cargas) | — (`await 2s`, `toggle ... await 250ms`, `watching :pinguim.atordoado`, `await 0.5s`; a carga termina e sai da *pool*) |
| dados fixos | `self.caminhao`, `self.cargas`, `self.destino`, `self.fundo`, `self.giro0`, `self.hitbox`, `self.lancamento`, `self.max`, `self.neve`, `self.observador`, `self.pilhas`, `self.pinguim`, `self.plataforma`, `self.rect`, `self.tipo`, `self.vel`, `self.y` | (constantes e parâmetros) |
| fora da contagem | — | `x` (local de uma reação ao `:clock`) |

Observação: `self.lancador` é atribuído e nunca lido (seção 6.4).

**Pega Puffles** (`pega_puffles.lua`, `puffle.lua` × os `.atm`): dados 5 × 5,
controle 1 × 2.

| Papel | Lua | Atmos |
|---|---|---|
| dados que mudam | `self.capturados`, `self.fugiram`, `self.direcao`, `self.rect.x`, `self.rect.y` | `num_capturados`, `num_fugiram`, `direcao`, `pub.rect.x`, `pub.rect.y` |
| controle | `self.viva` (o puffle que fugiu) | `pub.fugiu` (a mesma marca), `decorrido` (relógio dos 100 s, porque o tempo restante aparece na tela) |
| dados fixos | `self.cercado`, `self.fundo`, `self.img`, `self.paredes`, `self.puffles`, `self.rect`, `self.relogio` (um `Temporizador`, cujo contador interno aparece em utilitários) | (constantes e parâmetros) |
| fora da contagem | — | `d` (`func slide_cerca`), `passo` (local de uma reação a `:puffle.anda`) |

**Utilitários e componentes:** controle 1 × 0.

| Papel | Lua | Atmos |
|---|---|---|
| controle | `self.decorrido` (o contador de todo `Temporizador`: é a máquina dos prazos do Lua) | — (as esperas são do *runtime* do Atmos) |
| dados fixos | `self.duracao`, `self.id`, `self.img`, `self.img_hover`, `self.rect` | (constantes e parâmetros) |
| fora da contagem | — | `img` (local de uma reação ao `:draw`, em `Image_Hover`) |

**Totais:** dados que mudam 29 × 30; controle 21 × 2; total 50 × 32.

Decisões, em vez de condicionais (refeito em 28/11/2026, a pedido do usuário).
Contar só os `if` era injusto com o Atmos, por dois motivos:
- parte das decisões passa para a estrutura (`await`, `watching`,
  `par :any`, `toggle`);
- os testes que não são `if` (`until`, `while`, braços de `ifs` e de `match`)
  não entravam, e o `if c => a => b` do Atmos entrava sem o equivalente Lua
  (`a and b or c`).

As regras estão no topo do `tools/metricas.py` (`decisoes_lua`,
`decisoes_atm`).

| Programa | Lua: testes | Atmos: testes | `await` | `watching` | `par :any/:all` | `toggle` | Atmos: total |
|---|---:|---:|---:|---:|---:|---:|---:|
| main e jogo | 5 | 3 | 3 | 0 | 0 | 0 | 6 |
| menu | 1 | 0 | 3 | 0 | 1 | 0 | 4 |
| personalização | 4 | 1 | 1 | 0 | 0 | 0 | 2 |
| praça | 13 | 6 | 7 | 4 | 0 | 0 | 17 |
| Dojo | 21 | 18 | 3 | 2 | 0 | 0 | 23 |
| Bean Counters | 23 | 10 | 12 | 5 | 0 | 2 | 29 |
| Pega Puffles | 14 | 13 | 0 | 0 | 0 | 0 | 13 |
| base e componentes | 3 | 4 | 1 | 0 | 0 | 0 | 5 |
| **total** | **84** | **55** | **30** | **11** | **1** | **2** | **99** |

O que entra em cada coluna:
- **Testes, no Lua:** `if`, `elseif`, `while` e `a and b or c` (fora das
  linhas de `if`/`while`). São 8 expressões desse tipo:
  - `pinguim.lua:89`;
  - `botao.lua:26`;
  - `carta.lua:64` e `:68`;
  - `dojo.lua:24` e `:25`;
  - `puffle.lua:37` e `:39`.
- **Testes, no Atmos:** `if`, também em expressão; cada braço de `ifs` e de
  `match`, sem o `else`; o `until`/`while` que sai de um laço ou filtra um
  `loop ... on`.
- **Esperas e preempções:** o filtro `until` de um `await` ou de um `watching`
  conta junto com eles. O `par` simples (a praça) não entra.
- **Fora da contagem:**
  - o `loop ... on`, que é despacho;
  - o `abort`, que é uma ação;
  - os 5 testes do laço de jogo do `main.lua`, cujo equivalente Atmos está
    no `ambiente.lua`.

**Leitura dos números:**
- Os testes caem onde há fases (Bean Counters 23 → 10, praça 13 → 6, fluxo
  5 → 3). Ficam perto onde os testes são regras do jogo (Dojo 21 × 18,
  puffles 14 × 13).
- O total de decisões não cai: 84 × 99, 44 delas esperas e preempções. O
  Atmos não decide menos, decide em outro lugar.
- Algumas esperas não têm teste equivalente no Lua. O menu tem 3 `await` e um
  `par :any`, contra um só `if` num laço sobre os botões.

Construções de concorrência no Atmos:

| Programa | spawn | await | watching | par | loop on | toggle | emit | tasks/pin | abort |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| main | 0 | 3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| menu | 2 | 3 | 0 | 1 | 0 | 0 | 0 | 0 | 0 |
| personalização | 4 | 1 | 0 | 0 | 3 | 0 | 0 | 0 | 0 |
| praça | 10 | 7 | 4 | 1 | 4 | 0 | 0 | 2 | 0 |
| Dojo | 4 | 3 | 2 | 0 | 1 | 0 | 2 | 4 | 0 |
| Bean Counters | 25 | 12 | 5 | 0 | 15 | 2 | 8 | 8 | 2 |
| Pega Puffles | 7 | 0 | 0 | 0 | 6 | 0 | 3 | 2 | 0 |
| base e componentes | 1 | 1 | 0 | 0 | 4 | 0 | 2 | 0 | 0 |

Leitura dos números:

- **tamanho**: o Atmos tem 13% menos linhas (905 × 1041; 904 até o alterado_29, antes do `:pinguim.recuperado`). A maior diferença
  está no fluxo de telas (23 × 78), em que a troca de telas é um laço com
  `await`;
- **decisões** (a tabela acima substitui a contagem de `if`/`ifs`, que dava
  Bean Counters 23 × 7): os testes caem onde há fases, mas o total de
  decisões não cai (84 × 99), porque entram esperas e preempções;
- **estado**: com as categorias que se correspondem, o Lua altera 50 campos e
  o Atmos 32 alvos. Tirando o controle de fase (21 × 2), o resto, que são
  dados do jogo (posições, placar, vidas, moedas), fica igual: 29 × 30. No
  Lua, cada máquina tem o seu par nome e prazo (Bean Counters:
  `estado`/`prazo_tonto`, `acesso`/`prazo_bloqueio`,
  `lancador`/`prazo_lancamento`, `fase`/`prazo_fim`, `viva`; Dojo:
  `fase`/`prazo_resultado`, `rodada`, e na carta `estado`/`prazo`, `viva`).
  No Atmos, os mesmos papéis são pontos de suspensão (`await 2s`,
  `watching :pinguim.atordoado`, `toggle ... await 250ms`);
- **custo de correção de cada versão**: no Lua, a ordem dos passos e a regra
  dos prazos criados no passo; no Atmos, o alcance dos eventos (seção 2).

### 6.3 Forma das máquinas de estados (exemplos para o capítulo 5)

| Comportamento | Lua (classes) | Atmos (tasks) |
|---|---|---|
| Dojo, rodada | `fase` = `"escolhendo"` ou `"mostrando"`: `Dojo:evento` só aceita clique em `"escolhendo"`; `joga` passa a `"mostrando"` e cria `prazo_resultado` (2 s); `Dojo:tempo` avança cartas e prazo e conta `rodada` até 3 | `loop in 3 { await <:clicked until ...>; ...; await 2s }`: a fase é o ponto do laço |
| Bean Counters, pinguim atordoado | `estado` = `"normal"` ou `"tonto"`, com `prazo_tonto` (2 s); ações de entrada e saída em `entra_tonto` e `sai_tonto`, chamadas de `pega` e de `tempo`; o minigame passa o `lancador` a `"parado"` por 2 s | `await 2s` no laço de colisões e `watching :pinguim.atordoado { ... }` seguido de `await 2s` no movimento e no lançador |
| Bean Counters, intervalo da plataforma | `acesso` = `"livre"` ou `"bloqueado"`, com `prazo_bloqueio` (250 ms), na coleta ou entrega se estiver livre | `toggle entrega(false); await 250ms; toggle entrega(true)` |
| Praça, ir até um prédio | `self.ponto` e `self.destino`; `tempo` testa a colisão e anda | `watching :collided until (...)` sobre o movimento; `watching :mouse.button.dn` recomeça a caminhada |
| Botão com destaque | `Botao:em_cima()` decide a imagem no desenho; `Menu:evento` repassa o clique a cada botão | `Image_Hover` (um `loop on :draw`) + `XClickable(alvo, me)`; `Botao` termina no primeiro `:clicked`; o menu espera com `par :any` |
| Fim do minigame | `Centro:tempo` recebe as moedas de `minigame:tempo(dt)` e cria um novo pinguim | `set moedas = moedas + await BeanCounters()`: a continuação é a linha seguinte |

Cada linha tem diagramas em [`PADROES.md`](PADROES.md): máquina de estados e
comunicação das tasks; fluxo das funções do Lua.

Nos termos de Adya et al., o Lua faz *stack ripping* organizado em objetos: o
que seria uma variável local da sequência "esperar o clique, mostrar o
resultado por 2 s, passar à próxima rodada" vira campo do objeto (`fase`,
`prazo_resultado`, `rodada`), mesmo com a máquina de estados explícita. Nos termos do estudo do Pingus, os exemplos cobrem máquinas de
estados (Dojo, pinguim), passagem de continuação (fim do minigame),
hierarquia de vida (minigame dentro da praça, cargas e puffles em pools) e
sinalização (`:pinguim.coleta`, `:puffle.fugiu` no Atmos; métodos de
observador no Lua).

### 6.4 Custo de execução e achados do capítulo 5 (27/11/2026)

**Custo medido** (`sh tests/equiv/medir_custo.sh <roteiro> 5`): tempo de
processador (user + sys), média de 5 execuções de cada versão, com o desenho
no SDL *offscreen* e o traço descartado; inclui a carga do programa e o
módulo de teste, iguais nas duas. Intel Core i5-1135G7, Lua 5.4.6.

| Roteiro | Quadros | Lua (ms/quadro) | Atmos (ms/quadro) | Atmos/Lua |
|---|---:|---:|---:|---:|
| `bean_counters_jogo` | 3876 | 0,75 a 0,84 | 1,06 a 1,09 | 1,3 a 1,4 |
| `pega_puffle_cercar` | 6250 | 0,70 a 0,76 | 1,50 a 1,70 | 2,0 a 2,4 |

Séries de 27/11 (duas) e de 28/11 (duas para o Bean Counters, uma para o Pega
Puffles, depois do `:pinguim.recuperado`). O Lua, que não mudou, variou até
12% entre as séries: é ruído da máquina, e por isso o texto dá as faixas.

Os dois ficam muito abaixo do período de 16 ms, então, com o passo fixo, o
custo maior não muda o jogo. O Pega Puffles é o minigame com mais `emit` por
passo (as duas fases dos puffles, além dos eventos do ambiente); a causa da
diferença não foi isolada.

**Achados usados no Cap. 5 (zip `alterado_25`):**

- O campo `lancador` do Bean Counters (Lua) é atribuído em três lugares
  (`init`, `ao_ser_atingido`, `lanca`) e nunca lido: quem decide o
  lançamento é o `prazo_lancamento` (e a guarda que compara a identidade do
  prazo). O nome do estado documenta, mas não controla. No Atmos, os dois
  estados do lançador são posições do laço e não podem divergir de um nome.
- A duração do atordoamento aparece em três `await 2s` no Atmos
  (`pinguim.atm`: colisões e movimento; `bean_counters.atm`: lançador), que
  precisam ficar iguais; no Lua, em dois prazos (pinguim e lançador), porque
  o movimento lê o `estado`.
- A plataforma: no Atmos, três posições em sequência (`watching :pilha.cheia`
  duas vezes, depois `emit :plataforma.cheia` e `await(false)`); no Lua, o fim
  é o `elseif` de `Plataforma:recebe`. A versão Lua anterior às classes não
  tinha esse teste (`else pilha2:add()`), e era o erro "a plataforma recebia
  cafés com as duas pilhas cheias" (`EQUIVALENCIA.md` 5.1).
- O pinguim da praça no Atmos tem três `watching` aninhados (chegada ao
  prédio, novo clique, chegada ao ponto): a prioridade entre as saídas é o
  aninhamento; no Lua, é a ordem dos testes em `Pinguim:tempo`.
- O `until(c)` do Atmos equivale a `if c { break() }` (manual, *Breaks*): o
  erro do pinguim imune foi um `until` usado como teste no laço das colisões.
- Pingus (conferido em fsantanna.github.io/pingus): razão densa 0,89 (4.135 ×
  3.697 LoC); nas 11 ações sem máquinas de estados, redução "negligible";
  despacho: 9 arquivos de 515 para 173 LoC, "mostly due to dispatching code
  removal"; sinais do Boost trocados por eventos internos, com as conexões
  desfeitas pelo aborto do corpo. O estudo não discute o alcance dos eventos
  nem o custo de execução.

## 7. Avaliação crítica do texto (27/11/2026)

Leitura do zip `TCC___Samuel_alterado_12`. O que está escrito: resumo,
introdução e as seções 2.1 a 2.4. A 2.5 e os Cap. 3 a 7 ainda são
esqueleto. Pontos em ordem de prioridade; cada um diz onde fica e como
corrigir.

### 7.1 Corrigir (erro ou falta de forma)

1. **Afirmação sem apoio na fonte (2.1, fim do 4º parágrafo).** O texto diz
   que o estudo do Pingus aponta as máquinas de estados como "o padrão de
   controle mais frequente". O estudo não diz isso: ele lista cinco padrões
   e informa que, das 16 ações do Pingus, 5 implementam ao menos uma máquina
   de estados (seção *How common are Finite State Machines?*). Trocar por
   uma frase fiel, ou cortar.
2. **Trechos sem citação.** O usuário pediu que toda afirmação tenha fonte.
   - Os dois primeiros parágrafos da 2.2 (paradigma; legibilidade,
     expressividade e custo). Candidato: Sebesta, *Conceitos de Linguagens de
     Programação*, seção 1.3 (legibilidade, facilidade de escrita,
     confiabilidade, custo), nos Downloads. Os mesmos critérios podem
     orientar a comparação no Cap. 4.
   - A 2.3.1 inteira (programa orientado a eventos, tratadores, inversão de
     controle). Candidato: Paykin, Krishnaswami e Zdancewic, *The Essence of
     Event-Driven Programming* (callbacks e laço de eventos, p. 2), também
     nos Downloads.
3. **Determinismo atribuído só à cooperação (2.3.2).** "Por isso, na
   multitarefa cooperativa a intercalação é determinística": a cooperação dá
   a atomicidade entre os pontos de cessão; o determinismo depende também de
   um escalonador determinístico. O próprio trabalho mostrou o
   contraexemplo: a Trio é cooperativa e embaralha a ordem de propósito
   (`DUVIDAS_LEITURA.md`, concorrência 1). Ajuste: "com um escalonador
   determinístico, como no exemplo de de Moura e Ierusalimschy, a
   intercalação é determinística".
4. **Faltam o Sumário e o Abstract.** O `main.tex` não tem
   `\tableofcontents`, e o PDF vai do resumo direto à introdução. A NBR 14724
   pede sumário e resumo em língua estrangeira. Conferir no modelo da UERJ
   os comandos e as listas (tabelas, listagens) que ele espera.
5. **Definição de jogo com a fonte errada (introdução, 1ª frase).**
   Ramadan e Widyani tratam do ciclo de desenvolvimento. Há nos Downloads
   Arjoranta (2019), *How to Define Games and Why We Need to*, de acesso
   aberto, que discute as definições de jogo; conferir se serve, ou usar
   Juul (2005) ou Salen e Zimmerman (2004).
6. **Pendências da `ref.bib`.** Os TODOs de DOI (163), versão do Atmos (185),
   coautores e páginas do Pingus (195) e autores do Céu (256; o *preprint*
   confirma a lista). As notas de aula de Waterloo
   (`uwaterloo_oo_languages`, 2.2.2) são fonte fraca; trocar por um livro
   (Sebesta) ou pelo artigo do Self (Ungar e Smith, 1987).

**Aplicado em 27/11 (zip `TCC___Samuel_alterado_13`), itens 1 a 4:**

- **Item 1:** a 2.1 agora diz que o Pingus inclui as máquinas de estados
  entre os cinco padrões que identifica.
- **Item 2:**
  - O 1º parágrafo da 2.2 passou a seguir a definição de Van Roy (2009),
    "approach to programming… based on a mathematical theory or a coherent
    set of principles", cada paradigma com os seus conceitos. O texto
    anterior, do próprio usuário, não tinha fonte que o sustentasse.
  - O 2º parágrafo cita Sebesta (2011), seção 1.3.
  - A 2.3.1 cita Adya et al. (seção 3.1: tratadores chamados por um
    escalonador de eventos e que rodam até o fim) e Fowler (2005), para
    "inversão de controle". O artigo de Paykin et al. ficou de fora: o PDF
    parece ser um rascunho, com o DOI incompleto.
- **Item 3:** "não há condições de corrida, e, com um escalonador que segue
  sempre a mesma ordem, a intercalação é determinística". De Moura e
  Ierusalimschy afirmam as duas coisas sem condição (seção 4.4), então a
  frase nova é mais estreita que a fonte, não contrária a ela.
- **Item 4:** o Abstract (tradução do resumo, com hifenização em inglês) e o
  Sumário (`\tableofcontents`) entram depois do resumo. As listas de
  tabelas e listagens, opcionais, não entraram.
- **`ref.bib`:** entraram `vanroy-paradigms` (TODO: conferir as páginas do
  capítulo), `sebesta` e `fowler-ioc`.

### 7.2 Argumento e estrutura

7. **A pergunta e os objetivos não aparecem.** A introdução diz
   "comparamos essas duas formas", mas não formula a pergunta nem os
   objetivos; o item está aberto no checklist (seção 5). Sugestão: "Como a
   organização em objetos com laço de atualização e a concorrência
   estruturada síncrona diferem na expressão dos comportamentos que
   atravessam vários quadros, no custo de corrigi-los e no tamanho do
   código?", seguida dos objetivos (implementar, verificar a equivalência,
   comparar por padrões e métricas).
8. **O argumento central se repete.** "Cada chamada retorna dentro do
   quadro, e o que continua fica em campos" aparece no 3º e no último
   parágrafo da 2.1, no fim da 2.2.1, na 2.3.1 e na 2.3.2 (com o Dojo de
   novo). Dizer por inteiro uma vez (na 2.3.2, onde ganha o nome de *stack
   ripping*) e, nas outras, só remeter.
9. **A 2.3 e a 2.4 se sobrepõem.** A ponte da 2.3.3 já resume Smith (a
   função retorna com a tarefa rodando; recursos e erros quebram), e a 2.4
   o apresenta de novo; o "quem retoma a corrotina decide quando ela deixa
   de existir" também aparece nas duas. Basta um corte em cada lado: tirar
   Smith da ponte da 2.3.3, ou tirar a frase das corrotinas do 1º parágrafo
   da 2.4.
10. **Falta o custo do outro lado.** O Cap. 2 mostra só os custos da versão
    Lua. Para a banca ver equilíbrio, a 2.5 pode trazer os limites da
    hipótese de sincronismo (computações longas não cabem; Céu, p. 2; Esterel
    1992, seção 1.4), e uma frase pode lembrar o risco da pilha automática
    que Adya aponta (seção 3.3: uma função que cede o controle sem que quem a
    chama saiba). O Cap. 5 já prevê os custos do Atmos (alcance dos eventos,
    escopo largo).
11. **"Orientação a objetos × concorrência estruturada" não são opostos.**
    Há linguagens com as duas coisas (Kotlin). O eixo real da comparação é
    pilha manual × automática e tempo de vida mantido à mão × pela
    estrutura. A introdução pode dizer isso numa frase, para a banca não
    levantar a objeção.
12. **Flyweight e Type Object não voltam no argumento.** Entraram na 2.2.4 a
    pedido do usuário, mas nenhuma seção os usa depois. Ligar a algo
    (dados compartilhados × estado de cada entidade) ou levá-los para o
    Cap. 4, onde descrevem a implementação.
13. **A 2.1 depende quase só de Nystrom**, um livro de prática publicado na
    *web*. Uma segunda fonte para o laço de jogo daria mais peso, por exemplo
    Gregory, *Game Engine Architecture* (a conferir).

### 7.3 Escrita

14. A 2.1 descreve o laço como "trata a entrada, atualiza, desenha" (a
    ordem de Nystrom), mas a Listagem `lst:laco` avança o tempo antes da
    entrada. Ajustar a frase ou dizer que a ordem do jogo é tempo, entrada,
    desenho (`DUVIDAS_LEITURA.md`, *Game Loop* 6).
15. A frase do Self na 2.2.3 ("…que os autores de Lua atribuem ao Self…,
    como também cita Nystrom ao apresentar o Self…: a instância procura…")
    junta três ideias e sugere que Nystrom fala de Lua. Dividir em duas.
16. "de de Moura e Ierusalimschy" (2.3.3) soa como erro; trocar por
    "apresentado por de Moura e Ierusalimschy".
17. No fim da 2.4, "As implementações… Essas implementações…" repete a
    palavra; e "as implementações" não diz quais (as bibliotecas de
    concorrência estruturada).

### 7.4 Prazo

18. **O maior risco é o tempo.** O `main.tex` marca a defesa para
    12/12/2026, daqui a 15 dias. Faltam a 2.5 e cerca de 25 páginas (Cap. 3
    a 7), entre elas o capítulo de resultados, que é a contribuição. O
    material está pronto nos `.md` (`PADROES.md`, `EQUIVALENCIA.md`,
    `ADEQUACOES_NYSTROM.md`, seção 6 desta análise). Prioridade sugerida: 2.5
    curta, depois Cap. 4 e 5, depois Cap. 3, e só então polir o Cap. 2 com os
    itens acima (os itens 1 a 4 são rápidos e valem já).

### 7.5 O que está bom

- O fio do Cap. 2 é claro: laço e *Update Method*, o custo do retorno a
  cada quadro, pilha manual × automática, corrotinas, tempo de vida,
  concorrência estruturada, sincronismo. Cada seção termina com uma ponte.
- As citações diretas foram conferidas nas fontes, com tradução indicada.
- A introdução tem um exemplo concreto (a rodada do Dojo) e antecipa os
  resultados com números.
- A equivalência por *replay* é uma contribuição metodológica forte e
  incomum em comparações de linguagens; vale destacá-la mais na introdução e
  na conclusão.
