# Adequações aos padrões de Nystrom

Situação em 25/11/2026. Este documento registra as correções feitas no código
depois de uma leitura da versão Lua contra *Game Programming Patterns*
(Nystrom, 2014): o que mudou, de que código para que código, e por quê.

A leitura separou os desvios em três grupos:

- **A, corrigidos aqui**: dívidas pequenas, baratas de pagar. Duas delas
  (A2 e A3) favoreciam o Atmos nas métricas sem relação com a abordagem;
- **B, não corrigidos de propósito**: são o custo da abordagem e o objeto de
  estudo do TCC (seção 8);
- **C, não se aplicam**: padrões que um jogo deste tamanho não pede (seção 8).

A seção 10 reúne as anotações sobre o *Observer* no Atmos (o `emit` é
síncrono; alcance e desacoplamento; erros), com testes e sugestões de texto,
e a seção 11, as do *Prototype* (Self e Lua, com o artigo de 2007 dos autores
de Lua).

Onde a mesma dívida existia no Atmos, ela foi corrigida também, para a
comparação continuar justa. As duas versões seguem equivalentes quadro a
quadro (seção 9).

| # | Adequação | Padrão ou princípio (Nystrom) | Lua | Atmos |
|---|---|---|---|---|
| A1 | Fases explícitas no Centro | State, *Enums and Switches* | `centro.lua` | — (já é estrutural) |
| A2 | A carta aponta para o seu tipo; a regra dos elementos vira dado | Type Object | `dojo.lua`, `carta.lua` | `dojo.atm`, `carta.atm` |
| A3 | Utilitário de vetor | duplicação; simetria com `vetor.atm` | `util/vetor.lua`, `centro/pinguim.lua`, `puffle.lua` | — (já existia) |
| A4 | Unidade de tempo sem número mágico | Update Method, *Passing time* | 4 arquivos | — (já usa `1s`) |
| A5 | Um só mecanismo de remoção | Update Method, *modifying the object list* | `pega_puffles.lua`, `puffle.lua` | — (a task termina) |
| A6 | Transição de tela pelo valor devolvido | State, *Where are the state objects?*; interface consistente | `objeto.lua`, `jogo.lua`, `menu.lua`, `personalizacao.lua`, `centro.lua` | — (já é `await Menu()`) |
| A7 | Miudezas: imagem do café num lugar só; id do botão voltar | duplicação | `tipos.lua`, `pilha.lua`, `personalizacao.lua` | `tipos.atm`, `pilha.atm`, `personalizar.atm` |
| A8 | Passo de tempo fixo | Game Loop, *One small step, one giant step* | `main.lua` | `ambiente.lua` |
| A9 | Máquinas de estados explícitas (enum de estado e prazo) | State, *Enums and Switches*, *Concurrent State Machines*, *Enter and Exit Actions* | `bean_counters/pinguim.lua`, `bean_counters.lua`, `dojo/dojo.lua`, `dojo/carta.lua` | — (já é estrutural) |
| A10 | A duração do resultado do Dojo num lugar só | duplicação; regra implícita entre objetos | `dojo/dojo.lua`, `dojo/carta.lua` | `dojo.atm`, `carta.atm` |

---

## A1. Fases explícitas no Centro

**Antes** (`src/lua/screens/centro/centro.lua`): a fase do Centro estava em
dois campos que podem ser `nil`. "Na praça" era `pinguim ~= nil`; "no
minigame" era `minigame ~= nil`. Nada impedia os dois juntos, ou nenhum, e
cada método repetia o teste:

```lua
function Centro:novo_pinguim ()
    pico.set.window{title="Centro"}
    self.minigame = nil
    self.pinguim = Pinguim:new(self.jogo, self.predios)
end

function Centro:inicia_minigame (id)
    self.pinguim = nil
    self.minigame = require(MINIGAMES[id]):new()
end

function Centro:tempo (dt)
    if self.minigame then
        local moedas = self.minigame:tempo(dt)
        if moedas then self:termina_minigame(moedas) end
    else
        local id = self.pinguim:tempo(dt)
        if id then self:inicia_minigame(id) end
    end
end

function Centro:evento (e)
    for _, p in ipairs(self.predios) do
        if p:clicado(e) and self.pinguim then
            self.pinguim:escolhe_destino(p.id)
        end
    end
    if e.tag == 'key.dn' and e.key == 'Escape' then
        self.jogo:volta_menu()
        return
    end
    if self.minigame then
        local moedas = self.minigame:evento(e)
        if moedas then self:termina_minigame(moedas) end
    else
        self.pinguim:evento(e)
    end
end

-- em desenha():
    if self.minigame then
        self.minigame:desenha()
    else
        self.pinguim:desenha()
    end
```

**Depois**: um campo `fase` diz em que fase o Centro está, e um campo `atual`
guarda o objeto da fase (o pinguim ou o minigame). Os dois respondem aos
mesmos três métodos, então o Centro delega sem testar quem é; só o fim da
fase depende dela:

```lua
-- o Centro tem duas fases, e "atual" é o objeto da fase: na praça, o
-- pinguim; no minigame, o minigame. Os dois respondem a tempo, evento e
-- desenha, e devolvem um valor quando a fase acaba (o id do prédio, as
-- moedas ganhas)
function Centro:novo_pinguim ()
    pico.set.window{title="Centro"}
    self.fase = "praca"
    self.atual = Pinguim:new(self.jogo, self.predios)
end

function Centro:inicia_minigame (id)
    self.fase = "minigame"
    self.atual = require(MINIGAMES[id]):new()
end

function Centro:fim_da_fase (r)
    if self.fase == "praca" then
        self:inicia_minigame(r)
    else
        self:termina_minigame(r)
    end
end

function Centro:tempo (dt)
    local r = self.atual:tempo(dt)
    if r ~= nil then self:fim_da_fase(r) end
    return nil
end

-- devolve "MENU" com Escape, de qualquer fase
function Centro:evento (e)
    for _, p in ipairs(self.predios) do
        if self.fase == "praca" and p:clicado(e) then
            self.atual:escolhe_destino(p.id)
        end
    end
    if e.tag == 'key.dn' and e.key == 'Escape' then
        return "MENU"
    end
    local r = self.atual:evento(e)
    if r ~= nil then self:fim_da_fase(r) end
    return nil
end

-- em desenha():
    self.atual:desenha()
```

**Justificativa.** No capítulo *State*, seção *Enums and Switches*, Nystrom
troca booleanos mutuamente exclusivos por um único campo de estado, para que
as combinações inválidas deixem de ser representáveis. O `atual` é o padrão
*State* na forma mais simples: o Centro delega ao objeto da fase, como o
`Jogo` já fazia com a `tela`. Não criamos uma classe por fase: o próprio
Nystrom lembra que, às vezes, um `if` basta, e aqui só a transição depende
da fase. As condicionais do Centro caem de 16 para 12.

**Atualização (27/11/2026).** O laço que tratava o clique num prédio saiu do
`Centro:evento` e foi para o `Pinguim:evento`, que já recebe os prédios no
construtor: o `Centro` testava a fase e chamava um método que só o pinguim
tem (`escolhe_destino`, removido), o que o *State* deveria evitar. Agora o
`Centro` só trata o Escape e repassa o evento à fase corrente, como na
versão Atmos, em que a tarefa do pinguim espera o `:clicked`. As duas
versões seguem equivalentes (10 roteiros, 4 sementes).

**Atmos.** Nada muda: as fases já são a posição no código
(`loop { ... await Pinguim(...); ... await BeanCounters() ... }`).

---

## A2. A carta aponta para o seu tipo; a regra dos elementos vira dado

**Antes**: a carta copiava os campos do baralho, e a regra "gelo vence água,
água vence fogo, fogo vence gelo" estava em código no Lua, enquanto o Atmos
já a tinha numa tabela (`VENCE`). As duas versões copiavam os campos.

`src/lua/screens/minigames/dojo/dojo.lua`:

```lua
            local c = BARALHO[idx]
            mao[#mao + 1] = Carta:new(dono, rect_mao(dono, #mao), c.img, c.elem, c.poder)
```

`src/lua/screens/minigames/dojo/carta.lua`:

```lua
function Carta:init (dono, rect, img, elem, poder)
    self.dono = dono                -- "player" ou "enemy"
    self.rect = rect
    self.img = img
    self.elem = elem
    self.poder = poder
    ...

function Carta:compara (outra)
    if self.elem == outra.elem then
        if self.poder > outra.poder then return 1 end
        if self.poder < outra.poder then return -1 end
        return 0
    end
    if (self.elem == "GELO" and outra.elem == "AGUA") or
       (self.elem == "AGUA" and outra.elem == "FOGO") or
       (self.elem == "FOGO" and outra.elem == "GELO") then
        return 1
    end
    return -1
end
```

`src/atmos/screens/minigames/dojo/dojo.atm` e `carta.atm`:

```
            val c = cartas@idx
            spawn @(deck) Carta(id, pos(id, #deck), c.img, c.elem, c.power, dojo)

task Carta(id, rect, path, elem, power, dojo)
{
    set pub = [
        id = id,
        rect = rect,
        elem = elem,
        power = power
    ]

func comparaCartas(p, e) {
    ifs {
        p.pub.elem == e.pub.elem => ifs {
            p.pub.power > e.pub.power => 1
            p.pub.power < e.pub.power => -1
            else => 0
        }
        VENCE@(p.pub.elem) == e.pub.elem => 1
        else => -1
    }
}
```

**Depois**: a carta guarda uma referência à entrada do baralho (o tipo), e o
Lua ganha a mesma tabela `VENCE` do Atmos.

`dojo.lua`:

```lua
            mao[#mao + 1] = Carta:new(dono, rect_mao(dono, #mao), BARALHO[idx])
```

`carta.lua`:

```lua
-- cada elemento vence o seguinte nesta tabela
local VENCE = { GELO = "AGUA", AGUA = "FOGO", FOGO = "GELO" }

-- tipo: a entrada do baralho (elemento, poder, imagem), compartilhada
function Carta:init (dono, rect, tipo)
    self.dono = dono                -- "player" ou "enemy"
    self.rect = rect
    self.tipo = tipo
    ...

function Carta:compara (outra)
    local a, b = self.tipo, outra.tipo
    if a.elem == b.elem then
        if a.poder > b.poder then return 1 end
        if a.poder < b.poder then return -1 end
        return 0
    end
    if VENCE[a.elem] == b.elem then return 1 end
    return -1
end
```

`dojo.atm` e `carta.atm`:

```
            spawn @(deck) Carta(id, pos(id, #deck), cartas@idx, dojo)

;; tipo: a entrada do baralho (elemento, poder, imagem), compartilhada
task Carta(id, rect, tipo, dojo)
{
    set pub = [
        id = id,
        rect = rect,
        tipo = tipo
    ]
    val path = tipo.img

func comparaCartas(p, e) {
    val a = p.pub.tipo
    val b = e.pub.tipo
    ifs {
        a.elem == b.elem => ifs {
            a.power > b.power => 1
            a.power < b.power => -1
            else => 0
        }
        VENCE@(a.elem) == b.elem => 1
        else => -1
    }
}
```

**Justificativa.** *Type Object*: o que é comum a todas as cartas de um tipo
fica num objeto compartilhado, e cada carta guarda só o que é seu (dono,
posição, resultado). É a mesma forma que os tipos de carga do Bean Counters
já têm (`tipos.lua`). Com a regra como dado nas duas versões, a diferença de
condicionais no Dojo deixa de vir de uma escolha de escrita e passa a vir só
da abordagem.

**Para o texto.** A Listagem `lst:compara` da seção 2.2 mostra o
`Carta:compara` antigo; atualize-a para a versão acima.

---

## A3. Utilitário de vetor

**Antes**: o Atmos tinha `util/vetor.atm`; o Lua repetia a conta da
magnitude em quatro lugares e escrevia à mão subtrações, produtos escalares e
normalizações.

`src/lua/screens/centro/pinguim.lua`:

```lua
function Pinguim:distancia (p)
    local dx, dy = p.x - self.rect.x, p.y - self.rect.y
    return math.sqrt((dx * dx) + (dy * dy))
end

-- em evento():
    local ponto = pico.get.mouse('%')
    local dx, dy = ponto.x - self.rect.x, ponto.y - self.rect.y
    local mag = math.sqrt((dx * dx) + (dy * dy))
    if mag > 0 then
        self.vel = {x = (dx / mag) * VELOCIDADE, y = (dy / mag) * VELOCIDADE}
    else
        self.vel = {x = 0, y = 0}
    end
    if mag <= CHEGOU then

-- em direcao():
    if math.sqrt((v.x * v.x) + (v.y * v.y)) ~= 0 then
```

`src/lua/screens/minigames/pega_puffles/puffle.lua`:

```lua
local function magnitude (v)
    return math.sqrt((v.x * v.x) + (v.y * v.y))
end

-- em calcula_direcao():
            local delta = {x = outro.rect.x - self.rect.x, y = outro.rect.y - self.rect.y}
            local dist = magnitude(delta)
            if dist < VIZINHO and dist > 0 then
                d = {x = d.x - (delta.x * 0.5), y = d.y - (delta.y * 0.5)}
            end

-- em anda():
    local d = self.direcao
    local mag = magnitude(d)
    local k = VEL * (dt / 1000000)
    local passo = (mag > 0) and {x = (d.x / mag) * k, y = (d.y / mag) * k} or {x = 0, y = 0}
    ...
            local dot = (passo.x * n.x) + (passo.y * n.y)
            if dot < 0 then
                passo = {x = passo.x - (dot * n.x), y = passo.y - (dot * n.y)}
            end
```

**Depois**: `src/lua/util/vetor.lua`, com as mesmas operações e os mesmos
nomes de `util/vetor.atm` (só as usadas):

```lua
local Vetor = {}

function Vetor.magnitude (v)
    return math.sqrt((v.x * v.x) + (v.y * v.y))
end

function Vetor.normalize (v)
    local mag = Vetor.magnitude(v)
    if mag > 0 then
        return {x = v.x / mag, y = v.y / mag}
    end
    return {x = 0, y = 0}
end

function Vetor.subtract (v1, v2)
    return {x = v1.x - v2.x, y = v1.y - v2.y}
end

function Vetor.multiply (v, escalar)
    return {x = v.x * escalar, y = v.y * escalar}
end

function Vetor.dot (v1, v2)
    return (v1.x * v2.x) + (v1.y * v2.y)
end

return Vetor
```

E os usos:

```lua
-- centro/pinguim.lua
function Pinguim:distancia (p)
    return Vetor.magnitude(Vetor.subtract(p, self.rect))
end

    local ponto = pico.get.mouse('%')
    local delta = Vetor.subtract(ponto, self.rect)
    self.vel = Vetor.multiply(Vetor.normalize(delta), VELOCIDADE)
    if Vetor.magnitude(delta) <= CHEGOU then

    if Vetor.magnitude(v) ~= 0 then

-- puffle.lua
            local delta = Vetor.subtract(outro.rect, self.rect)
            local dist = Vetor.magnitude(delta)
            if dist < VIZINHO and dist > 0 then
                d = Vetor.subtract(d, Vetor.multiply(delta, 0.5))
            end

    local passo = Vetor.multiply(Vetor.normalize(self.direcao), VEL * (dt / Temporizador.S))
    ...
            local dot = Vetor.dot(passo, n)
            if dot < 0 then
                passo = Vetor.subtract(passo, Vetor.multiply(n, dot))
            end
```

(`fuga_mouse` e `desliza` também passaram a usar `subtract`, `dot` e
`multiply`.)

**Justificativa.** Duplicação, e de novo simetria: uma versão tinha a
abstração e a outra não, o que inflava as linhas e as funções do Lua por
escolha de escrita. As contas são as mesmas, operação por operação (a
multiplicação em ponto flutuante é comutativa), por isso o resultado é
idêntico bit a bit, e a equivalência confirma isso.

---

## A4. Unidade de tempo sem número mágico

**Antes**: `Temporizador.S` existia, mas quatro arquivos dividiam por
`1000000` direto:

```lua
-- bean_counters/carga.lua
    self.t = self.t + ((dt * ESCALA_TEMPO) / 1000000)
-- centro/pinguim.lua
        local s = dt / 1000000
-- bean_counters/pinguim.lua
        local x = self.rect.x + ((self.dir * VEL * fator) * (dt / 1000000))
-- pega_puffles/puffle.lua
    local k = VEL * (dt / 1000000)
```

**Depois**:

```lua
    self.t = self.t + ((dt * ESCALA_TEMPO) / Temporizador.S)
        local s = dt / Temporizador.S
        local x = self.rect.x + ((self.dir * VEL * fator) * (dt / Temporizador.S))
    local passo = Vetor.multiply(Vetor.normalize(self.direcao), VEL * (dt / Temporizador.S))
```

**Justificativa.** No *Update Method*, seção *Passing time*, o tempo do passo
é parte do contrato entre o laço e os objetos. A unidade (microssegundos,
como o relógio do Atmos) deve morar num lugar só. O Atmos já escreve `1s`.

---

## A5. Um só mecanismo de remoção

**Antes**: as cargas e as cartas morrem com `viva = false` e saem com
`lista.tira_mortos`; o Pega Puffles tinha um campo próprio (`fugiu`) e o
próprio laço de remoção:

```lua
-- puffle.lua
    self.fugiu = false
    ...
        if outro ~= self and not outro.fugiu then
    ...
    if self:fora_do_mapa() then
        self.fugiu = true
        return
    end

-- pega_puffles.lua
        if p.fugiu then self.fugiram = self.fugiram + 1 end
    end
    for i = #self.puffles, 1, -1 do
        if self.puffles[i].fugiu then table.remove(self.puffles, i) end
    end
```

**Depois**:

```lua
-- puffle.lua
    self.viva = true        -- false quando foge do mapa
    ...
        if outro ~= self and outro.viva then
    ...
    if self:fora_do_mapa() then
        self.viva = false
        return
    end

-- pega_puffles.lua
        if not p.viva then self.fugiram = self.fugiram + 1 end
    end
    lista.tira_mortos(self.puffles)
```

**Justificativa.** No *Update Method*, seção *Be careful modifying the object
list while updating*, Nystrom recomenda marcar o objeto como morto durante a
atualização e retirá-lo depois, percorrendo a lista de trás para a frente.
O jogo já fazia isso; agora faz do mesmo jeito em todo lugar.

---

## A6. Transição de tela pelo valor devolvido

**Antes**: havia dois mecanismos de transição. Os minigames e o pinguim da
praça **devolviam** um valor em `tempo`/`evento` quando terminavam; o menu, a
personalização e o Escape do Centro **chamavam** o `Jogo`, que trocava a tela
enquanto o método da tela antiga ainda executava:

```lua
-- jogo.lua
function Jogo:menu_escolheu (opcao)
    if opcao == "SAIR" then
        self.fim = true
        return
    end
    pico.push()
    if opcao == "CENTRO" then
        self.tela = Centro:new(self)
    else
        self.tela = Personalizacao:new(self)
    end
end

function Jogo:volta_menu ()
    pico.pop()
    self.tela = Menu:new(self)
end

function Jogo:tempo (dt)   self.tela:tempo(dt)   end
function Jogo:evento (e)   self.tela:evento(e)   end

-- menu.lua
function Menu:evento (e)
    for _, b in ipairs(self.botoes) do
        if b:clicado(e) then
            self.jogo:menu_escolheu(b.id)     -- troca a tela daqui de dentro
            return
        end
    end
end

-- personalizacao.lua
    if self.voltar:clicado(e) then
        self.jogo:volta_menu()
    end

-- centro.lua
    if e.tag == 'key.dn' and e.key == 'Escape' then
        self.jogo:volta_menu()
        return
    end
```

**Depois**: uma convenção só, escrita na classe base. A tela devolve a
próxima tela quando termina, e quem a hospeda faz a troca depois que o
método retorna. Chamadas ao hospedeiro ficam para avisos que não encerram a
tela (moedas, cor, placar):

```lua
-- util/objeto.lua
-- Convenção das telas: tempo e evento devolvem nil enquanto a tela continua
-- e um valor quando ela termina (a próxima tela, o prédio escolhido, as
-- moedas ganhas). Quem a hospeda (Jogo, Centro) faz a troca depois que o
-- método retorna. Avisos que não encerram a tela (moedas, cor, placar) são
-- chamadas de método no hospedeiro.

-- jogo.lua
-- troca de tela quando a tela corrente termina, devolvendo a próxima: o menu
-- devolve "CENTRO", "PERSON" ou "SAIR"; o centro e a personalização, "MENU"
function Jogo:troca_tela (proxima)
    if proxima == "SAIR" then
        self.fim = true
    elseif proxima == "MENU" then
        pico.pop()
        self.tela = Menu:new(self)
    else
        pico.push()
        if proxima == "CENTRO" then
            self.tela = Centro:new(self)
        else
            self.tela = Personalizacao:new(self)
        end
    end
end

function Jogo:tempo (dt)
    local proxima = self.tela:tempo(dt)
    if proxima ~= nil then self:troca_tela(proxima) end
end

function Jogo:evento (e)
    local proxima = self.tela:evento(e)
    if proxima ~= nil then self:troca_tela(proxima) end
end

-- menu.lua
-- devolve o id do botão clicado: a próxima tela
function Menu:evento (e)
    for _, b in ipairs(self.botoes) do
        if b:clicado(e) then
            return b.id
        end
    end
    return nil
end

-- personalizacao.lua
    if self.voltar:clicado(e) then
        return "MENU"
    end
    return nil

-- centro.lua
    if e.tag == 'key.dn' and e.key == 'Escape' then
        return "MENU"
    end
```

O ponto de entrada dos testes (`tests/equiv/entrada.lua`) perdeu os dois
métodos que imitavam o `Jogo` (`menu_escolheu`, `volta_menu`): ele já tratava
o valor devolvido.

**Justificativa.**

- **Interface consistente.** O gancho `tempo` tinha significados diferentes
  conforme a classe; agora o contrato está escrito no `Objeto` e vale para
  todas as telas.
- **O estado não é trocado de dentro dele mesmo.** No capítulo *State*, seção
  *Where are the state objects?*, Nystrom avisa para não destruir o estado
  corrente enquanto o tratador dele ainda executa: a troca deve acontecer
  depois que o tratador retorna. Em Lua o código antigo funcionava (o coletor
  de lixo não libera a tela no meio do método, e o método retornava logo),
  mas dependia disso.
- **Simetria com o Atmos.** No Atmos, a tela é uma task que termina com um
  valor (`var v = await Menu()`), e o fluxo decide a próxima. O Lua agora
  tem a mesma forma, com o laço no lugar do `await`.

---

## A7. Miudezas

**Imagem do café num lugar só.** As pilhas da plataforma repetiam o caminho
da imagem do café, que já está nos tipos de carga.

Antes:

```lua
-- bean_counters/pilha.lua
local IMG = "../../assets/imgs/bean_counters/Coffe_bag.webp"
```

```
;; bean_counters/pilha.atm
    val img = "../../assets/imgs/bean_counters/Coffe_bag.webp"
```

Depois:

```lua
-- bean_counters/tipos.lua
local CAFE = { img = BASE.."Coffe_bag.webp", cafe = true, atingido = BASE.."penguin6.webp" }

local TIPOS = {
    { img = BASE.."Anvil.webp",              cafe = false, atingido = BASE.."penguin_anvil.webp" },
    { img = BASE.."Flower_pot.webp",         cafe = false, atingido = BASE.."penguin_pot.webp" },
    CAFE,
    { img = BASE.."Fish_bean_counters.webp", cafe = false, atingido = BASE.."penguin_fish.webp" },
}
TIPOS.CAFE = CAFE           -- as pilhas da plataforma desenham sacos de café

-- bean_counters/pilha.lua
local IMG = require("screens.minigames.bean_counters.tipos").CAFE.img
```

```
;; bean_counters/tipos.atm
val cafe = [img = img("Coffe_bag"), cafe = true, atingido = img("penguin6")]
[
    [img = img("Anvil"),              cafe = false, atingido = img("penguin_anvil")],
    [img = img("Flower_pot"),         cafe = false, atingido = img("penguin_pot")],
    cafe,
    [img = img("Fish_bean_counters"), cafe = false, atingido = img("penguin_fish")],
    CAFE = cafe
]

;; bean_counters/pilha.atm
val tipos = require "screens/minigames/bean_counters/tipos"
    val img = tipos.CAFE.img
```

**Id do botão voltar.** O botão voltar da personalização tinha o id
`"PERSON"`, que é o id do botão do menu que abre a tela (resto de copiar e
colar). Passou a `"VOLTAR"` (`:VOLTAR` no Atmos). O id não era lido em
nenhum dos dois lugares, então o comportamento não muda.

---

## A8. Passo de tempo fixo

**Antes**: o tempo de cada passo era o tempo real entre dois passos, medido
com `pico.get.now()`. Variava de quadro a quadro com a carga da máquina.

`src/lua/main.lua`:

```lua
-- o tempo de cada passo é o tempo real entre os passos: o ms devolvido por
-- pico.input.event conta só a espera, sem o tempo gasto no quadro
local antes = pico.get.now()

while not jogo.fim do
    local e = pico.input.event()
    local agora = pico.get.now()
    jogo:tempo((agora - antes) * 1000)      -- microssegundos
    antes = agora
```

`src/atmos/ambiente.lua`:

```lua
local antes = pico.get.now()

function M.step ()
    local e = pico.input.event()
    local agora = pico.get.now()
    M.now = agora
    emit((agora - antes) * 1000)        -- microssegundos
    antes = agora
```

**Depois**: cada passo vale o período do quadro que o pico de fato aplica, o
valor que `pico.set.expert` devolve em ms inteiros: a 60 fps, 16 ms (62,5
quadros por segundo). Um passo de 1/60 s (16,67 ms) faria o tempo do jogo
andar 4% mais rápido que o real, porque o pico espera 16 ms por quadro (foi a
primeira versão deste item, corrigida pela medição em `PROPOSTA_ENV_PICO.md`).

O número de passos vem do tempo real acumulado (a forma *play catch up*
do capítulo): o `pico.input.event()` volta antes do fim do quadro quando
chega um evento, e contar um passo por chamada aceleraria o jogo a cada
evento. Essa foi a segunda correção deste item: na primeira versão havia um
passo por chamada, e o jogo andava mais rápido com o mouse se mexendo
(medido: com um mouse em ritmo real, 6 s de jogo em 3 s reais; com o
acúmulo, 3 s).

`src/lua/main.lua`:

```lua
-- em modo expert, o pico espera o próximo quadro; devolve o período que de
-- fato aplica, em ms inteiros (16 ms a 60 fps, ou seja, 62,5 quadros por s)
local PERIODO = pico.set.expert(true, 60)
...
local PASSO = PERIODO * 1000                -- microssegundos
local MAX_PASSOS = 5
local antes = pico.get.now()
local atraso = 0                            -- ms reais ainda não simulados

while not jogo.fim do
    local e = pico.input.event()
    local agora = pico.get.now()
    atraso = math.min(atraso + (agora - antes), MAX_PASSOS * PERIODO)
    antes = agora
    while atraso >= PERIODO do
        jogo:tempo(PASSO)
        atraso = atraso - PERIODO
    end
```

`src/atmos/ambiente.lua`:

```lua
local periodo = pico.set.expert(true, M.fps)    -- ms por quadro
local MAX_PASSOS = 5
local antes = pico.get.now()
local atraso = 0                                -- ms reais ainda não simulados

function M.step ()
    local e = pico.input.event()
    local agora = pico.get.now()
    atraso = math.min(atraso + (agora - antes), MAX_PASSOS * periodo)
    antes = agora
    while atraso >= periodo do
        M.now = M.now + periodo
        emit(periodo * 1000)            -- microssegundos
        atraso = atraso - periodo
    end
```

O ponto de entrada dos testes (`tests/equiv/entrada.lua`) usa o mesmo passo.

**Justificativa.** No capítulo *Game Loop*, seção *One small step, one giant
step*, Nystrom desaconselha o passo variável: ele torna o jogo não
determinístico e a física instável, e a maioria dos desenvolvedores de jogos
prefere o passo fixo, com o número de atualizações acompanhando o tempo
real (*Play catch up*), e com um teto de atualizações por quadro para um
quadro lento não virar uma avalanche (aqui, 5 passos). Cada passo vale
sempre o mesmo, então a lógica é a mesma em qualquer máquina; o que varia é
quantos passos cabem em cada volta do laço. No teste de equivalência, o
relógio virtual avança um período por chamada, então há sempre um passo por
quadro, e os traços não mudaram.

**Nas tasks e nas classes, nada muda.** O passo fixo muda quanto tempo cada
passo informa, não como o código o usa: `await 2s`, `loop us on :clock` e o
`Temporizador` continuam iguais.

**Por que a troca coube num lugar só (argumento para a 2.1 ou a
metodologia).** A política de tempo mudou quatro vezes (passo variável
medido errado, passo variável, passo fixo com sincronização, passo fixo
com acúmulo; ver `DUVIDAS_LEITURA.md`, *Game Loop* 5), e em todas só o laço
mudou. No Lua, o esqueleto da volta continua o mesmo, e a mudança foi só
uma linha virar um laço interno:

```lua
-- original (2bfe9be)                  -- agora (f8870a7)
local e, ms = pico.input.event()       local e = pico.input.event()
jogo:tempo(ms * 1000)                  local agora = pico.get.now()
                                       atraso = math.min(atraso + (agora - antes),
                                                         MAX_PASSOS * PERIODO)
                                       antes = agora
                                       while atraso >= PERIODO do
                                           jogo:tempo(PASSO)
                                           atraso = atraso - PERIODO
                                       end
-- daqui para baixo, igual nas duas: jogo:evento(e), clear, jogo:desenha(), present
```

Foram 4 linhas de preparação e 6 no lugar de 1. O resto do jogo não mudou:
a interface continua `jogo:tempo(dt)`, e os objetos não sabem se o `dt` é
fixo ou variável; só passaram a receber sempre o mesmo valor. No Atmos
vale o mesmo: as tarefas fazem `loop us on :clock` (ou `await 2s`) e não sabem
quanto vale cada passo; a troca ficou toda no `ambiente.lua`.

Isso é o que a divisão entre *Game Loop* e *Update Method* oferece: o laço
decide **quando e quanto** o tempo avança; cada objeto decide **o que fazer**
com um passo. No código original não era assim. Cada tela tinha uma
`update(state, event)` que lia o relógio por conta própria:

```lua
-- screens/centro/centro.lua, antes de dfa8702
function Centro.update(state, event)
    ...
    local agora = pico.get.now()
    local dt =  (agora - data.last)/1000
    data.last = agora
```

O mesmo acontecia no Bean Counters, no Dojo e no `util/timer.lua`. Com a
política de tempo espalhada por quatro arquivos, trocar o passo exigiria
mexer em todos eles, e um teste determinístico teria de controlar o relógio
de cada um. A reescrita em classes (`dfa8702`) tirou o `pico.get.now` das
telas e passou o tempo como argumento (`tempo(dt)`), e foi isso que deixou
as quatro trocas do relógio restritas ao laço.

Sugestão de texto, para a 2.1 (P2) ou para a metodologia:

> Como o laço é o único lugar que consulta o relógio, e os objetos só
> recebem a duração de cada passo, a política de tempo pôde ser trocada
> sem alterar nenhum objeto do jogo: no Lua, a mudança do passo variável
> para o passo fixo trocou uma linha do laço por seis. Na versão Atmos,
> o mesmo vale para as tarefas, que reagem a `:clock` sem saber quanto
> vale cada passo.

**Por que `tempo` e não `update`.** O nome veio da mesma reescrita
(`dfa8702`). O código original tinha `update(state, event)`, que fazia duas
coisas: avançava o tempo (lendo o relógio) e tratava a entrada. A reescrita
a dividiu em dois métodos, e cada um ganhou o nome do que recebe:
`tempo(dt)` recebe a passagem do tempo, `evento(e)` recebe a entrada, e
`desenha()` substituiu `draw`. Três razões:

1. **Espelhar o Atmos.** O ambiente emite três coisas por volta: o tempo
   (`:clock`, em microssegundos), o evento de entrada e `:draw`. Os três
   ganchos do Lua correspondem um a um (`tempo` ↔ `loop us on :clock`,
   `evento` ↔ `await :key`/`:mouse...`, `desenha` ↔ `:draw`), o que deixa a
   comparação e o teste de equivalência linha a linha.
2. **"Update" não diz qual metade.** Com a entrada separada, um `update`
   que só avança o tempo seria um nome amplo para uma coisa só.
3. **Português, como o resto do código** (`evento`, `desenha`, `Temporizador`).

O padrão é o mesmo: `tempo(dt)` é o `update(elapsed)` do Nystrom (*Update
Method*, na variante com o tempo como argumento). No texto, vale dizer isso
uma vez, na primeira menção ("o método `tempo`, que corresponde ao `update`
de Nystrom"), para o leitor que conhece o livro não estranhar o nome.

**O ambiente instalado continua sem servir.** O `atmos.env.pico` emite o `ms`
devolvido por `pico.input.event()`, que conta só a espera e deixa de fora o
processamento do quadro, e roda a 30 quadros por segundo. O `ambiente.lua`
continua necessário. A proposta em
`PROPOSTA_ENV_PICO.md` (uma correção e uma opção de passo fixo no
`atmos.env.pico`) o tornaria dispensável; o teste de equivalência com ela
está lá.

---

## A9. Máquinas de estados explícitas

**Antes**: os estados com prazo eram campos que valiam `nil` ou um
temporizador, e o estado era deduzido de "existe ou não" (a "sopa de flags"
do capítulo *State*). Exemplo, o pinguim do Bean Counters
(`bean_counters/pinguim.lua`):

```lua
    self.bloqueio = nil     -- plataforma bloqueada (250 ms)
    self.tonto = nil        -- atordoado (2 s)
...
function Pinguim:pega (carga)
    if carga:e_cafe() and self.carga < CARGA_MAXIMA then
        ...
    else
        self.img = carga.tipo.atingido      -- entrada no "tonto", aqui...
        carga:some()
        self.carga = 0
        self.vidas = self.vidas - 1
        self.rect.h = 0.15
        self.tonto = Temporizador:new(2 * Temporizador.S)
        self.observador:ao_ser_atingido()
    end
end
...
function Pinguim:tempo (dt)
    local bloqueio, tonto = self.bloqueio, self.tonto
    for _, c in ipairs(self.cargas) do
        if c.viva and not self.tonto and self:colide(c) then
            self:pega(c)
        end
    end
    if self:colide(plataforma) and not self.bloqueio and self.carga > 0 then
        self:entrega()
    end
    if bloqueio and bloqueio:tempo(dt) then
        self.bloqueio = nil
    end
    if tonto and tonto:tempo(dt) then
        self.tonto = nil                    -- ...e a saída, aqui
        self:atualiza_img()
        self.rect.h = 0.25
    elseif not self.tonto and self.dir ~= 0 then
        -- anda
    end
end
```

Os outros três casos tinham a mesma forma: no Dojo, `espera == nil`
significava "esperando o clique"; na carta, `resultado == nil` significava
"na mão"; no Bean Counters, `fim` era `nil` ou um temporizador, e o caminhão
"parado" era só o `lancamento` trocado por um prazo de 2 s.

**Depois**: cada máquina tem um enum (uma string) que nomeia o estado e um
campo para o prazo, que é o dado do estado. No pinguim, as duas máquinas são
concorrentes, e a entrada e a saída do "tonto" viraram métodos:

```lua
-- Duas máquinas de estados concorrentes (Nystrom, State):
--   estado: "normal" ou "tonto" (derrubado: 2 s sem andar nem pegar nada)
--   acesso: "livre" ou "bloqueado" (a plataforma, 250 ms depois de pegar
--           ou entregar)
    self.estado = "normal"
    self.prazo_tonto = nil
    self.acesso = "livre"
    self.prazo_bloqueio = nil
...
function Pinguim:entra_tonto (img)
    self.estado = "tonto"
    self.img = img
    self.rect.h = 0.15
    self.prazo_tonto = Temporizador:new(2 * Temporizador.S)
end

function Pinguim:sai_tonto ()
    self.estado = "normal"
    self.prazo_tonto = nil
    self:atualiza_img()
    self.rect.h = 0.25
end
...
function Pinguim:tempo (dt)
    local estado, acesso = self.estado, self.acesso
    for _, c in ipairs(self.cargas) do
        if c.viva and self.estado == "normal" and self:colide(c) then
            self:pega(c)
        end
    end
    if self:colide(self.plataforma) and self.acesso == "livre" and self.carga > 0 then
        self:entrega()
    end
    if acesso == "bloqueado" and self.prazo_bloqueio:tempo(dt) then
        self:libera_plataforma()
    end
    if estado == "tonto" then
        if self.prazo_tonto:tempo(dt) then
            self:sai_tonto()
        end
    elseif self.estado == "normal" and self.dir ~= 0 then
        self:anda(dt)
    end
end
```

Nos outros três:

```lua
-- dojo.lua: "escolhendo" (esperando o clique) ou "mostrando" (2 s)
    self.fase = "escolhendo"
    self.prazo_resultado = nil
function Dojo:evento (e)
    if self.fase ~= "escolhendo" then return nil end
...
    if self.fase == "mostrando" and self.prazo_resultado:tempo(dt) then
        self.fase = "escolhendo"

-- carta.lua: "mao" ou "jogada" (no campo de batalha, 2 s)
    self.estado = "mao"
function Carta:desenha ()
    if self.estado == "mao" then

-- bean_counters.lua: o lançador e o fim da partida
    self.lancador = "lancando"      -- ou "parado", 2 s depois de o pinguim cair
    self.prazo_lancamento = Temporizador:new(0.5 * Temporizador.S)
    self.fase = "jogando"           -- ou "acabando", 0,5 s até o placar
    self.prazo_fim = nil
```

**Justificativa.** No capítulo *State*, Nystrom troca os booleanos por um
enum (*Enums and Switches*), separa os aspectos independentes em máquinas
concorrentes (*Concurrent State Machines*: "tonto" e o acesso à plataforma)
e junta o que acontece ao entrar e ao sair de um estado (*Enter and Exit
Actions*). Um estado com dados próprios guarda esses dados ao lado (*Where Are
the State Objects?*): aqui, o prazo.

**O que não mudou, e é o ponto do TCC.** Mesmo com as máquinas explícitas,
o prazo continua num campo, as transições continuam espalhadas entre
`evento` e `tempo`, e a ordem dos passos continua importando (por isso o
`tempo` guarda os estados do início do passo). O enum melhora a leitura, mas
o estado continua fora da pilha (*stack ripping*). No Atmos, o "nome" do
estado é a própria linha do código (`await 2s`).

**Custo.** Tornar as máquinas explícitas custou linhas e campos ao Lua: o
Bean Counters foi de 288 para 312 linhas e de 32 para 37 campos; o Dojo, de
147 para 152 linhas e de 13 para 15 campos. As condicionais do Bean Counters
foram de 22 para 23 (contra 7 no Atmos).

---

## A10. A duração do resultado do Dojo num lugar só

Os 2 s em que o resultado de uma rodada fica na tela existiam em três
esperas, nas duas versões: a do Dojo, que só passa à rodada seguinte depois
deles, e a de cada carta jogada, que some ao fim deles. O número aparecia
duas vezes em cada versão, e as esperas só acabavam juntas porque os números
batiam. Mudar só um deles faria a carta sumir antes da hora ou continuar na
tela na rodada seguinte, sem erro nenhum.

Antes:

```lua
-- dojo.lua
    carta:joga(r)
    inimigo:joga(-r)
    ...
    self.prazo_resultado = Temporizador:new(2 * Temporizador.S)

-- carta.lua
function Carta:joga (resultado)
    ...
    self.prazo = Temporizador:new(2 * Temporizador.S)
```

```
;; dojo.atm
        emit @(player_card.me) :present [resul = resul]
        emit @(enemy_card) :present [resul = -resul]
        await 2s

;; carta.atm
    watching 2s {
```

Depois:

```lua
-- dojo.lua
local DURACAO_RESULTADO = 2 * Temporizador.S
    ...
    carta:joga(r, DURACAO_RESULTADO)
    inimigo:joga(-r, DURACAO_RESULTADO)
    ...
    self.prazo_resultado = Temporizador:new(DURACAO_RESULTADO)

-- carta.lua
function Carta:joga (resultado, duracao)
    ...
    self.prazo = Temporizador:new(duracao)
```

```
;; dojo.atm
val duracao_resultado = 2s
        ...
        emit @(player_card.me) :present [resul = resul, dur = duracao_resultado]
        emit @(enemy_card) :present [resul = -resul, dur = duracao_resultado]
        await(duracao_resultado)

;; carta.atm
    watching(r.dur) {
```

**Justificativa.** A carta continua cuidando do próprio tempo de vida (cada
objeto traz o que precisa para cuidar de si, como na motivação do *Update
Method*), mas a duração passa a existir num lugar só, o Dojo, e as três
esperas acabam juntas por construção. A alternativa, o Dojo remover as
cartas ao fim do seu prazo, também resolveria a duplicação, mas tiraria da
carta a responsabilidade pela própria vida; as duas formas são orientação a
objetos, e a escolhida mexe menos no desenho.

No Atmos, uma duração guardada numa variável é esperada com a forma de
valor, entre parênteses: `await(d)` e `watching(d) { ... }` (sem os
parênteses, o compilador recusa: "invalid await : unexpected expression").
Uma constante como `2s` é um número em microssegundos (2000000).

**Para o texto.** O número de esperas é o mesmo nas duas versões (três, e
eram três antes também). A diferença está no custo de cada uma: no Atmos,
cada espera é uma linha local que some quando acaba; no Lua, é um campo, um
temporizador criado num método, avançado em `tempo` e testado a cada
quadro. Não usar "o Lua tem três temporizadores" como argumento contra o
Lua: o Atmos tem as mesmas três esperas.

**Verificação.** Os 10 roteiros, cada um com quatro sementes, deram todos os
quadros iguais, sem erro. Controle negativo: com a duração mudada para 3 s
só no Lua, o roteiro `dojo` dá 189 quadros diferentes em 588.

---

## 8. O que ficou como está, e por quê

**Grupo B: o custo da abordagem, para discutir no Capítulo 5.**

- **O estado de cada comportamento continua em campos.** Depois de A9, as
  máquinas de estados são explícitas (enum e prazo), mas o estado e o prazo
  continuam em campos, testados a cada quadro: é o *stack ripping*, que o
  próprio Nystrom descreve no *Update Method* (seção *You have to store state
  to resume where you left off each frame*). Classes de estado (o padrão
  *State* completo) trocariam os testes do enum por classes, e o estado
  continuaria fora da pilha. As ações de entrada e de saída do "tonto"
  ficaram juntas (`entra_tonto`, `sai_tonto`), mas são chamadas de lugares
  diferentes (`pega` e `tempo`); no Atmos, ficam uma acima da outra,
  separadas por `await 2s`.
- **O pinguim do Bean Counters é a classe monolítica do capítulo
  *Component*** (entrada, movimento, colisão, avisos e sprite numa classe só),
  e o `Botao` junta destaque e clique. No Atmos, cada preocupação é uma task,
  e a reutilização vem de componentes compostos (`XCollidable`, `XClickable`,
  `Image_Hover`). Componentes em Lua seriam engenharia demais para este
  tamanho, como o próprio Nystrom avisa; o achado é que no Atmos a composição
  sai barata.
- **O "Observer" do Bean Counters é um observador único (delegação)**, e a
  notificação é síncrona e muda o mundo no meio da atualização:
  `ao_ser_atingido` troca o `lancamento` durante o `Pinguim:tempo`, e por
  isso o `BeanCounters:tempo` compara `lancamento == self.lancamento`.
  Nystrom alerta para observadores que alteram o estado durante a notificação.
  O lado Atmos da comparação (o `emit` também é síncrono) está na seção 10.
- **Estado global do pico-sdl.** O layer corrente é estado global, que cada
  objeto troca e restaura; os construtores mudam o título da janela e criam
  layers; a personalização só funciona entre `pico.push()` e `pico.pop()`.
  É o que o capítulo *Singleton* critica, mas vem da biblioteca e vale para
  as duas versões: entra nas ameaças à validade.

**Grupo C: não se aplicam.** Command, Event Queue, Service Locator, Object
Pool, Spatial Partition, Data Locality, Dirty Flag e Bytecode: não há
entrada remapeável, desfazer, desacoplamento no tempo, serviços a localizar
nem objetos em quantidade que justifiquem otimização (o capítulo de
introdução do livro desaconselha abstração especulativa).

## 9. Verificação e efeito nas métricas

Equivalência (`tests/equiv/run.sh`): os 10 roteiros com as sementes 2, 3 e 7
e com a semente de cada roteiro (1; 83 no `bean_counters_jogo`; 24 no
`bean_counters_sobrecarga`), 40 execuções, todos os quadros iguais, depois
de A1 a A7, de novo depois de A8 e de novo depois de A9. Com o passo fixo (A8), os três roteiros
gerados para o relógio antigo deixaram de chegar ao fim pretendido e foram
gerados de novo (`EQUIVALENCIA.md`, seção 4). A8 tira 2 linhas do
`main.lua`; o `ambiente.lua` do Atmos fica fora da contagem.

Métricas (`python3 tools/metricas.py`, que agora conta `util/vetor.lua`):

| Programa | LOC Lua antes → depois | LOC Atmos antes → depois | if Lua antes → depois |
|---|---:|---:|---:|
| fluxo de telas | 62 → 69 | 21 → 23 | 5 → 8 |
| personalização | 68 → 69 | 80 → 81 | 4 → 4 |
| praça | 169 → 161 | 142 → 144 | 16 → 12 |
| Dojo | 152 → 152 | 108 → 111 | 16 → 16 |
| Bean Counters | 284 → 312 | 262 → 268 | 22 → 23 |
| Pega Puffles | 159 → 153 | 174 → 175 | 13 → 12 |
| base e componentes | 63 → 84 | 64 → 64 | 1 → 2 |
| **total** | **991 → 1034** | **887 → 903** | |

Depois das adequações, o passo fixo com acúmulo do tempo real (A8) somou 9
linhas ao `main.lua`, e a A10, uma linha a cada versão: os totais atuais são
1044 no Lua (fluxo de telas, 78) e 904 no Atmos.

O Lua cresce 43 linhas no total: o `vetor.lua` (21 linhas), a troca de tela
explícita no `Jogo` e as máquinas de estados explícitas (A9: 29 linhas)
somam mais do que as repetições removidas. O Atmos cresce 16, quase todas da
linha que importa o caminho das imagens em cada arquivo (as imagens passaram
a ser procuradas a partir da pasta do código, para o jogo rodar de qualquer
pasta; não é uma adequação ao Nystrom). A leitura dos números não muda: o
Atmos fica cerca de 13% menor, e as condicionais caem onde há fases. A9
mostra um efeito a anotar no texto: seguir o padrão *State* deixa o Lua mais
legível, mas maior.

---

## 10. Observer no Atmos: síncrono, alcance e desacoplamento

Anotações da leitura do capítulo *Observer*, com três perguntas, o custo de
seguir uma cadeia de notificações e o tratamento de erros do Atmos. Os testes
estão em `tests/emit/` e rodam com `atmos <arquivo>` (o `erro_cadeia.lua`,
com `lua5.4`).

### 10.1 O `emit` é síncrono, e não uma fila

`tests/emit/emit_sync.atm` (resumido):

```
spawn { loop { val v = await :x ; print("B: recebeu", v.n, "e reage") ; ... } }
spawn { await :x ; print("C: recebeu e termina") }
print("main: antes do emit 1") ; emit :x [n=1] ; print("main: depois do emit 1")
```

```
main: antes do emit 1
  B: recebeu 1 e reage
  B: volta a esperar
  C: recebeu e termina
main: depois do emit 1
```

`tests/emit/emit_task.atm` repete o teste com o emissor numa task
instanciada (`spawn Main()`), com B e C como filhas, e o resultado é o
mesmo. Quem emite fica parado enquanto cada task que espera o evento roda
até o próximo `await` (ou termina); só então a linha seguinte ao `emit`
executa.

**Onde está documentado** (`github.com/atmos-lang/atmos`), sem a palavra
"síncrono":

- manual (`doc/manual.md`), *DESIGN → Event Signaling Mechanisms*: o
  percurso de um `emit` "runs to completion before proceeding to the next
  statement, just like a function call";
- manual, *DESIGN → Structured Deterministic Concurrency*: as tasks
  "execute uninterruptedly up to explicit await operations";
- guia (`doc/guide.md`), *3.1 Lexical Scheduling*, regra *cooperative*: a
  task que acorda "takes full control of the application and executes until
  it awaits or terminates". O exemplo da seção imprime `3`, faz `emit X` e
  imprime `4`, com a saída `1, a1, 2, b1, 3, a2, b2, 4`.

A documentação não diz com essas palavras que a task que emite fica
suspensa, e o exemplo do guia emite do programa principal. Os dois testes
cobrem o `emit` de dentro de uma task e o `emit @(alvo)`.

### 10.2 As três perguntas

**Não existe Observer síncrono no Atmos, porque as tasks rodam até um
`await` e os eventos vão para uma fila?** Ao contrário: é o único que existe.
Rodar até o próximo `await` é o que torna a notificação síncrona e limitada
(pela hipótese de sincronismo, a reação é instantânea do ponto de vista
lógico). Não há fila para os eventos internos; o que lembra uma fila é o
ambiente, que entrega um evento externo por passo (relógio, entrada,
`draw`), e isso é o laço de jogo, não um *Event Queue* (por isso o Event
Queue está no grupo C). Valem então, no Atmos, os riscos que Nystrom aponta
para o Observer síncrono:

- um receptor lento trava quem emite;
- os receptores mudam o mundo antes de o emissor continuar (o mesmo problema
  da guarda `lancamento == self.lancamento` no Lua);
- a ordem das notificações é definida (a ordem do código, filhas antes da
  mãe). Nystrom recomenda não depender dela; no Atmos, depender é seguro,
  mas a ordem passa a fazer parte do significado do programa, como a ordem
  das atualizações no Lua.

**O Observer em Atmos quebra o desacoplamento?** A linguagem não; o código
do jogo, em parte, por escolha.

- O `emit` amplo é mais desacoplado que o Observer do livro: quem emite não
  conhece os receptores, não há lista de observadores nem
  `addObserver`/`removeObserver`, e uma task "se inscreve" só por estar num
  `await`. Isso elimina dois problemas do capítulo: o observador esquecido
  (*lapsed listener*), porque a task que morre deixa de esperar (no
  `emit_task.atm`, o B criado em `Main` morre com ela e não recebe os eventos
  3 e 4), e a referência a um observador que já não existe.
- O acoplamento muda de lugar, de "quem recebe" para "onde na árvore": o
  `emit` padrão chega só à task que emite e às descendentes (no
  `emit_task.atm`, a irmã B não recebe o evento 3). Um bloco anônimo
  (`spawn { }`) é transparente e conta como a task nomeada que o contém: o
  seu `emit` alcança a árvore dela (no `erro_captura.atm`, o `emit` de um
  bloco anônimo no topo acorda uma task filha de outro bloco). Os dois erros reais do
  projeto vieram daí (o `:clicked` dos prédios chegando ao Dojo; os prédios
  vivos durante o minigame).
- O jogo usa o `emit` direcionado (`emit @(jogo) :pinguim.coleta`,
  `XClickable(alvo, me)`): quem emite guarda uma referência a quem recebe,
  como o `observador` único do Lua. Foi uma troca consciente: menos
  desacoplamento, em troca de não errar o alcance.

**A distinção entre Observer, eventos e mensagens não vale aqui, porque são
eventos de fato?** Vale, pelo critério do próprio Nystrom, que é o tempo: o
Observer notifica de forma síncrona e desacopla quem recebe; o *Event Queue*
desacopla também no tempo. Pelo critério, os eventos do Atmos são Observer
(síncronos, sem fila), como primitiva da linguagem e não como padrão escrito
pelo programador; no estudo do Pingus, é o padrão de sinalização.

### 10.3 Seguir a cadeia de notificações, e os erros

No capítulo *Observer*, Nystrom aponta o custo do outro lado do
desacoplamento: quando um erro atravessa uma cadeia de observadores, é
difícil seguir o fluxo. Com uma chamada direta, basta procurar o método
chamado, e o acoplamento é estático; com uma lista de observadores, só dá
para saber quem será notificado olhando quem está na lista durante a
execução, e é preciso raciocinar sobre o comportamento dinâmico ("you have to
reason about its imperative, dynamic behavior").

**No Lua do jogo**, o observador é uma chamada de método, e o traceback
comum mostra a cadeia (`tests/emit/erro_cadeia.lua`: o Emissor chama B, que
chama C, que lança o erro):

```
lua5.4: erro_cadeia.lua:6: erro em C
stack traceback:
	[C]: in function 'error'
	erro_cadeia.lua:6: in method 'ao_b'
	erro_cadeia.lua:9: in method 'ao_a'
	erro_cadeia.lua:12: in method 'avisa'
	erro_cadeia.lua:14: in main chunk
```

**No Atmos**, a mesma cadeia é feita de `emit`s entre tasks, e cada task é
uma corrotina: um traceback comum pararia na fronteira da corrotina. O Atmos
resolve isso com o **traço bidimensional** (guia, *6.1 Bidimensional Stack
Traces*): uma dimensão segue a cadeia de `emit`s entre tasks, e a outra
mostra, em cada task, onde ela foi criada (`tests/emit/erro_cadeia.atm`: o
Emissor avisa B, que avisa C, que lança o erro):

```
==> ERROR:
 |  .../atmos:34 (loop)
 |  erro_cadeia.atm:17 (emit) <- erro_cadeia.atm:22 (task) <- .../atmos:34 (task)
 |  erro_cadeia.atm:13 (emit) <- erro_cadeia.atm:21 (task) <- .../atmos:34 (task)
 v  erro_cadeia.atm:8 (throw) <- erro_cadeia.atm:20 (task) <- .../atmos:34 (task)
==> erro_em_C
```

Lido de cima para baixo: o Emissor (criado na linha 22) emite na linha 17;
B (criada na 21) acorda e emite na 13; C (criada na 20) acorda e lança o erro
na 8. É a cadeia de observadores que Nystrom diz ser difícil de seguir,
reconstruída pelo próprio runtime. O jogo já produziu um traço assim: o
erro do `periodo` nulo no `ambiente.lua`, durante a troca do passo fixo
(`run_atm.lua:27 (loop)` → `ambiente.lua:31 (throw)`).

Duas diferenças em relação ao argumento do livro:

- **Quem recebe é em parte estático.** No Atmos não há lista montada durante
  a execução: o alcance do `emit` segue a hierarquia de tasks, que é a
  estrutura léxica do código. O guia diz que essa organização "helps to
  reason about programs more statically based on the source code" (seção
  3). Continua dinâmico saber quais tasks estão vivas e esperando naquele
  instante.
- **O erro vai para quem criou a task, não para quem emitiu.** No guia
  (seção 6) e no `tests/emit/erro_captura.atm`, o erro lançado por C sobe
  pela hierarquia de criação até o `catch` da mãe de C; o emissor continua
  depois do `emit`, e o `catch` dele devolve `true`. No Lua, ao contrário, o
  erro sobe pela pilha de chamadas, ou seja, volta para quem notificou.

**Tratamento de erros no Atmos** (manual, *Exceptions*, *Defer*, *Abort*,
*Tasks*; guia, seções 3.2.1 e 6):

- `throw(valores)` e `catch padrão { bloco }`. O `catch` devolve `true` e os
  valores do bloco, ou `false` e os valores do `throw` capturado. O padrão
  casa pelo primeiro valor (com `??`, que aceita prefixos de tag, como
  `:X.Z ?? :X`); `true` captura tudo, e uma função decide.
- O `throw` aborta os blocos até o `catch` correspondente; no caminho,
  executam os `defer` (em ordem inversa) e abortam as tasks e pools presos a
  esses blocos. É o mesmo desenrolar do `abort`, que não é erro.
- Sem `catch`, o programa inteiro aborta, com o traço bidimensional.
- **Não documentado, visto em teste** (`tests/emit/erro_lua.atm`): o `catch`
  não captura erros do Lua (`error()`, ou um erro de execução como indexar
  `nil`). Eles abortam o programa, com o mesmo traço.
- A seção *Bidimensional Stack Traces* do manual ainda está como `TODO`; a
  descrição está no guia.

### 10.4 Sugestões de texto

Para o Capítulo 3 (a linguagem Atmos), ao apresentar `emit` e `await`:

```latex
No Atmos, o \texttt{emit} é síncrono: o percurso de um \texttt{emit} ``roda
até o fim antes de passar à instrução seguinte, como uma chamada de
função''~\cite{atmos-manual}. Cada task acordada executa até o próximo
\texttt{await}, e só então quem emitiu continua.
```

Para o Capítulo 5, na comparação da sinalização (ao lado do observador do
Bean Counters em Lua):

```latex
O \texttt{emit}/\texttt{await} cumpre o papel do padrão \emph{Observer}
como primitiva da linguagem: é síncrono como o Observer, e não uma fila de
eventos, que Nystrom distingue por desacoplar também no
tempo~\cite{game_program_patters}. O \texttt{emit} amplo é mais desacoplado
que o Observer, porque quem emite não conhece os receptores e não há lista de
inscritos: uma task recebe o evento enquanto o espera, e deixa de recebê-lo
quando termina. O acoplamento, porém, muda de lugar: o evento alcança apenas
a task que o emite e as suas descendentes, e os dois erros de alcance que a
comparação revelou vieram daí. Onde o alcance causou erros, o jogo passou a
usar o \texttt{emit} direcionado a uma task, e então quem emite conhece quem
recebe, como no observador único da versão Lua.
```

Para o Capítulo 5, sobre depurar a comunicação entre as partes:

```latex
Nystrom observa que o desacoplamento do \emph{Observer} tem um custo na
depuração: quando um erro atravessa uma cadeia de observadores, só a execução
mostra quem foi notificado~\cite{game_program_patters}. Na versão Lua, o
observador é uma chamada de método, e o rastro de pilha comum mostra a cadeia
inteira. Na versão Atmos, a cadeia é feita de \texttt{emit}s entre tarefas,
que são corrotinas, e um rastro comum pararia na fronteira de cada uma; o
Atmos responde com um rastro bidimensional, que segue os \texttt{emit}s entre
as tarefas e mostra, em cada uma, onde ela foi criada~\cite{atmos-manual}.
Além disso, o alcance de um evento segue a hierarquia das tarefas, que é a
estrutura do código, e não uma lista montada durante a execução. Uma
diferença permanece: o erro sobe pela hierarquia de quem criou a tarefa, e
não volta para quem emitiu o evento, como voltaria numa chamada de método.
```

Para o Capítulo 5, sobre a forma do observador (seção *Observers Today* do
capítulo): Nystrom chama o Observer clássico de pesado e rígido, porque o
observador implementa uma interface com um único `onNotify`, e quem notifica
passa a si mesmo para o observador saber a origem; ele prefere observadores
que sejam só funções. No Atmos, o observador é um ponto no código de uma task
(`await :clicked`); quando a origem importa, ela viaja no evento, como no
`XClickable` (`emit @(alvo) :clicked [me=me]`). No Lua, os avisos do Bean
Counters já são métodos com nome (`ao_coletar`, `ao_entregar`), mais perto do
estilo de referência a método que ele recomenda:

```latex
Nystrom critica o \emph{Observer} clássico por ser pesado e rígido: o
observador implementa uma interface com um único método de notificação, e
quem notifica precisa passar a si mesmo para o observador saber a origem; ele
prefere observadores que sejam apenas funções~\cite{game_program_patters}. No
Atmos, o observador não é classe nem função, mas um ponto no código de uma
tarefa (\texttt{await :clicked}): não há interface nem registro, e quando a
origem importa, ela viaja no próprio evento
(\texttt{emit @(alvo) :clicked [me=me]}).
```

A seção *Observers Tomorrow* (programação reativa funcional, *data binding*)
não serve como vantagem do Atmos: o tédio que ela descreve (ser avisado e
atualizar a interface à mão) não aparece no jogo em nenhuma das versões,
porque as duas redesenham a cena a cada quadro a partir do estado (`desenha()`
no Lua, `loop on :draw` no Atmos). Isso vem do pico-sdl e do laço de jogo. O
Atmos tem *streams* funcionais como mecanismo complementar (guia, 7.1), que o
jogo não usa, e o `sc.html` compara a concorrência estruturada com FRP; cabe
uma frase nos trabalhos relacionados ou nas limitações:

```latex
A programação reativa funcional e o \emph{data binding}, que Nystrom aponta
como sucessores do \emph{Observer}, ficam fora do escopo: no jogo, as duas
versões redesenham a cena a cada quadro a partir do estado, e o problema que
essas técnicas atacam não aparece.
```

Para a citação `atmos-manual`, registre no `.bib` a data de acesso e a versão
do Atmos (o projeto usa o runtime `atmos dev-3` e a CLI `atmos v0.8`), porque o
manual de uma linguagem experimental muda.

---

## 11. Prototype: Self e Lua

Anotações da leitura do capítulo *Prototype*, que apresenta o Self como uma
orientação a objetos sem classes. O capítulo não cita Lua; a comparação é
nossa, conferida no artigo dos autores de Lua sobre a história da linguagem:
IERUSALIMSCHY, R.; DE FIGUEIREDO, L. H.; CELES, W. *The Evolution of Lua*.
HOPL III, ACM, 2007 (seções 6.7 e 6.8, p. 15–17 do PDF de lua.org).

### 11.1 O que Lua tem em comum com o Self

| O que Nystrom destaca no Self | Em Lua | No código do jogo |
|---|---|---|
| Não há classes, só objetos | não há classes nativas; objetos são tabelas | `Objeto`, `Botao` e `Predio` são tabelas comuns, como as instâncias |
| Slots: campo e método são a mesma coisa | um método é um campo que guarda uma função | `Botao.desenha` é um campo da tabela `Botao` |
| Delegação: o que o objeto não tem, procura no pai | `__index` da metatabela, em cadeia | instância → `Predio` → `Botao` → `Objeto` |
| Qualquer objeto pode ser pai de outro | qualquer tabela pode ser o `__index` de outra | a "classe" `Botao` é a tabela a que as instâncias delegam |
| Quem usa protótipos acaba reconstruindo classes (ele diz isso do JavaScript) | o costume em Lua é montar classes por cima | o `Objeto` com `extend`, `new` e `init` |
| Protótipos para modelar dados (um dado herda de outro o que não define) | `setmetatable(dado, {__index = base})` | `tipos` e `BARALHO` não usam: são planos, e não precisam |

### 11.2 Diferenças

| Self | Lua |
|---|---|
| a delegação é um slot do próprio objeto (o slot pai), e pode haver vários pais | a delegação fica na metatabela, separada dos campos; o `__index` é uma tabela, ou uma função (que permite vários pais ou uma busca calculada) |
| objetos novos nascem por clonagem de um protótipo | não há clonagem pronta; o costume é `setmetatable({}, Classe)`, um objeto vazio que delega (o `Objeto:new` faz isso e chama `init`, no estilo de classes) |
| tudo é mensagem, até ler um campo | o acesso a campo é direto; só operadores e chaves ausentes passam por metamétodos |
| `self` implícito | `self` explícito, escondido pelo açúcar `obj:metodo()` |
| puramente orientada a objetos (até números são objetos) | multiparadigma: a tabela é uma estrutura genérica, e OO é um costume sobre ela |

### 11.3 O que o artigo de 2007 confirma (seção 6.8, *Extensible semantics*)

- **A delegação vem do Self** (p. 16): "The simplest kind of inheritance is
  inheritance by delegation, which was introduced by Self". O artigo mostra a
  delegação no Lua 2.1, por um *fallback* de indexação que segue um campo
  `parent`.
- **"Lua provided mechanisms, not policy"** (p. 16): objetos, classes e
  herança não são conceitos centrais; podem ser implementados de vários
  jeitos, conforme a aplicação. É o que justifica o `Objeto`: a política de
  classes do jogo, sobre o mecanismo da linguagem.
- **Metamecanismos** (p. 17): nada da delegação é fixo (nome do campo pai,
  herança múltipla); os autores chamam isso de *meta-mechanisms*, um dos
  principais conceitos de projeto de Lua.
- **Fallbacks, tag methods, metatabelas** (p. 17): os *fallbacks* do Lua 2.1
  eram globais (um tratador por situação), o que dificultava misturar
  sistemas de objetos de grupos diferentes; o Lua 3.0 trocou-os por *tag
  methods*, por tag; o Lua 5.0, por metatabelas, que são tabelas comuns, e
  "todos os objetos do mesmo tipo devem compartilhar a mesma metatabela" (no
  jogo, a classe é a metatabela das instâncias).
- **`__index` como tabela** (p. 17): em geral os metamétodos são funções, mas
  o `__index` pode ser uma tabela "to support simple inheritance by
  delegation directly" (`setmetatable(b, {__index = a})`).

**Bônus, seção 6.7 (*Coroutines*, p. 15–16):** a busca por continuações em
Lua foi motivada também por pedidos de programadores de jogos, que queriam
"some way to suspend a character and continue it later"; o mecanismo `yield`
e `resume` seguiu a descrição de mudanças feitas no Lua 2.5 e 3.1 para ter
multitarefa cooperativa no Grim Fandango. As corrotinas de Lua são
assimétricas e *stackful*. É o problema do *stack ripping* da introdução, e
as tasks do Atmos são corrotinas de Lua.

### 11.4 Sugestões de texto

Para a 2.2 (Objetos em Lua), depois da explicação do `__index`:

```latex
Esse mecanismo é a herança por delegação, que os autores de Lua atribuem
ao Self e às linguagens baseadas em protótipos~\cite{lua-hopl}. Lua oferece
o mecanismo, e não uma política: objetos, classes e herança não são
conceitos da linguagem, e podem ser implementados de vários modos, conforme a
aplicação~\cite{lua-hopl}. A classe \texttt{Objeto} é a política da versão
Lua do jogo: cada classe é a metatabela das suas instâncias, e todas as
instâncias de um tipo compartilham essa metatabela. Em Lua, a delegação fica
na metatabela, separada dos campos do objeto, e não há clonagem: um objeto
novo é uma tabela vazia que delega à sua ``classe''. É o uso no estilo de
classes que Nystrom observa ser comum também em
JavaScript~\cite{game_program_patters}.
```

Para a introdução ou a 2.4 (corrotinas):

```latex
As corrotinas entraram em Lua também a pedido de programadores de jogos,
que buscavam um modo de suspender um personagem e continuá-lo
depois~\cite{lua-hopl}. As tarefas do Atmos são corrotinas de Lua.
```

Entrada sugerida para o `.bib` (`lua-hopl`; confira o DOI na ACM):
IERUSALIMSCHY, R.; DE FIGUEIREDO, L. H.; CELES, W. The Evolution of Lua.
In: *Proceedings of the Third ACM SIGPLAN Conference on History of
Programming Languages* (HOPL III). ACM, 2007, p. 2-1–2-26. DOI
10.1145/1238844.1238846. É outro artigo, diferente do `evolution-off-lua`
(o de 2025, *The evolution of Lua, continued*), que não cita o Self.
