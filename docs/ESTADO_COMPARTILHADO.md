# Estado compartilhado entre máquinas: borda × nível

Achado da discussão de 28/11/2026, a partir da linha "uma duração comum a
várias máquinas, repetida em cada espera" da Tabela 6 do TCC (alterado_29,
seção 5.4). O jogo não tem um caso que dê errado. O problema é conceitual e
vale para as duas versões: cada uma falha num lado diferente.

## 0. Como a reflexão surgiu

A conversa partiu de um item fraco da tabela de limites do TCC e chegou a um
limite estrutural. Cada passo foi uma pergunta do usuário.

1. **A tabela de erros vira limites de expressividade.** A Tabela 6 do Cap. 5
   listava erros encontrados pela equivalência. O usuário notou que eram mais
   erros de programação do que limites das abordagens, e a seção virou
   "Limites de Expressividade" (alterado_28). Entre os limites do Atmos ficou
   "uma duração comum a várias máquinas, repetida em cada espera": os três
   `await 2s` do pinguim tonto (colisões, movimento e lançador).
2. **"Poderia criar uma variável global, fica mais limpo; mas não acaba com
   o fato de que há um comportamento em comum, separado."** A constante
   resolve o valor repetido, que é cosmético (o Lua também repete
   `2 * Temporizador.S`). O que sobra é o estado em três lugares.
3. **"O pinguim pode passar um evento com o tempo de espera."** Com
   `:pinguim.atordoado [dur = 2s]`, a duração fica só no pinguim, que é o
   idioma do Dojo (`:present [dur = ...]`). Mas cada dependente ainda espera
   por conta própria, e o fim é deduzido das durações iguais, não
   comunicado.
4. **"Emitir também o recuperado já é a melhor forma, mas elimina o problema
   conceitual?"** Com entrada e saída como eventos, o pinguim vira a única
   fonte do estado. Os dependentes, porém, não o consultam: mantêm um
   espelho atualizado pelos eventos. Daí a distinção borda × nível (seção 3)
   e as condições em que o espelho funciona ou falha (seções 4 e 5).
5. **"O tempo que falta numa espera não é problema do Atmos."** Ao rever a
   tabela, o usuário notou que outro item, "o tempo que falta numa espera",
   também não era limite: as duas versões mantêm um contador quando o tempo
   restante aparece na tela (o `Temporizador` do Lua, o `decorrido` do
   Atmos). No Atmos ele só fica mais explícito, porque a variável existe só
   para isso. O item saiu da tabela (alterado_30).
6. **O código passou a usar a forma 4.** Na versão Atmos, o pinguim emite
   `:pinguim.recuperado` depois dos 2 s, e o movimento e o lançador esperam
   esse evento em vez de contar o tempo (seção 1). A versão Lua ficou como
   estava: o movimento lê o campo, e o lançador mantém a cópia do prazo.

**Por que `watching` e não `toggle` nos dependentes.** O `toggle` suspende
uma tarefa sem abortá-la, e ela continua de onde parou. Para o lançador,
isso mudaria o jogo: ao voltar, ele terminaria a espera aleatória que estava
em curso, em vez de lançar uma carga na hora, como as duas versões fazem.
Com `watching ... ; await :pinguim.recuperado`, o laço é abortado e recomeça
do zero, que é o comportamento do jogo. O movimento não tem estado a
preservar, então as duas formas dariam o mesmo resultado, e ficou com
`watching` para ser igual ao lançador. O `toggle` continua sendo a forma
certa para o acesso à plataforma, em que a tarefa da entrega deve só deixar
de reagir por 250 ms.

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

**Atmos (código atual, desde o alterado_30).** O estado é a posição da tarefa
das colisões: o `await 2s` entre `emit @(jogo) :pinguim.atordoado` e
`emit @(jogo) :pinguim.recuperado` (`bean_counters/pinguim.atm`). As outras
tarefas não podem consultar essa posição, porque não há campo para ler.
- **o movimento:** `watching :pinguim.atordoado { ... }` seguido de
  `await :pinguim.recuperado`;
- **o lançador:** a mesma forma (`bean_counters.atm`).

A duração fica num lugar só, e a saída é comunicada. Cada dependente mantém
um **espelho** do estado: a posição em que espera o `:pinguim.recuperado`.

**Atmos, antes do alterado_30.** O movimento e o lançador terminavam com
`await 2s`. Cada um fazia a sua própria espera, e o estado existia em **três
cópias**. Elas entravam juntas, porque o evento chegava a todas na mesma
reação, e saíam juntas porque as durações coincidiam e o tempo avançava
igual para todas (o escalonador é determinístico, e esperas iniciadas na
mesma reação recebem os mesmos passos de tempo). A troca não mudou nada no
que o jogo desenha: os 10 roteiros continuam com todos os quadros iguais nas
quatro sementes (`EQUIVALENCIA.md`).

## 2. As formas de compartilhar o estado no Atmos

| Forma | O que fica num lugar só | O que continua copiado | Custo |
|---|---|---|---|
| a do jogo até o alterado_29: cada tarefa espera 2 s | só a entrada (o evento) | a duração e o estado | três `await 2s` que precisam ficar iguais |
| constante `val TONTO = 2s` | o valor | o estado | nenhum; é cosmético (o Lua também repete `2 * Temporizador.S`) |
| duração no evento: `emit @(jogo) :pinguim.atordoado [dur = 2s]`, e os outros esperam `e.dur` | a entrada e a duração | o estado; o fim é deduzido, não comunicado | nenhum; é o idioma do Dojo (`:present [resul, dur]`, e a carta faz `watching(r.dur)`) |
| entrada e saída como eventos (**a do jogo desde o alterado_30**): depois do `await 2s`, o pinguim emite `:pinguim.recuperado`, e os outros esperam esse evento | a entrada, a duração e a saída: o pinguim é a única fonte da verdade | um **espelho** do estado em cada dependente (a posição "parado" entre os dois eventos) | um evento a mais; é o par `entra_tonto`/`sai_tonto` do Lua, como eventos |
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

## 7. Para o texto do TCC (proposta; aplicada no alterado_30, seção 9)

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

## 8. Testes que mostram o achado

Os dois testes deixam o achado em código, não só em palavras.

`tests/emit/estado_borda.atm` (`atmos tests/emit/estado_borda.atm`): um
pinguim fica atordoado entre `:atordoado` e `:recuperado`, e publica também
um campo `pub.tonto`. Saída:

```
1. quem esperava recebe a entrada e a saída
  A: parou (recebeu atordoado)
  A: voltou (recebeu recuperado)
2. quem nasce depois não sabe
  A: parou (recebeu atordoado)
  B: nasceu com o pinguim atordoado e não sabe (espera atordoado)
  B2: consulta o dado: tonto = true
  A: voltou (recebeu recuperado)
  B: perdeu a saída também, porque ainda esperava a entrada
3. quem está noutra posição perde o evento
  ...
  C: terminou a outra coisa; agora espera recuperado
  C: ficou esperando um recuperado que já passou
4. quem está fora do alcance nunca recebe
  dentro: recebeu o aviso
  D: não recebeu o aviso dirigido à outra tarefa
5. a saída pode não ser emitida
  ...
  E: parou (recebeu atordoado)
  E: o pinguim foi abortado atordoado; o recuperado nunca sai
```

O caso 1 é o do jogo. Os casos 2 a 5 são as quatro falhas da seção 5, e o B2
mostra o remédio, o estado publicado como dado.

`tests/emit/estado_nivel.lua` (`lua5.4 tests/emit/estado_nivel.lua`): o lado
do Lua. Saída:

```
1. quem nasce depois lê o nível
  B: lê estado = tonto
2. a ordem do passo: quem lê antes de quem escreve vê o valor anterior
  antes do pinguim: lê estado = normal
  depois do pinguim: lê estado = tonto
```

Quem nasce depois sabe o estado, mas o leitor que vem antes do pinguim na
ordem do passo vê o valor anterior.

## 9. No TCC (alterado_30)

- **Tabela 6:** a linha "uma duração comum… repetida em cada espera" virou
  "um estado que outras tarefas precisam conhecer: não pode ser consultado e
  chega a elas só como avisos de entrada e de saída" (tipo L). A linha "o
  tempo que falta numa espera" saiu.
- **5.1:** o parágrafo das máquinas concorrentes descreve os dois avisos, a
  duração num lugar só e o espelho em cada dependente. Do lado do Lua, o
  lançador mantém uma cópia do prazo.
- **5.4:** o parágrafo do Atmos traz o limite (borda, e não nível), as
  condições do jogo, as quatro falhas (em nota, os dois testes), o remédio
  (`pub`, como as vidas) e o contraponto do Lua.
- **5.2:** o relógio `decorrido` aparece como o mesmo relógio do
  `Temporizador` do Lua, só que explícito.
- **Listagens 3.10 e 4.7, Seções 3.5 e 4.3, Resumo, Abstract e
  Introdução:** acompanham a mudança.


## 10. O nível por `pub` (pergunta do usuário em 30/11; alterado_36)

O usuário perguntou: dá para ter o nível no Atmos com uma tarefa em laço que
lê o `pub` das entidades de que depende? **Dá, e o jogo já faz isso duas
vezes:**
- **Puffles.** Cada puffle testa `outro.pub.fugiu` na fase da direção
  (`puffle.atm:26`), e a tela testa `p.pub.fugiu` na contagem
  (`pega_puffles.atm:91`). O puffle publica o estado das duas formas:
  `set pub.fugiu = true`, que é o nível, e `emit @2 :puffle.fugiu`, que é a
  borda (`puffle.atm:68-69`).
- **Bean Counters.** O fim espera `until (pinguim.pub.vidas == 0)`
  (`bean_counters.atm:76`).

**O preço é voltar, nesse ponto, à forma do Lua:**
- quem escreve mantém o campo de acordo com a posição;
- o estado existe em dois lugares;
- quem lê volta a testar, a cada passo ou num `until`, e precisa de uma
  referência à outra tarefa;
- a leitura segue a ordem do escalonador.

Não confirmei o que acontece com o `pub` de uma tarefa abortada; por isso o
texto não fala de `defer` para o campo.

**O achado não muda:** a estrutura não oferece o nível; para tê-lo, volta-se
a campo e teste. O texto ficou mais preciso:
- **Tabela 6:** "a posição não pode ser consultada, e o estado chega às
  outras tarefas como avisos de entrada e de saída ou como cópia num campo de
  `pub`".
- **5.4:** o remédio cita as vidas e o `fugiu`, e diz o preço. O `fugiu` é
  um dos dois nomes de controle que restam no Atmos.
- **Listagem 3.4:** mostra o teste `outro.pub.fugiu` (linha 14), e o
  `set pub.fugiu` e o `emit` (linhas 21 e 22).
- **Conclusão:** "volta a existir em dois lugares e a ser testado por quem o
  lê".
- **Introdução, Resumo, Abstract e Cap. 6:** passam a falar do "estado
  guardado na posição", que não pode ser consultado e chega às outras
  tarefas por eventos ou por uma cópia publicada.
