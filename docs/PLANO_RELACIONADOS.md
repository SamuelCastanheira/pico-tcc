# Plano do Cap. 6 (Trabalhos Relacionados)

Plano de 28/11/2026, a partir do alterado_32. Ainda não foi aplicado:
espera a validação do usuário.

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
| **7GUIs** (Eugen Kiss) | *Benchmark* de sete tarefas de interface gráfica, para comparar abordagens "in terms of their notation", e não pelo consumo de recursos. Nasceu como derivado da dissertação de mestrado *Comparison of Object-Oriented and Functional Programming for GUI Development* (Leibniz Universität Hannover, grupo de Interação Humano-Computador, 2014). Compara pelas dimensões cognitivas de notações (nível de abstração, proximidade do problema, dependências ocultas, propensão a erro, difusão, viscosidade). Tempo e concorrência só aparecem na tarefa *Timer*. Não há verificação de que as implementações se comportam igual, nem menção a jogos ou máquinas de estados | `eugenkiss.github.io/7guis/` (início, `/tasks`, `/dimensions`, `/more`) |
| **Trio** (Smith) | Implementa as *nurseries* da 2.6. É cooperativo e estruturado, mas não síncrono: o escalonador inverte com 50% de chance a ordem de cada lote de tarefas prontas, de propósito, e o relógio é o tempo real, sem instante lógico. O Atmos segue a ordem do código, e é isso que permite o *replay* | código-fonte do Trio (`trio/_core/_run.py`, `unrolled_run`), lido em sessão anterior (`DUVIDAS_LEITURA.md`, concorrência 1) |
| **Kotlin** | Metadados confirmados: Elizarov, Belyaev, Akhin e Usmanov, *Kotlin coroutines: design and implementation*, Onward! 2021, p. 68–84, DOI 10.1145/3486607.3486751. O texto ainda não foi lido (a ACM bloqueia o acesso automático) | Crossref |
| **Corrotinas da Unity** | "A coroutine is a method that can suspend execution and resume at a later time", para espalhar tarefas por vários quadros. Para com `StopCoroutine`, quando o objeto é desativado ou quando o *script* é destruído. Desabilitar o *script* não a para | manual da Unity 6, página *Coroutines* |
| **Nystrom, *Observers Tomorrow*** | Programação de fluxo de dados, programação reativa funcional e *data binding* como tentativas de eliminar o código repetitivo dos observadores ("receber o aviso, atualizar a interface"). O *data binding* é "provavelmente lento e complexo demais" para o núcleo de uma *engine* | Nystrom, capítulo *Observer* |
| **Yampa Arcade** (Courtney, Nilsson e Peterson, 2003) | **Não confirmado:** a ACM e o Crossref bloquearam o acesso | — |

## Os parágrafos

| # | Abre com | Conteúdo | Fontes |
|---|---|---|---|
| P1 | Poucos trabalhos comparam essas abordagens | O Atmos é experimental e não tem artigo próprio (Cap. 3). Os trabalhos mais próximos ficam em três grupos: a reescrita de jogos em linguagens síncronas, a comparação de paradigmas com os mesmos programas, e a concorrência estruturada em bibliotecas e linguagens. Fora deles, outras formas de organizar comportamentos de jogos | — |
| P2 | O estudo do Pingus é o mais próximo | Já apresentado na 2.8, com o método e os resultados. Aqui, a relação. **Semelhanças:** jogo real, os cinco padrões, comparação de linhas, razão próxima (0,87 × 0,89). **Diferenças deste trabalho:** (i) as duas versões têm a mesma base, porque o Atmos compila para Lua e imita a sua semântica, e por isso a comparação isola a organização, não a linguagem (3.1); (ii) a equivalência verificada quadro a quadro antes de comparar; (iii) métricas além das linhas (decisões com esperas e preempções, estado por categorias); (iv) a leitura pelos *statecharts* e o limite do estado guardado como posição, ligado ao alcance dos eventos, que o estudo não discute; (v) o custo de execução medido | `pingus-ceu` (já lido) |
| P3 | O 7GUIs compara abordagens com os mesmos programas | O mesmo princípio deste trabalho, um programa implementado em mais de uma abordagem e comparado pela notação, nascido de uma dissertação que compara orientação a objetos e programação funcional na escrita de interfaces gráficas. **Diferenças:** as tarefas são de interface, e o tempo só aparece numa delas; a comparação é analítica, pelas dimensões cognitivas, sem verificar que as implementações fazem o mesmo. Aqui: um jogo cujos comportamentos dependem do tempo, a equivalência por *replay* e métricas contadas. As dimensões cognitivas podem servir a um estudo futuro com leitores | site do 7GUIs; a dissertação, **a ler** |
| P4 | A concorrência estruturada também está em bibliotecas e linguagens de uso geral | O Trio implementa as *nurseries* de Smith, mas é assíncrono: embaralha a ordem das tarefas de propósito e mede o tempo real. O Kotlin leva a concorrência estruturada a uma linguagem orientada a objetos de grande uso, o que mostra que as duas coisas não se excluem: o eixo deste trabalho é a pilha e o tempo de vida (Tabela 1), e não objetos contra tarefas. O Atmos se distingue por ser síncrono e ter ordem determinística, o que permitiu a verificação por *replay* | código do Trio; artigo do Kotlin, **a ler** |
| P5 | As *engines* de jogos oferecem corrotinas | A Unity usa corrotinas para espalhar um comportamento por vários quadros, como a 2.5 descreve. O tempo de vida delas fica preso ao objeto, e não a um bloco: elas param quando o objeto é desativado ou destruído, ou à mão. É um meio-termo entre as corrotinas de Lua e a concorrência estruturada, e é o terceiro ponto que a conclusão propõe estudar (a versão Lua com corrotinas) | manual da Unity |
| P6 | Fica fora a programação reativa funcional | Nystrom aponta a programação reativa funcional e o *data binding* como sucessores do *Observer* para eliminar o código que atualiza a interface a cada aviso. Esse problema não aparece no jogo: as duas versões redesenham a cena a cada quadro a partir do estado. Por isso a comparação deixa de fora essas abordagens. O Yampa Arcade entra aqui, como exemplo de jogo em programação reativa funcional, só se os metadados forem confirmados | Nystrom; Yampa, **a confirmar** |
| P7 | O lugar deste trabalho | Entre os trabalhos encontrados, nenhum compara orientação a objetos e concorrência estruturada síncrona num mesmo jogo, com as duas versões verificadas iguais quadro a quadro. É o que este trabalho acrescenta, ao lado da leitura pelos *statecharts* e das métricas que se correspondem | síntese |

## O que falta ler antes de escrever

1. **A dissertação de Kiss** (`eugenkiss.com/projects/thesis.pdf`): o
   resumo, o método e as conclusões, para descrevê-la sem atribuir a ela
   nada que não diga.
2. **O artigo do Kotlin**, para uma frase sobre concorrência estruturada.
   Se a ACM continuar bloqueada, usar a documentação oficial do Kotlin
   sobre *structured concurrency*, que é pública.
3. **O código atual do Trio**, para registrar a versão ou o *commit* do
   trecho citado, já que a leitura foi feita em outra sessão.
4. **Os metadados do Yampa Arcade,** por outra fonte pública (a página dos
   autores ou o DBLP). Sem isso, ele não entra.

**Entradas novas no `ref.bib`:**
- `kiss-gui` (dissertação);
- `7guis` (site);
- `trio` (repositório, com versão);
- `kotlin-coroutines` (Onward! 2021);
- `unity-coroutines` (manual, com data de acesso);
- `yampa-arcade`, se confirmado.

## Decisões para o usuário

1. **O caso do Doom em Lua,** que o esqueleto antigo deixava como opcional.
   É o trabalho de outra sessão (`lua_doom`), em que eu não mexo. Entra ou
   fica fora? Recomendo fora, a menos que você queira citá-lo como trabalho
   seu relacionado.
2. **Kotlin pelo artigo ou pela documentação,** se a ACM continuar
   bloqueada. Recomendo tentar o artigo e, se não der, usar a documentação.
3. **A programação reativa funcional:** só a frase de Nystrom, ou também o
   Yampa Arcade, se for confirmado. Recomendo só Nystrom, que já está no
   texto.
4. **Texto corrido, sem seções,** com cerca de 2 páginas. Recomendo.
