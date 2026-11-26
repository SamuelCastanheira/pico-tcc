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

-- passo fixo com acúmulo do tempo real (Nystrom, Game Loop, "play catch
-- up"): cada passo vale sempre PASSO, e o número de passos vem do tempo real.
-- O pico.input.event volta antes do fim do quadro quando chega um evento (o
-- mouse se movendo, por exemplo): contar um passo por chamada aceleraria o
-- jogo a cada evento. O atraso acumulado tem um teto (MAX_PASSOS), para um
-- quadro lento não virar uma avalanche de passos. O mesmo laço do ambiente
-- da versão Atmos.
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
