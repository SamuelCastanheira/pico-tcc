-- Bean Counters: o caminhão lança cargas; o pinguim pega os sacos de café e
-- os entrega na plataforma. Pegar vale 2 pontos, entregar vale 3. Acaba
-- 0,5 s depois de as duas pilhas encherem ou de as vidas acabarem, e o
-- placar vira moedas.
local Objeto = require("util.objeto")
local Temporizador = require("util.temporizador")
local Pinguim = require("screens.minigames.bean_counters.pinguim")
local Carga = require("screens.minigames.bean_counters.carga")
local TIPOS = require("screens.minigames.bean_counters.tipos")
local Plataforma = require("screens.minigames.bean_counters.plataforma")
local lista = require("util.lista")

local BASE = require("util.caminhos").IMGS .. "bean_counters/"

local BeanCounters = Objeto:extend()

function BeanCounters:init ()
    pico.set.window{title="Bean Counters"}
    self.fundo    = {'%', x=0.5, y=0.5, w=1, h=1}
    self.caminhao = {'%', x=1, y=1, w=0.20, h=0.85, anchor='SE'}
    self.neve     = {'%', x=0.5, y=1, w=1, h=0.4, anchor='S'}
    -- layers das cargas (o café gira), criados uma vez por partida
    for _, tipo in ipairs(TIPOS) do
        pico.layer.image{path = tipo.img}
    end
    self.plataforma = Plataforma:new({'%', x=0.13, y=0.86, w=0.30, h=0.15}, BASE.."plataforma.png")
    self.cargas = {}
    self.pinguim = Pinguim:new(self, self.cargas, self.plataforma)
    self.placar = 0
    -- duas máquinas de estados (Nystrom, State), cada uma com o seu prazo:
    --   lancador: "lancando" (próxima carga em prazo_lancamento) ou "parado"
    --             (o caminhão para 2 s depois que o pinguim é derrubado)
    --   fase:     "jogando" ou "acabando" (0,5 s até devolver o placar)
    self.lancador = "lancando"
    self.prazo_lancamento = Temporizador:new(0.5 * Temporizador.S)
    self.fase = "jogando"
    self.prazo_fim = nil
end

-- avisos do pinguim ---------------------------------------------------------

function BeanCounters:ao_coletar ()
    self.placar = self.placar + 2
end

function BeanCounters:ao_entregar ()
    self.plataforma:recebe()
    self.placar = self.placar + 3
    if self.plataforma:cheia() then self:acaba() end
end

function BeanCounters:ao_ser_atingido ()
    self.lancador = "parado"
    self.prazo_lancamento = Temporizador:new(2 * Temporizador.S)
    if self.pinguim.vidas == 0 then self:acaba() end
end

function BeanCounters:acaba ()
    if self.fase == "jogando" then
        self.fase = "acabando"
        self.prazo_fim = Temporizador:new(0.5 * Temporizador.S)
    end
end

-------------------------------------------------------------------------------

-- lança uma carga e marca a próxima (também ao fim dos 2 s parado)
function BeanCounters:lanca ()
    self.cargas[#self.cargas + 1] = Carga:new()
    self.lancador = "lancando"
    self.prazo_lancamento = Temporizador:new((0.2 + (math.random() * 0.8)) * Temporizador.S)
end

-- devolve o placar quando o jogo acaba. A ordem dos passos é a da versão
-- Atmos; prazos criados durante o passo só contam a partir do próximo (o
-- pinguim pode trocar o prazo do lançador ao ser derrubado, neste passo).
function BeanCounters:tempo (dt)
    local prazo_lancamento, fase = self.prazo_lancamento, self.fase
    for _, c in ipairs(self.cargas) do
        c:tempo(dt)
    end
    lista.tira_mortos(self.cargas)
    self.pinguim:tempo(dt)
    lista.tira_mortos(self.cargas)
    if prazo_lancamento == self.prazo_lancamento and prazo_lancamento:tempo(dt) then
        self:lanca()
    end
    if fase == "acabando" and self.prazo_fim:tempo(dt) then
        return self.placar
    end
    return nil
end

function BeanCounters:evento (e)
    self.pinguim:evento(e)
    return nil
end

function BeanCounters:desenha ()
    pico.output.draw.image(BASE.."background.png", self.fundo)
    pico.output.draw.image(BASE.."trucker.png", self.caminhao)
    pico.output.draw.image(BASE.."neve.png", self.neve)
    self.plataforma:desenha()
    for _, c in ipairs(self.cargas) do
        c:desenha()
    end
    self.pinguim:desenha()
    local placar = string.format("%s: %d", "Score", self.placar)
    local vidas = string.format("%s: %d", "Vidas", self.pinguim.vidas)
    pico.output.draw.text.dyn("score", placar, {'%', x=0.02, y=0.02, w=0.008*#placar, h=0.05, anchor='NW'})
    pico.output.draw.text.dyn("life", vidas, {'%', x=0.02, y=0.06, w=0.008*#vidas, h=0.05, anchor='NW'})
end

return BeanCounters
