-- Carta do Dojo. Na mão, aparece de frente (jogador) ou de costas (inimigo);
-- depois de jogada, aparece no campo de batalha com o resultado pelo tempo
-- que o Dojo indica (2 s) e sai do jogo.
local Objeto = require("util.objeto")
local Temporizador = require("util.temporizador")

local IMGS = require("util.caminhos").IMGS .. "dojo/"

-- cada elemento vence o seguinte nesta tabela
local VENCE = { GELO = "AGUA", AGUA = "FOGO", FOGO = "GELO" }

local Carta = Objeto:extend()

-- tipo: a entrada do baralho (elemento, poder, imagem), compartilhada
function Carta:init (dono, rect, tipo)
    self.dono = dono                -- "player" ou "enemy"
    self.rect = rect
    self.tipo = tipo
    self.batalha = (dono == "player") and {'%', x=0.8, y=0.3, w=0.2, h=0}
                                       or {'%', x=0.2, y=0.3, w=0.2, h=0}
    -- estado (Nystrom, State): "mao" (de frente ou de costas, na mão) ou
    -- "jogada" (no campo de batalha, com o resultado, por 2 s)
    self.estado = "mao"
    self.resultado = nil            -- 1, 0 ou -1, depois de jogada
    self.prazo = nil
    self.viva = true
end

function Carta:move (rect)
    self.rect = rect
end

function Carta:clicada (e)
    return self.dono == "player" and e.tag == 'mouse.button.dn' and
           pico.vs.pos.rect(pico.get.mouse('%'), self.rect)
end

-- 1 se ganha da outra, -1 se perde, 0 se empata
function Carta:compara (outra)
    local a, b = self.tipo, outra.tipo
    if a.elem == b.elem then
        if a.poder > b.poder then return 1 end
        if a.poder < b.poder then return -1 end
        return 0
    end
    if VENCE[a.elem] == b.elem then return 1 end
    return -1
end

function Carta:joga (resultado, duracao)
    self.estado = "jogada"
    self.resultado = resultado
    self.prazo = Temporizador:new(duracao)
end

function Carta:tempo (dt)
    if self.estado == "jogada" and self.prazo:tempo(dt) then
        self.viva = false
    end
end

function Carta:desenha ()
    if self.estado == "mao" then
        local img = (self.dono == "player") and self.tipo.img or (IMGS.."carta_azul.png")
        pico.output.draw.image(img, self.rect)
    else
        pico.output.draw.image(self.tipo.img, self.batalha)
        local marca = (self.resultado > -1) and "ok.png" or "x.png"
        pico.output.draw.image(IMGS..marca, self.batalha)
    end
end

return Carta
