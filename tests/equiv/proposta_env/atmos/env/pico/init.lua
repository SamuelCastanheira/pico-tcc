-- Proposta para o atmos.env.pico (a partir do instalado, atmos-lang dev-4).
-- Duas mudanças, marcadas com [1] e [2]; o resto é igual ao original.
--
-- [1] Correção (substitui o comportamento atual): o tempo emitido a cada
--     passo é o tempo real desde o passo anterior, medido com pico.get.now.
--     O original emite o ms devolvido por pico.input.event, que conta só a
--     espera dentro da chamada e deixa de fora o tempo gasto no quadro: com
--     trabalho por quadro, o relógio do programa anda mais devagar que o real.
--
-- [2] Alternativa (opcional, desligada por padrão): passo fixo. Com
--     env.passo = 'fixo', cada :clock vale o período do quadro que o pico
--     de fato aplica (o valor devolvido por pico.set.expert: 16 ms a 60 fps),
--     e o número de :clock por passo vem do tempo real acumulado (Nystrom,
--     "play catch up"), com um teto de 5 por passo. Não basta um :clock por
--     chamada: pico.input.event volta antes do fim do quadro quando chega um
--     evento, e o programa aceleraria a cada evento.
--
-- fps e passo podem ser mudados depois do require, antes do primeiro passo:
--   local env = require "atmos.env.pico"
--   env.fps = 60
--   env.passo = 'fixo'
local atmos = require "atmos"
local pico  = require "pico"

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

function M.quit ()
    pico.init(false)
end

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
