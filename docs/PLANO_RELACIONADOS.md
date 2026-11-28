# Plano do Cap. 6 (Trabalhos Relacionados)

Plano de 28/11/2026, a partir do alterado_32. **Decisões do usuário
(28/11):**
- sem a dissertação de Kiss: o 7GUIs entra só como *benchmark*, pelo site;
- sem o Doom;
- texto corrido;
- programação reativa funcional só com Nystrom (o Yampa sai);
- o usuário mandou o artigo do Kotlin.

**Aplicado no alterado_33**, com cerca de duas páginas. O que mudou em
relação ao plano:
- **P1** não diz que o Atmos "não tem artigo próprio", que o texto não
  sustenta; abre com "entre os trabalhos que encontramos".
- **P2** fala só do que este trabalho faz, sem dizer o que o estudo do Pingus
  não fez; a razão de linhas vem com "contada de outra forma", como na 5.2.
- **P4** virou dois parágrafos. O artigo do Kotlin trouxe duas coisas que o
  plano não previa: o compilador gera uma máquina de estados com campos para
  as variáveis locais (4.3.2, p. 76), a mesma divisão que a versão Lua faz à
  mão no Dojo; e os autores dizem que a relação entre orientação a objetos e
  corrotinas é complexa e está em aberto (6.3, p. 80). Por isso, a frase
  "objetos e tarefas não se excluem" ficou "convivem numa mesma linguagem,
  ainda que com questões abertas". A concorrência estruturada do Kotlin fica
  numa biblioteca e cancela por exceção (4.3.5, p. 77).
- **P7** perdeu o resumo final, que repetia os parágrafos e deixava quatro
  linhas sozinhas numa página.
- No `ref.bib`, o 7GUIs tem o autor do site (Eugen Kiss), como a ABNT pede;
  no texto, ele não aparece.

## Premissas

- **O capítulo posiciona; não ensina.** Os conceitos já estão no Cap. 2: o
  estudo do Pingus, Esterel, Céu, Harel, Smith e Nystrom. Aqui, cada
  trabalho aparece pelo que fez e pela diferença em relação a este. A
  linhagem Esterel → Céu → Atmos já está na 2.7 e não se repete; basta uma
  remissão.
- **Toda frase conferida na fonte,** como no resto do texto. As que
  dependem de leitura ainda por fazer estão marcadas abaixo.
- **Tamanho:** cerca de 2 páginas (o esqueleto previa 2), em texto corrido,
  um parágrafo por grupo de trabalhos, sem seções.
- **Afirmações de novidade com cuidado:** "entre os trabalhos que
  encontramos", e não "nenhum trabalho".

## O que já foi lido (28/11)

| Trabalho | O que a leitura confirmou | Fonte |
|---|---|---|
| **7GUIs** | *Benchmark* de sete tarefas de interface gráfica, para comparar abordagens "in terms of their notation", e não pelo consumo de recursos. Compara pelas dimensões cognitivas de notações (nível de abstração, proximidade do problema, dependências ocultas, propensão a erro, difusão, viscosidade). Tempo e concorrência só aparecem na tarefa *Timer*. Não há verificação de que as implementações se comportam igual, nem menção a jogos ou máquinas de estados | `eugenkiss.github.io/7guis/` (início, `/tasks`, `/dimensions`, `/more`) |
| **Trio** (Smith) | Implementa as *nurseries* da 2.6. É cooperativo e estruturado, mas não síncrono. O escalonador embaralha de propósito a ordem de cada lote de tarefas prontas, "to avoid assumptions about scheduling order sneaking in", invertendo o lote com 50% de chance; a ordem só fica determinística nos testes, sob o Hypothesis. O relógio é o `perf_counter` do sistema, mais um deslocamento aleatório. O Atmos segue a ordem do código, e é isso que permite o *replay* | **conferido em 28/11** no Trio 0.35.0 (31/10/2026), `src/trio/_core/_run.py`: `unrolled_run`, linhas 2816–2841; `SystemClock`, linhas 192–205 |
| **Kotlin** | Elizarov, Belyaev, Akhin e Usmanov, *Kotlin coroutines: design and implementation*, Onward! 2021, p. 68–84, DOI 10.1145/3486607.3486751. Lido inteiro (PDF mandado pelo usuário); notas em `DUVIDAS_LEITURA.md` | o artigo |
| **Corrotinas da Unity** | "A coroutine is a method that can suspend execution and resume at a later time", para espalhar tarefas por vários quadros. Para com `StopCoroutine`, quando o objeto é desativado ou quando o *script* é destruído. Desabilitar o *script* não a para | manual da Unity 6, página *Coroutines* |
| **Nystrom, *Observers Tomorrow*** | Programação de fluxo de dados, programação reativa funcional e *data binding* como tentativas de eliminar o código repetitivo dos observadores ("receber o aviso, atualizar a interface"). O *data binding* é "provavelmente lento e complexo demais" para o núcleo de uma *engine* | Nystrom, capítulo *Observer* |

## Os parágrafos

| # | Abre com | Conteúdo | Fontes |
|---|---|---|---|
| P1 | Poucos trabalhos comparam essas abordagens | O Atmos é experimental e não tem artigo próprio (Cap. 3). Os trabalhos mais próximos ficam em três grupos: a reescrita de jogos em linguagens síncronas, a comparação de paradigmas com os mesmos programas, e a concorrência estruturada em bibliotecas e linguagens. Fora deles, outras formas de organizar comportamentos de jogos | — |
| P2 | O estudo do Pingus é o mais próximo | Já apresentado na 2.8, com o método e os resultados. Aqui, a relação. **Semelhanças:** jogo real, os cinco padrões, comparação de linhas, razão próxima (0,87 × 0,89). **Diferenças deste trabalho:** (i) as duas versões têm a mesma base, porque o Atmos compila para Lua e imita a sua semântica, e por isso a comparação isola a organização, não a linguagem (3.1); (ii) a equivalência verificada quadro a quadro antes de comparar; (iii) métricas além das linhas (decisões com esperas e preempções, estado por categorias); (iv) a leitura pelos *statecharts* e o limite do estado guardado como posição, ligado ao alcance dos eventos, que o estudo não discute; (v) o custo de execução medido | `pingus-ceu` (já lido) |
| P3 | O 7GUIs compara abordagens com os mesmos programas | O mesmo princípio deste trabalho: um programa implementado em mais de uma abordagem e comparado pela notação. **Diferenças:** as tarefas são de interface, e o tempo só aparece numa delas; a comparação é analítica, pelas dimensões cognitivas, sem verificar que as implementações fazem o mesmo. Aqui: um jogo cujos comportamentos dependem do tempo, a equivalência por *replay* e métricas contadas. As dimensões cognitivas podem servir a um estudo futuro com leitores | site do 7GUIs |
| P4 | A concorrência estruturada também está em bibliotecas e linguagens de uso geral | O Trio implementa as *nurseries* de Smith, mas é assíncrono: embaralha a ordem das tarefas de propósito e mede o tempo real. O Kotlin leva a concorrência estruturada a uma linguagem orientada a objetos de grande uso, o que mostra que as duas coisas não se excluem: o eixo deste trabalho é a pilha e o tempo de vida (Tabela 1), e não objetos contra tarefas. O Atmos se distingue por ser síncrono e ter ordem determinística, o que permitiu a verificação por *replay* | código do Trio (conferido); artigo do Kotlin (lido) |
| P5 | As *engines* de jogos oferecem corrotinas | A Unity usa corrotinas para espalhar um comportamento por vários quadros, como a 2.5 descreve. O tempo de vida delas fica preso ao objeto, e não a um bloco: elas param quando o objeto é desativado ou destruído, ou à mão. É um meio-termo entre as corrotinas de Lua e a concorrência estruturada, e é o terceiro ponto que a conclusão propõe estudar (a versão Lua com corrotinas) | manual da Unity |
| P6 | Fica fora a programação reativa funcional | Nystrom aponta a programação reativa funcional e o *data binding* como sucessores do *Observer* para eliminar o código que atualiza a interface a cada aviso. Esse problema não aparece no jogo: as duas versões redesenham a cena a cada quadro a partir do estado. Por isso a comparação deixa de fora essas abordagens | Nystrom |
| P7 | O lugar deste trabalho | Entre os trabalhos encontrados, nenhum compara orientação a objetos e concorrência estruturada síncrona num mesmo jogo, com as duas versões verificadas iguais quadro a quadro. É o que este trabalho acrescenta, ao lado da leitura pelos *statecharts* e das métricas que se correspondem | síntese |

## Leituras

Tudo foi lido e conferido. O artigo do Kotlin foi lido inteiro em 28/11; as
notas estão em `DUVIDAS_LEITURA.md`. A página da Unity foi relida em 28/11
(manual da Unity 6.6, *Write and run coroutines*).

**Entradas novas no `ref.bib`:**
- `7guis` (site, com data de acesso);
- `trio` (repositório, versão 0.35.0);
- `kotlin-coroutines` (Onward! 2021, p. 68–84);
- `unity-coroutines` (manual da Unity 6, com data de acesso).
