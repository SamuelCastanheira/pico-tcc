-- Ilha Geladeira, versão Lua: laço de jogo com objetos.
--
-- A cada quadro: o relógio avança um passo fixo (tempo), depois chega o
-- evento de entrada, se houver (evento), e então tudo é desenhado. É a mesma
-- ordem do ambiente da versão Atmos (src/atmos/ambiente.lua).
-- roda com "lua main.lua" ou "pico-lua main.lua" (que já carrega o pico),
-- de qualquer pasta
pico = pico or require("pico")

-- os módulos são procurados a partir da pasta deste arquivo, e não da pasta
-- de onde o jogo foi chamado: "lua src/lua/main.lua" também funciona
local PASTA = debug.getinfo(1, "S").source:gsub("^@", ""):match("^(.*)/[^/]*$") or "."
package.path = PASTA .. "/?.lua;" .. package.path

local Jogo = require("jogo")

pico.init(true)
pico.set.window{title="Ilha da Geladeira"}
pico.set.effect{grid=false}
pico.set.dim{'!', w=1280, h=720}
-- em modo expert, o pico espera o próximo quadro; devolve o período que de
-- fato aplica, em ms inteiros (16 ms a 60 fps, ou seja, 62,5 quadros por s)
local PERIODO = pico.set.expert(true, 60)
math.randomseed()

local jogo = Jogo:new()

-- passo fixo (Nystrom, Game Loop): cada passo vale o período do quadro do
-- pico, qualquer que seja o tempo real. Assim o tempo do jogo acompanha o
-- real enquanto o quadro couber no período, e o jogo é determinístico. O
-- mesmo passo do ambiente da versão Atmos.
local PASSO = PERIODO * 1000                -- microssegundos

while not jogo.fim do
    local e = pico.input.event()
    jogo:tempo(PASSO)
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
