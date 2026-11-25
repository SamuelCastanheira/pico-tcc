-- Mede, em 120 quadros com W ms de trabalho por quadro, quanto tempo cada
-- forma de relógio informa:
--   instalado   soma do ms devolvido por pico.input.event (atmos.env.pico atual)
--   real        tempo real entre os passos (correção [1] da proposta)
--   fixo        120 vezes o período do pico (opção [2] da proposta)
-- Uso: SDL_VIDEODRIVER=offscreen lua5.4 tests/equiv/proposta_env/medir_tempo.lua
local pico = require "pico"
pico.init(true)
local periodo = pico.set.expert(true, 60)
local N = 120
print(string.format("período do pico a 60 fps: %d ms", periodo))
for _, W in ipairs{0, 5, 12, 25} do
    local soma_ms, t0 = 0, pico.get.now()
    for _ = 1, N do
        local _, ms = pico.input.event()
        soma_ms = soma_ms + (ms or 0)
        local fim = os.clock() + W / 1000
        while os.clock() < fim do end            -- trabalho do quadro
        pico.output.clear()
        pico.output.present()
    end
    local real = pico.get.now() - t0
    print(string.format("W=%2d ms | real %5d ms | instalado %5d ms (%.2f do real) | fixo %5d ms (%.2f do real)",
        W, real, soma_ms, soma_ms / real, N * periodo, (N * periodo) / real))
end
pico.init(false)
