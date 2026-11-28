# Plano do Cap. 7 (Conclusão)

Plano de 28/11/2026, a partir do alterado_31. **Aplicado no alterado_32**
com as recomendações: a pergunta e os quatro objetivos entraram na
Introdução; a conclusão ficou em texto corrido, com cerca de 1,8 página, e
com a frase de fecho; o Cap. 6 continua por escrever. Uma frase foi
corrigida em relação ao plano: o teste de sensibilidade mostrou a ordem do
passo, e não a remoção das entidades.

## Premissas

- **Nada novo.** Nenhum conceito ou referência que não esteja nos Caps. 2 a
  5. A conclusão retoma e interpreta, não apresenta.
- **Números iguais aos do Resumo e da Introdução:** 1041 × 905 linhas;
  decisões 84 × 99; controle 21 × 2; dados 29 × 30; custo de 30% a 40% e de
  2 a 2,4 vezes.
- **Não repetir a Introdução.** Responder, sem recontar o problema.
- **Tamanho:** de 1,5 a 2 páginas, em texto corrido, sem seções.
- **Mesmo estilo do resto:** cada parágrafo abre com a sua conclusão.

## Pré-requisito: a pergunta e os objetivos na Introdução

A Introdução diz que o Cap. 7 "retoma os objetivos", mas o texto não formula
nenhuma pergunta nem objetivos explícitos. A conclusão precisa de algo a que
responder. Proponho um parágrafo curto na Introdução, logo depois de "Neste
trabalho, comparamos essas duas formas…", com:

- **Pergunta** (rascunho): como a orientação a objetos com laço de
  atualização e a concorrência estruturada síncrona diferem na forma de
  expressar os comportamentos que atravessam vários quadros, segundo os
  padrões de controle de jogos e os critérios de legibilidade, facilidade de
  escrita, confiabilidade e custo?
- **Objetivos:**
  1. implementar o mesmo jogo nas duas abordagens;
  2. verificar que as duas versões são equivalentes;
  3. compará-las pelos padrões de controle e por métricas de tamanho,
     decisões e estado;
  4. discutir os limites de expressividade e o custo de execução de cada uma.

A conclusão responde à pergunta e retoma os quatro objetivos.

## Os parágrafos

| # | Abre com | Conteúdo | De onde vem |
|---|---|---|---|
| P1 | O que foi feito | Duas ou três frases: o mesmo jogo nas duas abordagens, verificadas iguais quadro a quadro por *replay* (10 roteiros, 4 sementes, mutações). Cumpre os objetivos 1 e 2 | 4.4 |
| P2 | **A resposta:** os mesmos padrões, com o estado em lugares diferentes | No Lua, o estado de cada comportamento fica em campos que os métodos testam a cada quadro; no Atmos, na posição em que a tarefa espera. Pela lente dos *statecharts*, as duas versões têm superestados, regiões ortogonais e difusão: o Lua os escreve à mão (teste antes do repasse, pares de campos, observador), o Atmos os tem como estrutura (`watching`, tarefas, `emit`), como mostram as Figuras 2 e 3 | 2.2, 4.2, 4.3, 5.1 |
| P3 | O que muda e o que não muda nos números | Tamanho próximo, 0,87, como o 0,89 do estudo do Pingus. As decisões não diminuem (84 × 99): mudam de forma, de testes para esperas e preempções. O estado de dados fica igual (29 × 30), e o de controle cai de 21 nomes para 2. Interpretação: o Atmos não economiza decisões nem dados; economiza o estado de controle e as linhas que ordenam o passo e mantêm as entidades vivas. Cumpre o objetivo 3 | 5.2, 2.8 |
| P4 | A comparação pelos critérios de Sebesta | **Legibilidade:** no Atmos, a sequência se lê de cima para baixo, mas é preciso conhecer o aborto, os filtros e o aninhamento; no Lua, reconstruí-la a partir dos campos. **Facilidade de escrita e expressividade:** os limites do tipo O no Lua e do tipo L no Atmos (Tabela 6). **Confiabilidade:** cada abordagem arrisca onde obriga a escrever, a ordem do passo e a remoção no Lua, o alcance dos eventos e o espelho do estado no Atmos. **Custo:** o Atmos gasta de 30% a 40% mais por quadro no Bean Counters e de 2 a 2,4 vezes no Pega Puffles, sempre abaixo do período; com o passo fixo, isso não muda o jogo, e o custo só apareceu pelo relógio do ambiente da distribuição. Cumpre o objetivo 4 | 2.8, 5.3, 5.4, 5.5 |
| P5 | O achado conceitual: borda e nível | O que o Atmos ganha ao guardar o estado na posição, ele perde quando outra entidade precisa consultar esse estado. Harel prevê as duas formas de dependência, a condição de estar num estado e os eventos de entrar e sair dele; o estado como posição só oferece a segunda. Remédios: o `defer` com `emit` como ação de saída e o estado publicado em `pub`, que volta a existir em dois lugares. E o limite comum: as decisões simultâneas, que as duas versões resolvem com o mesmo *Double Buffer* por fases, sem idioma próprio | 2.2, 2.7, 5.4 |
| P6 | As contribuições | (i) Duas versões equivalentes do mesmo jogo e um método de *replay* reproduzível, que o estudo do Pingus não tinha. (ii) Uma comparação por padrões e *statecharts*, com métricas que se correspondem nas duas versões: decisões contando esperas e preempções; estado por categorias equivalentes. (iii) Os achados: o estado como posição só se comunica por bordas; os limites de cada abordagem; o *Double Buffer* comum. (iv) A correção e a opção de passo fixo propostas ao `atmos.env.pico`, testadas equivalentes. O código, os testes e as métricas estão no repositório | 4.3, 4.4, 4.5, 5 |
| P7 | As limitações | Versão condensada da 5.6: um jogo pequeno e um único autor; a equivalência impõe ao Lua a ordem de reações do Atmos; métricas léxicas e correspondências nossas; nenhum leitor além do autor; a verificação vê só o que é desenhado; o custo foi medido numa máquina só; o Atmos é experimental, e os resultados valem para a versão usada | 5.6 |
| P8 | Os trabalhos futuros | (a) Um estudo com leitores ou programadores e com jogos maiores, para medir a legibilidade e o custo de modificar. (b) Uma terceira versão em Lua com corrotinas, sem concorrência estruturada, que separaria o efeito da pilha automática (Adya) do efeito do tempo de vida estruturado; já há um esboço da rodada do Dojo assim em `docs/listagens_tcc.tex`. (c) No Atmos, uma forma de consultar o estado de uma tarefa (o nível de Harel) e uma verificação de acessos conflitantes como a do Céu. (d) Incorporar a proposta ao `atmos.env.pico`. (e) Os *streams* e as *threads* do Atmos, que o jogo não usa | 2.5, 2.7, 3.1, 4.3, 5.4 |
| P9 | O fecho, numa frase | Para jogos, a escolha não é entre ter ou não máquinas de estados, mas entre guardá-las em campos, que qualquer parte consulta mas que é preciso testar e ordenar, ou em posições do código, que dispensam esses testes mas só se comunicam por eventos | síntese |

## Relação com o Cap. 6

O plano do Cap. 6 (relacionados) põe o estudo do Pingus como o trabalho mais
próximo, com o 7GUIs e o Trio. Duas consequências:
- a contribuição (i) da conclusão compara com eles;
- se o Cap. 6 tratar da programação reativa funcional, ela pode aparecer nos
  trabalhos futuros; se não tratar, fica fora, para não trazer conceito novo.

Recomendo escrever o Cap. 6 antes do Cap. 7, ou junto, para a conclusão
retomar os dois.

## Fica fora

- **O `await(t)` que não acorda no aborto:** está no repositório, mas não no
  texto. Só entra, e no Cap. 3, se o Francisco disser que é intencional.
- **SyncCharts, semântica formal e outras organizações** que o Cap. 2 não
  apresenta (por exemplo, ECS).

## Decisões para o usuário

1. **Acrescentar a pergunta e os objetivos à Introdução** (um parágrafo).
   Recomendo: hoje a conclusão não tem a que responder.
2. **Conclusão em texto corrido, sem seções**, de 1,5 a 2 páginas.
   Recomendo.
3. **Escrever o Cap. 6 antes do Cap. 7.** Recomendo.
4. **O fecho em uma frase (P9),** ou sem frase de efeito.
