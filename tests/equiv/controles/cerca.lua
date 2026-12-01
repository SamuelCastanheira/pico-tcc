-- Controlador para gerar o roteiro pega_puffle_cerca (modo EQ_CONTROLE do
-- harness), com a semente 120. Nela, o puffle roxo nasce em (0,43; 0,49),
-- sobre o topo da parede esquerda do cercado. É o único jeito de um puffle
-- ficar sobreposto a uma parede, porque o passo que entraria numa parede é
-- bloqueado, e só assim o deslizamento na cerca (Puffle:desliza na versão
-- Lua, slide_cerca na versão Atmos) roda.
-- O mouse fica acima do puffle e de lado, e o empurra em diagonal contra a
-- parede: primeiro para a esquerda, sobre o topo, e depois para a direita,
-- contra a face de fora, por onde ele desce até o canto com a parede de
-- baixo. O deslizamento tira a componente que entra na parede, e o puffle
-- anda ao longo dela. No fim, o mouse se afasta, e o roteiro termina.
local VIRA, SOLTA, FIM = 6, 200, 260

return function (q, desenhos)
    if q >= FIM then return "quit" end
    if q > SOLTA then return "mouse 0.0200 0.0200" end
    local px, py
    for _, d in ipairs(desenhos) do
        local x, y = d:match("^img puffle_roundup/puffle_roxo%.png %%%(([-%d.]+),([-%d.]+),")
        if x then px, py = tonumber(x), tonumber(y) end
    end
    if not px then return "mouse 0.4600 0.4400" end
    local lado = (q <= VIRA) and -1 or 1      -- -1: empurra para a esquerda
    return string.format("mouse %.4f %.4f", px - (lado * 0.03), py - 0.05)
end
