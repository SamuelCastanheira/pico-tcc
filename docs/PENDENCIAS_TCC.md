# Pendências do TCC

Guardadas a pedido do usuário em 28/11/2026, depois do alterado_34. Ainda
**não foram aplicadas**. Ao aplicar, partir do download mais recente do
Overleaf (ou do alterado_34, se não houver um mais novo).

| # | Pendência | Prioridade | Onde |
|---|---|---|---|
| 1 | Acrescentar um parágrafo que explicite o escopo da comparação | Muito alta | Introdução, perto da pergunta e dos objetivos |
| 2 | Ajustar o título para delimitar as abordagens | Alta | `main.tex` (`\tituloshow`); conferir capa, folha de rosto e Resumo |
| 3 | Trabalhos futuros: testes com programadores, um jogo maior e a possibilidade de um *port* do Doom | — | Conclusão, parágrafo dos trabalhos futuros |
| 4 | Revisar o português só dos Agradecimentos | — | `main.tex`, Agradecimentos |

## Notas

**1. Escopo da comparação.** O parágrafo deve dizer o que a comparação cobre
e o que fica fora. Hoje, o escopo aparece espalhado: o Atmos compila para Lua
e imita a sua semântica (3.1), a programação reativa funcional fica fora
(Cap. 6), e os *streams* e as *threads* do Atmos não são usados (3.1).

**2. Título.** O título atual é "Desenvolvimento de Jogos: Uma Análise
Comparativa entre Orientação a Objetos e Concorrência Estruturada". As
abordagens comparadas, na verdade, são a orientação a objetos com laço de
atualização, em Lua, e a concorrência estruturada síncrona, em Atmos. Há
alternativas comentadas no `main.tex`, antes do `\tituloshow`.

**3. Trabalhos futuros.** A conclusão já diz: "Um estudo com outros leitores
ou programadores, e com jogos maiores, mediria a legibilidade e o custo de
modificar cada versão". O pedido é tornar isso explícito:
- testes com pessoas programadoras, para avaliar a leitura na prática;
- um jogo maior;
- a possibilidade de o autor fazer um *port* do Doom.

O Doom é exceção à decisão "não fale de Doom", que valia para o Cap. 6. Ele
entra só aqui, como possibilidade futura.

**4. Agradecimentos.** O texto é do usuário, que o edita direto no Overleaf.
Cuidar só do português, sem mudar o conteúdo. Os problemas já vistos são:
- "especialmente a minha mãe" → "especialmente à minha mãe";
- "A Rebeca" → "À Rebeca";
- "os quais mutualmente nos ajudamos" → "com os quais nos ajudamos
  mutuamente".
