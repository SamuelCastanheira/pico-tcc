-- Operações de vetor 2D usadas pelos pinguins e puffles (devolvem vetores
-- novos). Aceitam qualquer tabela com x e y, inclusive os retângulos do
-- pico-sdl. As mesmas operações de util/vetor.atm da versão Atmos.
local Vetor = {}

function Vetor.magnitude (v)
    return math.sqrt((v.x * v.x) + (v.y * v.y))
end

function Vetor.normalize (v)
    local mag = Vetor.magnitude(v)
    if mag > 0 then
        return {x = v.x / mag, y = v.y / mag}
    end
    return {x = 0, y = 0}
end

function Vetor.subtract (v1, v2)
    return {x = v1.x - v2.x, y = v1.y - v2.y}
end

function Vetor.multiply (v, escalar)
    return {x = v.x * escalar, y = v.y * escalar}
end

function Vetor.dot (v1, v2)
    return (v1.x * v2.x) + (v1.y * v2.y)
end

return Vetor
