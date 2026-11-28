# Estado compartilhado entre máquinas: borda × nível

Achado da discussão de 28/11/2026, a partir da linha "uma duração comum a
várias máquinas, repetida em cada espera" da Tabela 6 do TCC (alterado_29,
seção 5.4). O jogo não tem um caso que dê errado. O problema é conceitual e
vale para as duas versões: cada uma falha num lado diferente.

**Status:** análise nossa. Os termos "borda" e "nível" vêm do vocabulário
comum de eletrônica e de eventos (*edge-triggered* × *level-triggered*). Não
há fonte do TCC que diga isso destas duas abordagens. Antes de levar ao texto,
procurar uma fonte para os termos ou apresentar como nossa.

## 1. O caso do jogo: o pinguim tonto

O "pinguim tonto" é um estado só: depois de atingido, ele fica 2 s sem andar
nem pegar cargas, e o caminhão para de lançar. Três partes do programa
precisam saber disso.

**Lua.** O estado é um campo do pinguim, `estado`, com o seu prazo,
`prazo_tonto` (`bean_counters/pinguim.lua`: `entra_tonto`, linhas 65 a 69;
`sai_tonto`, 72 a 74). Quem depende dele:
- **as colisões:** só pegam cargas com `estado == "normal"`, porque leem o
  campo;
- **o movimento:** só anda no estado normal (linhas 130 a 134), também
  lendo o campo;
- **o lançador:** fica no minigame. Ele **não** lê o campo, e o
  `ao_ser_atingido` cria um prazo próprio de 2 s
  (`bean_counters.lua:52-56`). É uma cópia, por escolha: poderia ler
  `self.pinguim.estado`.

**Atmos.** O estado é a posição da tarefa das colisões, o `await 2s` depois do
`emit @(jogo) :pinguim.atordoado` (`bean_counters/pinguim.atm:61-62`). As
outras tarefas não podem consultar essa posição, porque não há campo para ler.
- **o movimento:** `watching :pinguim.atordoado { ... }` seguido de
  `await 2s` (`pinguim.atm`, linhas 87 a 101);
- **o lançador:** a mesma forma (`bean_counters.atm`, linhas 52 a 64).

Cada uma faz a sua própria espera de 2 s: o estado existe em **três
cópias**. Elas entram juntas, porque o evento chega a todas na mesma reação,
e saem juntas porque as durações coincidem e o tempo avança igual para todas
(o escalonador é determinístico, e esperas iniciadas na mesma reação recebem
os mesmos passos de tempo).

## 2. As formas de compartilhar o estado no Atmos

| Forma | O que fica num lugar só | O que continua copiado | Custo |
|---|---|---|---|
| a do jogo: cada tarefa espera 2 s | só a entrada (o evento) | a duração e o estado | três `await 2s` que precisam ficar iguais |
| constante `val TONTO = 2s` | o valor | o estado | nenhum; é cosmético (o Lua também repete `2 * Temporizador.S`) |
| duração no evento: `emit @(jogo) :pinguim.atordoado [dur = 2s]`, e os outros esperam `e.dur` | a entrada e a duração | o estado; o fim é deduzido, não comunicado | nenhum; é o idioma do Dojo (`:present [resul, dur]`, e a carta faz `watching(r.dur)`) |
| entrada e saída como eventos: depois do `await 2s`, o pinguim emite `:pinguim.recuperado`, e os outros esperam esse evento | a entrada, a duração e a saída: o pinguim é a única fonte da verdade | um **espelho** do estado em cada dependente (a posição "parado" entre os dois eventos) | um evento a mais; é o par `entra_tonto`/`sai_tonto` do Lua, como eventos |
| publicar como dado: `pub.tonto` | um nível que qualquer um consulta | o estado, que passa a existir na posição e no dado | volta a ser um campo, como no Lua; o jogo faz isso com `pub.vidas` (`await <... \|\| until (pinguim.pub.vidas == 0)>`) |

A forma com entrada e saída é a melhor das que guardam o estado na posição.
Ela não elimina o problema conceitual: o estado do pinguim continua sem poder
ser consultado. Ele é **anunciado**, e cada dependente mantém o seu espelho.

## 3. Borda × nível

- **Evento = borda:** marca o instante em que algo muda. No Atmos, o `emit` é
  síncrono e não fica numa fila (`ADEQUACOES_NYSTROM.md` 10.1): só recebe
  quem está esperando naquele instante.
- **Campo = nível:** diz como as coisas estão agora. No Lua, quem precisa
  saber lê quando quiser.

O estado como posição no código, a vantagem do Atmos nas máquinas de estados
(5.1), só sai da tarefa como borda.

## 4. Quando o espelho por eventos dá certo

No jogo, valem as quatro condições:

1. **Todo dependente está esperando quando o evento chega.** O movimento e o
   lançador estão sempre dentro do `watching :pinguim.atordoado` enquanto o
   pinguim está normal.
2. **Todo dependente está no alcance do evento.** Os dois estão dentro do
   minigame, para onde o pinguim dirige o aviso (`emit @(jogo)`).
3. **Todo dependente já existia quando o estado começou.** Os dois nascem
   com o minigame.
4. **A saída sempre acontece.** O pinguim não pode ser atingido de novo
   enquanto está tonto (a tarefa das colisões está parada no `await 2s`), e o
   fim vem sempre pelo tempo.

## 5. Como pode dar errado em outras máquinas compartilhadas

**No Atmos** (borda), cada condição da seção 4 pode falhar:

1. **Quem nasce depois não sabe.** Uma tarefa criada com o estado já em
   curso não recebeu a entrada e começa no estado errado. Exemplo hipotético:
   um segundo lançador criado com o pinguim já tonto.
2. **Quem está noutra posição perde o evento.** Se o dependente estiver
   esperando outra coisa quando a entrada ou a saída chega, ele não recebe.
   Exemplo hipotético: um segundo atordoamento que chega enquanto o
   movimento ainda está no `await 2s` do primeiro.
3. **Quem está fora do alcance nunca recebe.** Um dependente fora da
   subárvore do alvo do `emit`. É o caso dos prédios do jogo ao contrário:
   lá o evento chegava onde não devia; aqui deixaria de chegar onde devia.
4. **A saída pode não ser emitida.** Se a tarefa que guarda o estado for
   abortada no meio da espera, o evento de saída não sai, e quem espera por
   ele fica parado. A hierarquia de tempo de vida ajuda: dependentes na mesma
   subárvore são abortados juntos. Fora dela, garantir a saída fica a cargo
   do programador.

Remédio: publicar o estado também como dado (`pub`), para que quem chega
depois o consulte. O preço é o estado em dois lugares, na posição e no dado.

**No Lua** (nível), as falhas 1 a 3 não existem: o campo está sempre lá para
quem quiser ler. Os problemas são do outro lado:

- **Valor ainda não atualizado no passo.** Quem lê antes de quem escreve, na
  ordem do passo, vê o estado anterior. É o problema da ordem semântica
  (TCC, 4.2 e 5.4; as mutações do teste de sensibilidade).
- **Cada leitor precisa lembrar de testar.** São os "testes grosseiros" de
  Nystrom entre máquinas que interagem (TCC, 4.2), espalhados pelos métodos.
- **Cópias por escolha.** Nada impede um dependente de manter um estado
  próprio em vez de ler o campo, como o lançador do minigame faz hoje; aí
  valem os mesmos riscos de dessincronia, sem o determinismo das esperas
  para salvar.
- **O nome pode se desligar do controle.** O campo `lancador`, escrito e
  nunca lido (ANALISE_TCC.md 6.4).

## 6. Síntese

| | Lua (campo, nível) | Atmos (posição, borda) |
|---|---|---|
| quem depende do estado | lê o campo quando quiser | recebe eventos de entrada e saída e mantém um espelho |
| falha típica | ler fora de ordem; esquecer de testar | não estar esperando, estar fora do alcance, nascer depois, a saída não sair |
| remédio | escrever a ordem do passo; testar em cada leitor | eventos de entrada e saída; publicar o estado em `pub` |
| custo do remédio | testes espalhados | o estado em dois lugares (posição e dado) |

## 7. Para o texto do TCC

- **A linha da Tabela 6** ("uma duração comum a várias máquinas, repetida em
  cada espera", tipo L) seria trocada por: "um estado que outras tarefas
  precisam conhecer não pode ser consultado: chega a elas só como eventos de
  entrada e saída". Continua do tipo L.
- **5.1, parágrafo das máquinas concorrentes:** hoje fala dos três
  `await 2s`. Diria que só a entrada é compartilhada, e que a saída é
  deduzida das durações iguais.
- **5.4, parágrafo do Atmos:** trocar a frase da duração pelo limite de
  verdade, com a duração no evento e o par de eventos como remédios, e a
  publicação em `pub` como volta ao campo.
- **Um contraponto para o Lua,** se couber: o nível sempre legível evita as
  falhas de borda, ao custo da ordem e dos testes.
- **Código (opcional):** passar `dur` no evento e emitir
  `:pinguim.recuperado` deixaria o pinguim como a única fonte do estado. A
  equivalência não muda (os tempos são os mesmos), mas é preciso rodar de
  novo os roteiros do Bean Counters, e o Lua talvez tenha de mudar junto
  para manter o paralelo: o lançador leria o estado do pinguim.
