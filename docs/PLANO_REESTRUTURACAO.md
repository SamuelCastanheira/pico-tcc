# Plano de reestruturação do TCC

Plano de 28/11/2026, feito a partir do alterado_30. **Aplicado no
alterado_31**, com as recomendações das quatro decisões da seção 6 (a 2.8
como seção nova; os números do Pingus na 2.8; o Cap. 2 maior; a 2.4 como
seção). Diferenças em relação ao plano estão no fim, em "Como foi aplicado".

**O problema.** Muitos conceitos e referências aparecem pela primeira vez
depois da fundamentação: nos Caps. 3, 4 e 5 há cerca de 40 frases com
citação que apresentam uma ideia nova, e não só a aplicam. O leitor encontra
o conceito no meio da análise do código, e o Cap. 2 não prepara o que os
capítulos seguintes usam. Somam-se a isso as informações novas de Harel
(*statecharts*).

**O princípio.** Todo conceito com fonte nasce no Cap. 2. Os Caps. 3, 4 e 5
só o aplicam, remetendo à seção ("o superestado da Seção 2.2"). O Cap. 2
continua sem exemplos do jogo, salvo uma frase de ligação, como já era a
regra. Mover não é resumir: cada informação muda de lugar sem se perder, e as
citações já conferidas vão junto.

## 1. Inventário: o que nasce fora da fundamentação

| Conceito ou fato (fonte) | Onde aparece hoje | Para onde vai |
|---|---|---|
| Programa determinístico; o não determinismo vem do mundo externo (Nystrom) | 4.4 | 2.1 |
| Passo fixo: o jogo não se atrasa enquanto consegue atualizar em tempo real (Nystrom) | 5.5 | 2.1 |
| Objeto criado durante a atualização age no mesmo quadro (Nystrom) | 4.2 e 5.1 | 2.1 |
| Marcar e retirar depois; remover dentro do laço pula o seguinte (Nystrom) | 2.4, 4.2 e 5.4 | 2.1 (2.4 remete) |
| *Double Buffer*: operações sequenciais que parecem simultâneas (Nystrom) | 5.4 | 2.1 |
| Troca do objeto de estado depois que o método retorna (Nystrom) | 4.2 | 2.2 |
| Máquinas concorrentes: n × m, testes grosseiros (Nystrom) | 4.2 | 2.2 |
| Máquinas hierárquicas, superestado (Nystrom) | 4.2 e 5.1 | 2.2 |
| Autômato com pilha (Nystrom) | 5.1 | 2.2 |
| *Statecharts*: profundidade, ortogonalidade, difusão; histórico H e H\*; "in state" × "entered/left"; ações de saída; esperas por tempo (Harel) | novo | 2.2 |
| Herança com moderação; Nystrom prefere composição | 4.2 | 2.3 |
| *Component*: dividir a classe monolítica; custo; não aplicar sem problema (Nystrom) | 3.2, 4.2 e 4.3 | 2.4 (padrões) |
| *Observer*: síncrono; ordem entre observadores; custo de seguir a cadeia; "pesado e rígido"; preferir algo explícito (Nystrom) | 3.6, 4.2 e 5.3 | 2.4 (a parte síncrona já está lá) |
| *Command*: entrada como fluxo de comandos, reprodução, IA (Nystrom) | 4.2 e 4.4 | 2.4 |
| *Event Queue* e *Object Pool* (Nystrom) | 4.2 | 2.4 |
| Aborto forte (Berry) | 3.5 | 2.7 |
| Esterel não compartilha variáveis entre ramos paralelos (Berry e Gonthier) | 5.4 | 2.7 |
| Esterel: um processo perde o evento se não estiver atento (Harel, sobre o Esterel) | novo | 2.7 |
| Céu: ordem léxica e verificação de acessos conflitantes (TECS) | 5.4 | 2.7 |
| Custo da generalidade: Esterel em autômatos, Céu sem *hardware* nem pior caso (Esterel, TECS) | 3.1 | 2.7 (3.1 remete) |
| Os cinco padrões de controle e a definição de cada um: despacho, continuação, tempo de vida, sinalização, máquinas de estados (Pingus) | só a lista, na 4.5; definições espalhadas pela 3.2, 4.2 e 4.3 | 2.8 |
| Resultados do Pingus: razão 0,89; redução desprezível fora das máquinas; 515 → 173 linhas pelo fim do repasse; sinais do Boost trocados por eventos; "nem toda técnica reduz linhas" | 4.5, 5.1, 5.2 e 5.3 | 2.8 |
| Critérios de Sebesta: legibilidade, facilidade de escrita (com a expressividade), confiabilidade, custo; legibilidade e facilidade influenciam a confiabilidade; confiabilidade × custo de execução; a árvore binária | 2.2 (só a lista), 4.5, 5.4 e 5.5 | 2.8 |

Ficam onde estão, porque são da linguagem ou do método, e não conceitos da
fundamentação:
- **Cap. 3:** os fatos do Atmos (manual), o rastro bidimensional e o
  `await(t)`, se o Francisco responder.
- **Cap. 4:** a ordem do `pairs` (o manual de Lua já é citado no Cap. 2) e
  as definições das métricas (decisões e estado).

## 2. O novo Cap. 2

Oito seções. As cinco atuais são reorganizadas, e a 2.2.4 vira seção própria.
O tamanho estimado inclui o que entra.

| Seção | Conteúdo | Origem |
|---|---|---|
| **2.1 Jogos: laço, tempo e atualização** | Laço de jogo e dono do laço; passo variável × fixo; o passo fixo não se atrasa enquanto consegue atualizar em tempo real; programa determinístico e as fontes de não determinismo; *Update Method* e os seus cuidados (ordem; objeto criado durante a atualização; marcar e retirar depois); simultaneidade aparente com o *Double Buffer*; "pausar e retomar" como ponte para as corrotinas | atual 2.1 (laço, *Update Method*) + 4.4, 5.5, 4.2, 5.1, 2.4, 5.4 |
| **2.2 Estados e máquinas de estados** | Máquina de estados finita; *State* e o `if`; troca de estado depois do retorno; as extensões de Nystrom (concorrentes, hierárquicas, com pilha); os *statecharts* de Harel: a explosão de estados, profundidade (superestado), ortogonalidade, difusão, histórico (H e H\*), "in state" (intervalo) × "entered/left state" (instantes), ações de entrada e saída, esperas por tempo; o estado continua em campos, como ponte para os paradigmas | atual 2.1 (FSM, *State*) + 4.2, 5.1 + Harel |
| **2.3 Programação estruturada e orientada a objetos** | Estruturada; orientada a objetos; objetos em Lua; herança × composição | atual 2.2.1 a 2.2.3 + 4.2 |
| **2.4 Padrões de projeto** | O que é um padrão; *Observer* com os seus custos (síncrono, ordem, cadeia difícil de seguir, pesado e rígido, preferir o explícito); *Flyweight* e *Type Object*; *Component*; *Command*, *Event Queue* e *Object Pool*, em uma ou duas frases cada | atual 2.2.4 + 3.2, 3.6, 4.2, 4.4, 5.3 |
| **2.5 Eventos, corrotinas e a pilha** | Sem mudança | atual 2.3 |
| **2.6 Concorrência estruturada** | Sem mudança, exceto que "marcar e retirar" passa a remeter à 2.1 | atual 2.4 |
| **2.7 Programação síncrona** | Hipótese de sincronismo, difusão, paralelo, preempção (abortar ou suspender), aborto forte; Esterel proíbe compartilhar variáveis; Harel sobre o Esterel (decisões parecidas com as dos *statecharts*; quem não está atento perde o evento); limites da hipótese; Céu: ordem léxica, verificação de acessos conflitantes, custo da generalidade | atual 2.5 + 3.5, 5.4, 3.1 + Harel |
| **2.8 Padrões de controle e critérios de comparação** | O estudo do Pingus: método, os cinco padrões com a definição de cada e os resultados; os critérios de Sebesta, com a expressividade, as relações entre eles e a naturalidade (árvore binária). É o quadro de análise que os Caps. 4 e 5 usam | 4.5, 5.1 a 5.5, 3.2 + a menção atual da 2.1 e da 2.2 |

**O fio do capítulo.** O laço e o retorno a cada quadro (2.1) levam ao
estado em campos e às máquinas de estados (2.2). Os paradigmas e padrões
(2.3 e 2.4) mostram como a orientação a objetos organiza isso. Os eventos,
as corrotinas e a concorrência estruturada (2.5 e 2.6) devolvem a pilha e
amarram o tempo de vida. A programação síncrona (2.7) junta a preempção e a
difusão, que é onde Harel liga os *statecharts* ao Esterel. A 2.8 fecha com
o quadro de comparação.

**Borda e nível.** Na 2.2, os termos aparecem como nome nosso para a
distinção de Harel entre "in state" (um intervalo) e "entered/left state"
(instantes). A 2.7 traz a observação dele sobre o Esterel. Na 5.4, o achado
passa a se apoiar nessas duas passagens.

## 3. Os outros capítulos

**Cap. 1.** Muda só o parágrafo que apresenta os capítulos, com as novas
seções do Cap. 2.

**Cap. 3 (Atmos).** Continua descrevendo a linguagem.
- **3.1:** sai o parágrafo do custo da generalidade, que vai para a 2.7.
  Fica uma frase: "o Atmos fica do lado da generalidade (Seção 2.7)".
- **3.2:** o *Component* e os padrões do Pingus passam a ser remissões, sem
  redefinir.
- **3.5:** o aborto forte remete à 2.7. Entra uma frase sobre o `toggle`: é
  a suspensão, e ao religar a tarefa continua de onde parou, que é o
  histórico profundo da 2.2.
- **3.6:** o custo do *Observer* remete à 2.4. O `defer` aparece como a
  ação de saída da 2.2, numa frase.

**Cap. 4 (implementações).** Só aplicação.
- **4.2 e 4.3:** as frases que definem o superestado, as máquinas
  concorrentes, o *Observer* síncrono, os cuidados da atualização, a herança
  e os padrões não usados viram remissões curtas, mantendo o que é do jogo:
  - o Escape é a transição de superestado (2.2);
  - o pinguim é um produto ortogonal (2.2).
- **4.4:** a definição de determinismo e o *Command* remetem à 2.1 e à 2.4.
- **4.5:** deixa de apresentar os padrões e os critérios, que estão na 2.8,
  e passa a se chamar "Métricas". Diz o que se mede (linhas, decisões,
  estado) e como se conta.

**Cap. 5 (resultados).** Só resultados e discussão.
- **5.1:** sem redefinir o superestado nem o autômato com pilha. O Pingus
  aparece como comparação ("como no estudo do Pingus, Seção 2.8").
- **5.2:** os números do Pingus (0,89; a redução desprezível) são citados
  como comparação, já apresentados na 2.8.
- **5.3:** as críticas de Nystrom ao *Observer* ficam na 2.4. Aqui, só a
  aplicação ao jogo.
- **5.4:**
  - a definição de expressividade e a árvore binária ficam na 2.8;
  - o *Double Buffer*, o Esterel e o Céu ficam na 2.1 e na 2.7;
  - o limite do estado compartilhado passa a se apoiar em Harel (2.2 e 2.7);
  - o `defer` com `emit` aparece como a ação de saída;
  - o histórico do `toggle` entra numa frase, como algo que não é limite.
- **5.5:** Sebesta e o passo fixo viram remissões.

**Caps. 6 e 7.** Fora deste plano. O Cap. 6 (relacionados) vem depois, com o
Pingus como trabalho mais próximo, o 7GUIs e o Trio, e passa a ter base,
porque o Pingus já estará apresentado na 2.8.

## 3.1 Onde os *statecharts* voltam depois do Cap. 2

Os *statecharts* não ficam só na fundamentação: viram a lente que lê as
máquinas de estados das duas versões. Cada conceito de Harel volta assim:

| Conceito (Harel, Seção 2.2) | Onde volta | O que diz |
|---|---|---|
| Superestado: uma transição vale para todos os subestados (p. 235) | 4.2, 4.3, 5.1 | O Escape da praça é a transição de superestado: no Lua, um teste antes do repasse; no Atmos, o `watching` em volta do laço. O pinguim da praça tem três níveis aninhados, e a prioridade entre as saídas é a do aninhamento |
| Ortogonalidade: regiões paralelas, linha tracejada, o produto evita n × m (p. 242–243) | 4.2, 4.3, Figura 2b | O pinguim do Bean Counters é um produto ortogonal: no Lua, pares de campos; no Atmos, uma tarefa por região. A Figura 2b já separa as regiões com a linha tracejada de Harel, e a legenda passa a dizer isso |
| Difusão: um evento gerado num componente dispara transições noutro, no mesmo instante (p. 256–257) | 4.3, 5.3 | `:pinguim.atordoado` e `:pinguim.recuperado`; no Lua, o observador faz o papel |
| Espera por tempo, "2 sec in ..." (p. 253–254) | 4.3 | O `await 2s` é a espera por tempo de Harel; no Lua, o `Temporizador` |
| Ações de saída (p. 257) | 3.6, 5.4 | O `defer` é a ação de saída de um estado; com `emit`, garante a saída mesmo no aborto |
| Histórico H e H\* (p. 238) | 3.5, 5.4 | O `watching` reentra pelo estado inicial (sem histórico); o `toggle` é o H\* (continua de onde parou). Não é limite; o histórico raso não tem construção direta. No Lua, o histórico vem de graça enquanto o objeto existe |
| "in state" (intervalo) × "entered/left state" (instantes) (p. 265) e, sobre o Esterel, quem não está atento perde o evento (p. 270) | 5.4, Tabela 6 | É a base com fonte do limite do estado compartilhado: o Atmos não tem "in state", e o estado guardado como posição só pode ser anunciado. Os termos "borda" e "nível" ficam como nome nosso para essa distinção |
| Tabela-síntese (5.1) | 5.1 | A linha "Máquinas de estados" ganha a correspondência com Harel (superestado, regiões, difusão) |

**A Figura 2 vira *statecharts*** (acrescentado em 28/11, a pedido do
usuário). Fica no Cap. 4, como aplicação; a 2.2 usa os exemplos do próprio
Harel.

| Painel | Conteúdo |
|---|---|
| (a) | A rodada do Dojo, como está: máquina simples, sem hierarquia nem regiões, como contraste |
| (b), novo | A praça como superestado: "Caminhando" e "Minigame" dentro da caixa "Praça", e a seta do Escape saindo da borda, com a anotação das duas versões (teste antes do repasse no Lua; `watching` no Atmos) |
| (c) | O Bean Counters como produto ortogonal, em grade 2 × 2: estado do pinguim (normal/tonto), acesso à plataforma (livre/bloqueado), movimento (andando/parado) e lançador (lançando/parado). As transições do movimento e do lançador são `atordoado` e `recuperado`, o que mostra a difusão e o espelho do estado |

Cada estado mantém a anotação de onde fica nas duas versões; nas regiões do
movimento e do lançador, a anotação é curta (no Lua, lê o campo ou tem prazo
próprio; no Atmos, `watching` e `await :pinguim.recuperado`). A figura cresce
cerca de um terço de página, continua em TikZ sem biblioteca extra, e as
remissões dos Caps. 4 e 5 passam a apontar para os novos painéis.

O cuidado continua: os *statecharts* são um formalismo visual de
especificação, não uma linguagem. O texto diz que o código Atmos *expressa
como texto* a hierarquia, a ortogonalidade e a difusão que Harel desenha, e
marca isso como leitura nossa. Os *SyncCharts* e a semântica formal ficam
fora.

## 4. Tamanho

- **Cap. 2:** cresce umas 3 páginas. As principais parcelas são Harel (~0,7),
  as extensões de Nystrom (~0,4), os padrões (~0,6), a 2.7 (~0,4) e a 2.8
  (~1). Vai de ~12 para ~15 páginas.
- **Caps. 3 a 5:** perdem umas 2 páginas com as remissões.
- **Saldo:** +1 a +1,5 página no total, que hoje tem 50.

## 5. Ordem de execução

1. Reescrever o Cap. 2: mover os trechos, conferindo cada frase na fonte
   (Nystrom, Harel, Pingus, Sebesta, Esterel, Céu) e trocando os exemplos do
   jogo pelos das fontes.
2. Trocar as definições dos Caps. 3 a 5 por remissões, sem perder
   informação. Conferir as listagens e as linhas citadas.
3. Ajustar o Cap. 1 e os rótulos das seções (`\label`), por causa das
   referências cruzadas.
4. Compilar e conferir: referências indefinidas, páginas, faixas em branco,
   Resumo e Abstract.
5. Atualizar o esqueleto e os docs; zip, PDF e pasta do que mudou; commit.

## 6. Decisões para o usuário

1. **A 2.8 como seção nova** (Pingus e Sebesta juntos, como quadro de
   análise), em vez de espalhar o Pingus pela 2.1 e o Sebesta pela 2.3.
   Recomendo a seção nova: dá um lugar claro aos critérios, e a 4.5 vira só
   "Métricas".
2. **Os resultados do Pingus (números) na 2.8,** e não no Cap. 6.
   Recomendo a 2.8: o Cap. 5 compara com eles, e eles precisam estar antes.
   O Cap. 6 discute só a relação com este trabalho.
3. **O Cap. 2 crescer para ~15 páginas** (o esqueleto previa de 10 a 12).
4. **A 2.2.4 virar seção própria (2.4 Padrões de projeto),** porque passa a
   ter seis padrões.

## Como foi aplicado (alterado_31)

- **Cap. 2:** oito seções, como no plano. Rótulos novos: `sec:estados` (2.2)
  e `sec:quadro` (2.8). Os antigos foram mantidos, e a 2.4 continua com
  `sec:padroes`. Harel entrou em `ref.bib` como `harel-statecharts`, sem o
  número do fascículo, que o PDF não mostra.
- **Fontes:** cada frase movida foi conferida de novo:
  - Nystrom: determinismo, máquinas concorrentes (n × m e "crude if
    tests"), *Component*, *Event Queue*, *Object Pool* com coletor de lixo,
    *Double Buffer*;
  - Harel: as páginas 233, 235, 238, 242–243, 253–258, 265 e 270;
  - o estudo do Pingus: as frases que definem os cinco padrões; as 5 de 16
    ações; as variáveis de estado; os contêineres de C++ × o tempo de vida
    léxico;
  - Sebesta.
- **Esterel ter linguagem hospedeira:** também passou para a 2.7, porque
  aparecia só no Cap. 3.
- **A Figura 2 foi dividida em duas.** Com os três painéis, ocupava ~80% de
  uma página e atrasava as listagens da 4.2: a barreira de floats antes da
  4.3 deixava um terço da página em branco. Agora:
  - **Figura 2** (`fig:maquinas`): a rodada do Dojo e a praça como
    superestado;
  - **Figura 3** (`fig:regioes`): o Bean Counters como produto ortogonal,
    logo depois do parágrafo das máquinas concorrentes.
- **Teste novo:** `tests/atmos/toggle_historico.atm`, citado em nota na 3.5
  (o `toggle` continua de onde parou, como o H*).
- **Resultado:** 53 páginas, contra 50 antes. O Cap. 2 tem 11 páginas
  (3 a 13). Sem erros, sem referências indefinidas e sem faixas em branco
  no meio dos capítulos, exceto ~4 linhas na página de abertura do Cap. 3
  (as Listagens 3.1 e 3.2 não cabem nela, mesmo com `!htbp`).

