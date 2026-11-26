-- Ambiente do jogo para o Atmos: o mesmo que o atmos.env.pico instalado, com
-- duas diferenças:
--
--   * passo fixo (Nystrom, Game Loop): cada :clock vale o período do quadro
--     do pico (o valor que pico.set.expert devolve, em ms inteiros: 16 ms a
--     60 fps), e o número de :clock por passo vem do tempo real acumulado.
--     O mesmo laço do main.lua da versão Lua. O ambiente instalado emite o ms devolvido por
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
local MAX_PASSOS = 5
local antes = pico.get.now()
local atraso = 0                                -- ms reais ainda não simulados

function M.quit ()
    pico.init(false)
end

-- passo fixo com acúmulo do tempo real (Nystrom, Game Loop, "play catch
-- up"): cada :clock vale sempre o período, e o número de :clock vem do tempo
-- real. O pico.input.event volta antes do fim do quadro quando chega um
-- evento: contar um passo por chamada aceleraria o jogo a cada evento. O
-- atraso tem um teto (MAX_PASSOS). O mesmo laço do main.lua da versão Lua.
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
