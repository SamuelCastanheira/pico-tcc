-- Ambiente do jogo para o Atmos: o mesmo que o atmos.env.pico instalado, com
-- duas diferenças:
--
--   * passo fixo (Nystrom, Game Loop): cada passo emite o período do quadro
--     do pico, qualquer que seja o tempo real. Em modo expert, o pico espera
--     o próximo quadro e devolve o período que de fato aplica, em ms inteiros
--     (16 ms a 60 fps). Assim o tempo do jogo acompanha o real enquanto o
--     quadro couber no período, e o jogo é determinístico. O mesmo passo do
--     main.lua da versão Lua. O ambiente instalado emite o ms devolvido por
--     pico.input.event, que conta só a espera e deixa de fora o tempo gasto
--     no quadro;
--   * 60 quadros por segundo, e não 30.
local atmos = require "atmos"
local pico  = require "pico"

local M = {
    fps = 60,
    now = 0,            -- tempo do jogo, em ms
    mode = { primary=true, secondary=true },
}

pico.init(true)
local periodo = pico.set.expert(true, M.fps)    -- ms por quadro

function M.quit ()
    pico.init(false)
end

function M.step ()
    local e = pico.input.event()
    M.now = M.now + periodo
    emit(periodo * 1000)                -- microssegundos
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
