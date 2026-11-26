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

## Game Loop

_(nenhuma dúvida ainda)_

## Update Method

_(nenhuma dúvida ainda)_
