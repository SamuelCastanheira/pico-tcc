-- O jogo: o estado que vale entre as telas (moedas, cor do pinguim) e a troca
-- de telas. Menu -> centro ou personalização -> menu. Os minigames rodam
-- dentro do centro (Centro).
local Objeto = require("util.objeto")
local Menu = require("screens.telas_menu.menu")
local Personalizacao = require("screens.telas_menu.personalizacao")
local Centro = require("screens.centro.centro")

local Jogo = Objeto:extend()

function Jogo:init ()
    self.moedas = 0
    self.cor_pinguim = "amarelo"
    self.fim = false
    self.tela = Menu:new(self)
end

-- troca de tela quando a tela corrente termina, devolvendo a próxima: o menu
-- devolve "CENTRO", "PERSON" ou "SAIR"; o centro e a personalização, "MENU"
function Jogo:troca_tela (proxima)
    if proxima == "SAIR" then
        self.fim = true
    elseif proxima == "MENU" then
        pico.pop()
        self.tela = Menu:new(self)
    else
        pico.push()
        if proxima == "CENTRO" then
            self.tela = Centro:new(self)
        else
            self.tela = Personalizacao:new(self)
        end
    end
end

function Jogo:ganha_moedas (n)
    self.moedas = self.moedas + n
end

function Jogo:escolhe_cor (cor)
    self.cor_pinguim = cor
end

function Jogo:tempo (dt)
    local proxima = self.tela:tempo(dt)
    if proxima ~= nil then self:troca_tela(proxima) end
end

function Jogo:evento (e)
    local proxima = self.tela:evento(e)
    if proxima ~= nil then self:troca_tela(proxima) end
end

function Jogo:desenha ()
    self.tela:desenha()
end

return Jogo
