-- Mede o efeito dos eventos no relógio do jogo: em 3 s reais, com o mouse
-- parado, mexendo num ritmo de mouse de verdade e numa enxurrada artificial,
-- quanto tempo de jogo conta um passo por chamada de pico.input.event (o
-- método antigo) e o passo fixo com acúmulo do tempo real (o atual).
-- Uso: SDL_VIDEODRIVER=offscreen lua5.4 tests/equiv/proposta_env/medir_eventos.lua
local pico = require "pico"
pico.init(true)
pico.set.dim{'!', w=1280, h=720}
local periodo = pico.set.expert(true, 60)
for _, caso in ipairs{{"parado", nil}, {"mouse real (250 Hz)", 4}, {"enxurrada", 0}} do
    local t0 = pico.get.now()
    local antes, atraso, ult = t0, 0, t0
    local chamadas, passos = 0, 0
    while pico.get.now() - t0 < 3000 do
        local agora0 = pico.get.now()
        if caso[2] and (agora0 - ult >= caso[2]) then
            pico.set.mouse{'!', x = math.random(0, 1279), y = math.random(0, 719)}; ult = agora0
        end
        local e = pico.input.event()
        chamadas = chamadas + 1
        local agora = pico.get.now()
        atraso = math.min(atraso + (agora - antes), 5 * periodo)
        antes = agora
        while atraso >= periodo do passos = passos + 1; atraso = atraso - periodo end
        pico.output.clear(); pico.output.present()
    end
    print(string.format("%-20s %6d chamadas | antigo: %7d ms de jogo | novo: %5d ms de jogo | real: 3000 ms",
        caso[1], chamadas, chamadas * periodo, passos * periodo))
end
pico.init(false)
