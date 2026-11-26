-- Centro: o pinguim anda entre os prédios; ao entrar num prédio, o minigame
-- correspondente roda dentro do centro e, ao terminar, as moedas ganhas vão
-- para o jogo e um novo pinguim aparece na praça. Escape volta ao menu, de
-- qualquer ponto (também durante um minigame).
local Objeto = require("util.objeto")
local Predio = require("screens.centro.predio")
local Pinguim = require("screens.centro.pinguim")

local IMGS = require("util.caminhos").IMGS

local MINIGAMES = {
    BEAN = "screens.minigames.bean_counters.bean_counters",
    DOJO = "screens.minigames.dojo.dojo",
    PUFF = "screens.minigames.pega_puffles.pega_puffles",
}

local Centro = Objeto:extend()

function Centro:init (jogo)
    self.jogo = jogo
    self.fundo = {'%', x=0.5, y=0.5, w=1, h=1}
    self.moeda = {'%', x=0.05, y=0.05, w=0.05, h=0}
    self.predios = {
        Predio:new("BEAN", {'%', x=0.20, y=0.4, w=0.4, h=0.4},
                   {'%', x=0.20, y=0.4, w=0.21, h=0.21},
                   IMGS.."coffe.png", IMGS.."coffe_hover.png"),
        Predio:new("DOJO", {'%', x=0.72, y=0.39, w=0.35, h=0.35},
                   {'%', x=0.72, y=0.39, w=0.21, h=0.21},
                   IMGS.."dojo/dojo.png", IMGS.."dojo/dojo_hover.png"),
        Predio:new("PUFF", {'%', x=0.5, y=0.4, w=0.35, h=0.35},
                   {'%', x=0.5, y=0.4, w=0.21, h=0.21},
                   IMGS.."pet_shop.png", IMGS.."pet_shop_hover.png"),
    }
    self:novo_pinguim()
end

-- o Centro tem duas fases, e "atual" é o objeto da fase: na praça, o
-- pinguim; no minigame, o minigame. Os dois respondem a tempo, evento e
-- desenha, e devolvem um valor quando a fase acaba (o id do prédio, as
-- moedas ganhas)
function Centro:novo_pinguim ()
    pico.set.window{title="Centro"}
    self.fase = "praca"
    self.atual = Pinguim:new(self.jogo, self.predios)
end

function Centro:inicia_minigame (id)
    self.fase = "minigame"
    self.atual = require(MINIGAMES[id]):new()
end

function Centro:termina_minigame (moedas)
    self.jogo:ganha_moedas(moedas)
    self:novo_pinguim()
end

function Centro:fim_da_fase (r)
    if self.fase == "praca" then
        self:inicia_minigame(r)
    else
        self:termina_minigame(r)
    end
end

function Centro:tempo (dt)
    local r = self.atual:tempo(dt)
    if r ~= nil then self:fim_da_fase(r) end
    return nil
end

-- devolve "MENU" com Escape, de qualquer fase
function Centro:evento (e)
    for _, p in ipairs(self.predios) do
        if self.fase == "praca" and p:clicado(e) then
            self.atual:escolhe_destino(p.id)
        end
    end
    if e.tag == 'key.dn' and e.key == 'Escape' then
        return "MENU"
    end
    local r = self.atual:evento(e)
    if r ~= nil then self:fim_da_fase(r) end
    return nil
end

function Centro:desenha ()
    pico.output.draw.image(IMGS.."centro.png", self.fundo)
    pico.output.draw.image(IMGS.."moeda.png", self.moeda)
    pico.set.pencil{color='yellow'}
    pico.output.draw.text.dyn("moedas", self.jogo.moedas,
        {'%', x=0.08, y=0, w=0.025*#tostring(self.jogo.moedas), h=0.1, anchor='NW'})
    for _, p in ipairs(self.predios) do
        p:desenha()
    end
    self.atual:desenha()
end

return Centro
