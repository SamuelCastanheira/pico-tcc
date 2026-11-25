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
--     env.passo = 'fixo', cada passo emite o período do quadro que o pico de
--     fato aplica (o valor devolvido por pico.set.expert: 16 ms a 60 fps),
--     qualquer que seja o tempo real. O programa fica determinístico e o seu
--     tempo acompanha o real enquanto o quadro couber no período; se um
--     quadro demorar mais, o programa desacelera em vez de pular adiante.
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
local antes = pico.get.now() -- [1]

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
        local us
        if M.passo == 'fixo' then               -- [2]
            us = periodo * 1000
            M.now = M.now + periodo
        else                                    -- [1]
            local agora = pico.get.now()
            us = (agora - antes) * 1000
            antes = agora
            M.now = agora
        end
        emit(us)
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
