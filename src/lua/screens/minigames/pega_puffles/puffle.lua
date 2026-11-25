-- Puffle: foge do mouse, se afasta dos vizinhos muito próximos e desliza
-- nas paredes do cercado. Se sai do mapa, foge de vez.
local Objeto = require("util.objeto")
local Temporizador = require("util.temporizador")
local Vetor = require("util.vetor")

local VEL = 0.30            -- fração da tela por segundo
local DIST_MAX = 0.2        -- distância em que o mouse assusta
local VIZINHO = 0.05        -- distância em que dois puffles se empurram

local Puffle = Objeto:extend()

function Puffle:init (img, x, y)
    self.img = img
    self.rect = {'%', x = x, y = y, w = 0.05, h = 0.05}
    self.direcao = {x = 0, y = 0}
    self.viva = true        -- false quando foge do mapa
end

-- foge do mouse quando ele está a até DIST_MAX: a direção é -(mouse - puffle)
function Puffle:fuga_mouse (mouse)
    local delta = Vetor.subtract(mouse, self.rect)
    local dist = Vetor.magnitude(delta)
    if dist > 0.001 and dist <= DIST_MAX then
        local destino = {x = mouse.x - (2 * delta.x), y = mouse.y - (2 * delta.y)}
        return Vetor.subtract(destino, self.rect)
    end
    return {x = 0, y = 0}
end

-- normal da parede do lado em que o puffle está
function Puffle:normal_parede (parede)
    local dx, dy = self.rect.x - parede.x, self.rect.y - parede.y
    local overlap_x = ((parede.w / 2) + (self.rect.w / 2)) - math.abs(dx)
    local overlap_y = ((parede.h / 2) + (self.rect.h / 2)) - math.abs(dy)
    if overlap_x < overlap_y then
        return {x = (dx > 0) and 1 or -1, y = 0}
    else
        return {x = 0, y = (dy > 0) and 1 or -1}
    end
end

-- tira a componente que entra na parede e reduz a direção a 10%
function Puffle:desliza (parede, d)
    local normal = self:normal_parede(parede)
    local r = d
    local dot = Vetor.dot(r, normal)
    if dot < 0 then
        r = Vetor.subtract(r, Vetor.multiply(normal, dot))
    end
    return Vetor.multiply(r, 0.1)
end

-- fase 1 do quadro: direção com as posições de todos ainda paradas
function Puffle:calcula_direcao (mouse, puffles, paredes)
    local d = self:fuga_mouse(mouse)
    for _, outro in ipairs(puffles) do
        if outro ~= self and outro.viva then
            local delta = Vetor.subtract(outro.rect, self.rect)
            local dist = Vetor.magnitude(delta)
            if dist < VIZINHO and dist > 0 then
                d = Vetor.subtract(d, Vetor.multiply(delta, 0.5))
            end
        end
    end
    for _, parede in ipairs(paredes) do
        if pico.vs.rect.rect(self.rect, parede) then
            d = self:desliza(parede, d)
        end
    end
    self.direcao = d
end

function Puffle:fora_do_mapa ()
    local rx, ry = 1.53 / 2, 0.9 / 2
    local dx, dy = self.rect.x - 0.5, self.rect.y - 0.5
    local valor = ((dx * dx) / (rx * rx)) + ((dy * dy) / (ry * ry))
    return not ((valor <= 1) and (self.rect.x < 1) and (self.rect.x > 0))
end

-- fase 2: foge se já está fora do mapa; senão anda, sem entrar nas paredes
function Puffle:anda (dt, paredes)
    if self:fora_do_mapa() then
        self.viva = false
        return
    end
    local passo = Vetor.multiply(Vetor.normalize(self.direcao), VEL * (dt / Temporizador.S))
    for _, parede in ipairs(paredes) do
        local prox = {'%', x = self.rect.x + passo.x, y = self.rect.y + passo.y,
                      w = self.rect.w, h = self.rect.h}
        if pico.vs.rect.rect(prox, parede) then
            local n = self:normal_parede(parede)
            local dot = Vetor.dot(passo, n)
            if dot < 0 then
                passo = Vetor.subtract(passo, Vetor.multiply(n, dot))
            end
        end
    end
    self.rect.x = self.rect.x + passo.x
    self.rect.y = self.rect.y + passo.y
end

function Puffle:dentro (cercado)
    return pico.vs.pos.rect(self.rect, cercado)
end

function Puffle:desenha ()
    pico.output.draw.image(self.img, self.rect)
end

return Puffle
