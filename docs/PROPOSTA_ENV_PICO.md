# Proposta para o `atmos.env.pico`

Situação em 25/11/2026. O jogo usa um ambiente próprio na versão Atmos
(`src/atmos/ambiente.lua`), e não o `atmos.env.pico` instalado, por causa do
relógio. Este documento descreve o problema, a proposta para o ambiente
instalado (para levar ao autor do Atmos e do pico-sdl) e o teste de
equivalência feito com ela.

## 1. Resposta curta: substituição ou alternativa?

As duas coisas, para problemas diferentes:

| # | Mudança | Tipo | Por quê |
|---|---|---|---|
| [1] | O tempo emitido a cada passo passa a ser o tempo real desde o passo anterior | **substituição** (correção do comportamento atual) | O valor atual está errado em qualquer uso: conta só a espera dentro de `pico.input.event` e deixa de fora o tempo gasto no quadro. Com trabalho por quadro, o relógio do programa anda mais devagar que o real (seção 2). Ninguém depende desse desvio |
| [2] | Passo fixo, ligado com `env.passo = 'fixo'`: cada `:clock` vale o período, e o número de `:clock` vem do tempo real acumulado | **alternativa** (opcional, desligada por padrão) | O passo variável é a escolha certa para muitos programas (animações, ferramentas, exemplos), em que o relógio deve seguir o tempo real mesmo com quadros lentos. O passo fixo é a escolha certa para jogos que querem determinismo (Nystrom, *Game Loop*), mas desacelera quando o quadro passa do período. Trocar o padrão mudaria o comportamento de programas que já existem |

Com [1] e [2] no `atmos.env.pico`, o `ambiente.lua` do jogo deixa de ser
necessário: bastaria `env.fps = 60` e `env.passo = 'fixo'` (seção 4).

Um cuidado na opção [2]: não basta emitir um período por chamada de
`pico.input.event()`. Em modo *expert*, a chamada volta antes do fim do
quadro quando chega um evento, e o programa aceleraria a cada movimento do
mouse (medido: com um mouse em ritmo real, 6 s de programa em 3 s reais).
Por isso o número de `:clock` por passo vem do tempo real acumulado, com um
teto (*play catch up*, no Nystrom).

Um terceiro ponto, menor, é sobre o pico-sdl e não pede mudança, só
documentação ou uma decisão: em modo *expert*, o pico aplica um período de
quadro em **ms inteiros** (`1000 // fps`): a 60 fps, 16 ms, ou seja, 62,5
quadros por segundo. Um passo fixo de 1/60 s (16,67 ms) faria o tempo do
programa andar 4% mais rápido que o real. Por isso, na proposta e no jogo,
o passo fixo é o período que `pico.set.expert` devolve, e não `1/fps`.

## 2. O problema, medido

`tests/equiv/proposta_env/medir_tempo.lua` roda 120 quadros a 60 fps com
W ms de trabalho por quadro e compara o tempo real com o que cada forma de
relógio informa (driver *offscreen* do SDL):

| Trabalho por quadro | Real | Instalado (soma do `ms` de `pico.input.event`) | Passo fixo (120 × 16 ms) |
|---:|---:|---:|---:|
| 0 ms | 1920 ms | 1901 ms (0,99 do real) | 1920 ms (1,00) |
| 5 ms | 1925 ms | 1315 ms (0,68 do real) | 1920 ms (1,00) |
| 12 ms | 1927 ms | 469 ms (0,24 do real) | 1920 ms (1,00) |
| 25 ms | 3200 ms | 187 ms (0,06 do real) | 1920 ms (0,60) |

- **Instalado**: quanto mais trabalho no quadro, mais devagar o programa
  anda. Com 12 ms por quadro (ainda dentro do período), um segundo real vira
  um quarto de segundo de programa. No jogo, isso fazia a versão Atmos, que
  gasta mais por quadro, andar mais devagar que a versão Lua.
- **Tempo real** (correção [1]): segue o tempo real por construção (a coluna
  "Real").
- **Passo fixo** (opção [2]): segue o real enquanto o quadro cabe no período;
  com 25 ms por quadro, passa do período, e o programa desacelera (0,60) em
  vez de pular adiante.

## 3. A proposta, em código

Arquivo completo: `tests/equiv/proposta_env/atmos/env/pico/init.lua`. Em
relação ao instalado (atmos-lang dev-4), muda só isto:

```lua
local M = {
    fps = 30,
    now = 0,
    passo = 'real',     -- [2] 'real' (padrão) ou 'fixo'
    mode = { primary=true, secondary=true },
}

pico.init(true)
local periodo = pico.set.expert(true, M.fps)    -- [2] ms por quadro

local fps = M.fps           -- [2] fps aplicado ao pico (muda se M.fps mudar)
local antes = pico.get.now() -- [1] e [2]
local atraso = 0             -- [2] ms reais ainda não simulados

function M.step ()
    if M.fps ~= fps then                        -- [2]
        fps = M.fps
        periodo = pico.set.expert(true, fps)
    end

    local mcur = M.mode and M.mode.current

    local e
    if mcur == 'secondary' then
        e = pico.input.event(0)
    else
        e = pico.input.event()
        local us
        local agora = pico.get.now()
        if M.passo == 'fixo' then               -- [2]
            atraso = math.min(atraso + (agora - antes), 5 * periodo)
            antes = agora
            while atraso >= periodo do
                M.now = M.now + periodo
                emit(periodo * 1000)
                atraso = atraso - periodo
            end
        else                                    -- [1]
            emit((agora - antes) * 1000)
            antes = agora
            M.now = agora
        end
    end
    -- (o resto do passo, igual ao original)
```

No original, o trecho correspondente é:

```lua
        e,ms = pico.input.event()
        M.now = pico.get.now()
        emit(ms * 1000)
```

`fps` e `passo` podem ser mudados depois do `require`, antes do primeiro
passo; o `fps` passa a ser configurável também (hoje é fixo em 30, aplicado
no carregamento do módulo).

## 4. Teste de equivalência com a proposta

O teste roda a versão Atmos com o `atmos.env.pico` proposto no lugar do
`ambiente.lua` do jogo. A pasta `tests/equiv/proposta_env/` tem a proposta
(`atmos/env/pico/init.lua`) e um `ambiente.lua` de três linhas que só a
configura:

```lua
local env = require "atmos.env.pico"
env.fps = 60
env.passo = os.getenv("EQ_PASSO") or 'fixo'
return env
```

`EQ_AMBIENTE=<pasta>` faz o `run_atm.lua` procurar módulos primeiro nessa
pasta. Para rodar:

```bash
EQ_AMBIENTE=$PWD/tests/equiv/proposta_env sh tests/equiv/run.sh tests/equiv/roteiros/fluxo.txt
```

```bash
EQ_AMBIENTE=$PWD/tests/equiv/proposta_env EQ_PASSO=real sh tests/equiv/run.sh tests/equiv/roteiros/fluxo.txt
```

Resultados (a versão Lua é sempre o jogo, com o seu `main.lua`):

| Roteiro | Quadros | Jogo (`ambiente.lua`) | Proposta, passo fixo | Proposta, tempo real |
|---|---:|---|---|---|
| `smoke` | 40 | todos iguais | todos iguais | todos iguais |
| `person` | 80 | todos iguais | todos iguais | todos iguais |
| `centro` | 600 | todos iguais | todos iguais | todos iguais |
| `dojo` | 525 | todos iguais | todos iguais | todos iguais |
| `bean_counters` | 900 | todos iguais | todos iguais | todos iguais |
| `bean_counters_jogo` | 3876 | todos iguais | todos iguais | todos iguais |
| `bean_counters_sobrecarga` | 1908 | todos iguais | todos iguais | todos iguais |
| `pega_puffle` | 901 | todos iguais | todos iguais | todos iguais |
| `pega_puffle_cercar` | 6250 | todos iguais | todos iguais | todos iguais |
| `fluxo` | 1550 | todos iguais | todos iguais | todos iguais |

Controle negativo: com a mesma pasta, mas `env.fps = 30` (período de 33 ms
contra 16 ms do Lua), o `dojo` dá 192 quadros diferentes em 525, o que mostra
que o teste de fato carrega o ambiente proposto.

O que o teste mostra e o que não mostra:

- com a opção de passo fixo, o `atmos.env.pico` proposto substitui o
  `ambiente.lua` do jogo sem mudar nada no que o jogo desenha;
- com a correção do tempo real, o resultado também é igual, porque no teste
  o relógio virtual avança exatamente um período por quadro. O teste não
  pode mostrar o erro do ambiente instalado, que só aparece com tempo de
  processamento real: para isso serve a medição da seção 2.

## 5. Para o texto do TCC

Cabe no capítulo da linguagem Atmos (o ambiente) ou na metodologia, numa
frase: a comparação revelou que o ambiente `atmos.env.pico` media o tempo
sem o processamento do quadro, o que fazia a versão mais cara andar mais
devagar; o trabalho propõe uma correção e uma opção de passo fixo, e mostra
pelo teste de equivalência que, com elas, o jogo dispensa um ambiente
próprio. Se a proposta for incorporada, vale citar a versão do Atmos que a
contém.

## 6. Rascunho de mensagem ao autor

> Francisco, no jogo do TCC eu precisei de um ambiente próprio no lugar do
> `atmos.env.pico`, por causa do relógio. O `ms` devolvido por
> `pico.input.event()` conta só a espera, então o tempo emitido deixa de
> fora o processamento do quadro: medi que, com 12 ms de trabalho por
> quadro a 60 fps, um segundo real vira 0,24 s de programa. Proponho duas
> mudanças no `atmos.env.pico`: (1) como correção, emitir o tempo real entre
> passos (`pico.get.now`); (2) como opção, um passo fixo
> (`env.passo = 'fixo'`), igual ao período que `pico.set.expert` devolve,
> com o número de passos vindo do tempo real acumulado (um passo por chamada
> não serve: com eventos chegando, pico.input.event volta antes do fim do
> quadro, e o programa acelera).
> Também deixei o `fps` configurável depois do `require`. O código e a
> medição estão em `docs/PROPOSTA_ENV_PICO.md` no repositório do TCC; com a
> opção (2), o jogo roda com o ambiente instalado e continua equivalente à
> versão Lua quadro a quadro. Uma observação sobre o pico-sdl: em modo
> expert, o período é `1000 // fps` ms inteiros, então 60 fps vira 62,5
> quadros por segundo.
