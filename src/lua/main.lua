-- Ilha Geladeira, versão Lua: laço de jogo com objetos.
--
-- A cada quadro: o relógio avança um passo fixo (tempo), depois chega o
-- evento de entrada, se houver (evento), e então tudo é desenhado. É a mesma
-- ordem do ambiente da versão Atmos (src/atmos/ambiente.lua).
-- roda com "lua main.lua" ou "pico-lua main.lua" (que já carrega o pico)
pico = pico or require("pico")

local Jogo = require("jogo")

pico.init(true)
pico.set.window{title="Ilha da Geladeira"}
pico.set.effect{grid=false}
pico.set.dim{'!', w=1280, h=720}
pico.set.expert(true, 60)
math.randomseed()

local jogo = Jogo:new()

-- passo fixo (Nystrom, Game Loop): cada passo vale 1/60 s, qualquer que seja
-- o tempo real. O pico.input.event, em modo expert a 60 quadros por segundo,
-- já espera o próximo quadro. O passo q vale 16666 ou 16667 µs, e 60 passos
-- somam exatamente 1 s. O mesmo passo do ambiente da versão Atmos.
local FPS = 60
local quadro = 0

local function passo (q)
    return ((q * 1000000) // FPS) - (((q - 1) * 1000000) // FPS)
end

while not jogo.fim do
    local e = pico.input.event()
    quadro = quadro + 1
    jogo:tempo(passo(quadro))               -- microssegundos
    if e then
        if e.tag == 'quit' then break end
        jogo:evento(e)
    end
    if jogo.fim then break end
    pico.output.clear()
    jogo:desenha()
    pico.output.present()
end

pico.init(false)
