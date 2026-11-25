-- Ambiente do jogo para o Atmos: o mesmo que o atmos.env.pico instalado, com
-- duas diferenças:
--
--   * passo fixo (Nystrom, Game Loop): cada passo emite 1/60 s, qualquer que
--     seja o tempo real. O pico.input.event, em modo expert a 60 quadros por
--     segundo, já espera o próximo quadro. O passo q vale 16666 ou 16667 µs,
--     e 60 passos somam exatamente 1 s. O mesmo passo do main.lua da versão
--     Lua. O ambiente instalado emite o ms devolvido por pico.input.event,
--     que conta só a espera e deixa de fora o tempo gasto no quadro;
--   * 60 quadros por segundo, e não 30.
local atmos = require "atmos"
local pico  = require "pico"

local M = {
    fps = 60,
    now = 0,            -- tempo do jogo, em ms
    mode = { primary=true, secondary=true },
}

pico.init(true)
pico.set.expert(true, M.fps)

local quadro = 0

local function passo (q)
    return ((q * 1000000) // M.fps) - (((q - 1) * 1000000) // M.fps)
end

function M.quit ()
    pico.init(false)
end

function M.step ()
    local e = pico.input.event()
    quadro = quadro + 1
    M.now = (quadro * 1000) // M.fps
    emit(passo(quadro))                 -- microssegundos
    if e then
        emit(e)
        if e.tag == 'quit' then
            return true
        end
    end
    pico.output.clear()
    emit('draw')
    pico.output.present()
end

atmos.env(M)

return M
