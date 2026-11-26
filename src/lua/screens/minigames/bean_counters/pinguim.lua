-- Pinguim do Bean Counters: anda com as setas (enquanto pressionadas), pega
-- sacos de café (até 5) e
-- os entrega na plataforma. Um objeto, ou um café com o pinguim cheio, o
-- derruba: perde uma vida e fica 2 s atordoado (sem andar nem pegar nada).
-- Depois de pegar ou entregar, a plataforma fica bloqueada por 250 ms.
--
-- O pinguim avisa o minigame (observador) do que acontece:
-- ao_coletar(), ao_entregar(), ao_ser_atingido().
local Objeto = require("util.objeto")
local Temporizador = require("util.temporizador")

local BASE = require("util.caminhos").IMGS .. "bean_counters/"
local CARGA_MAXIMA = 5
local VEL = 0.8             -- fração da tela por segundo, sem carga

local Pinguim = Objeto:extend()

-- Duas máquinas de estados concorrentes (Nystrom, State):
--   estado: "normal" ou "tonto" (derrubado: 2 s sem andar nem pegar nada)
--   acesso: "livre" ou "bloqueado" (a plataforma, 250 ms depois de pegar
--           ou entregar)
-- Cada estado com prazo guarda o seu temporizador (prazo_tonto,
-- prazo_bloqueio): é o dado do estado.
function Pinguim:init (observador, cargas, plataforma)
    self.observador = observador
    self.cargas = cargas
    self.plataforma = plataforma
    self.rect = {'%', x=0.3, y=0.80, w=0.12, h=0.25}
    -- a hitbox é menor que o sprite: o que passa rente à cabeça não acerta
    self.hitbox = {'%', x=0.3, y=0.80, w=0.08, h=0.16}
    self.dir = 0            -- -1, 0, 1: seta pressionada
    self.vidas = 3
    self.carga = 0
    self.estado = "normal"
    self.prazo_tonto = nil
    self.acesso = "livre"
    self.prazo_bloqueio = nil
    self:atualiza_img()
end

function Pinguim:atualiza_img ()
    self.img = string.format(BASE.."penguin%d.webp", self.carga)
end

function Pinguim:colide (outro)
    return pico.vs.rect.rect(self.hitbox, outro.hitbox)
end

-- transições da máquina "acesso" -------------------------------------------

function Pinguim:bloqueia_plataforma ()
    if self.acesso == "livre" then
        self.acesso = "bloqueado"
        self.prazo_bloqueio = Temporizador:new(250 * Temporizador.MS)
    end
end

function Pinguim:libera_plataforma ()
    self.acesso = "livre"
    self.prazo_bloqueio = nil
end

-- transições da máquina "estado" (ações de entrada e de saída) --------------

function Pinguim:entra_tonto (img)
    self.estado = "tonto"
    self.img = img
    self.rect.h = 0.15
    self.prazo_tonto = Temporizador:new(2 * Temporizador.S)
end

function Pinguim:sai_tonto ()
    self.estado = "normal"
    self.prazo_tonto = nil
    self:atualiza_img()
    self.rect.h = 0.25
end

-------------------------------------------------------------------------------

function Pinguim:pega (carga)
    if carga:e_cafe() and self.carga < CARGA_MAXIMA then
        self:bloqueia_plataforma()
        self.observador:ao_coletar()
        self.carga = self.carga + 1
        self:atualiza_img()
        carga:some()
    else
        carga:some()
        self.carga = 0
        self.vidas = self.vidas - 1
        self:entra_tonto(carga.tipo.atingido)
        self.observador:ao_ser_atingido()
    end
end

function Pinguim:entrega ()
    self:bloqueia_plataforma()
    self.observador:ao_entregar()
    self.carga = self.carga - 1
    self:atualiza_img()
end

function Pinguim:anda (dt)
    local fator = ((CARGA_MAXIMA + 1) - self.carga) / (CARGA_MAXIMA + 1)
    local x = self.rect.x + ((self.dir * VEL * fator) * (dt / Temporizador.S))
    x = math.min(math.max(x, 0.25), 0.8)
    self.rect.x = x
    self.hitbox.x = x
end

-- a cada passo: colisões com as cargas, entrega na plataforma, prazos e
-- movimento. Um prazo criado neste passo só começa a contar no próximo (por
-- isso os estados do início do passo, guardados abaixo): é o que o
-- escalonador do Atmos faz sozinho, e a ordem dos passos é a da versão
-- Atmos, para as duas baterem quadro a quadro.
function Pinguim:tempo (dt)
    local estado, acesso = self.estado, self.acesso
    for _, c in ipairs(self.cargas) do
        if c.viva and self.estado == "normal" and self:colide(c) then
            self:pega(c)
        end
    end
    if self:colide(self.plataforma) and self.acesso == "livre" and self.carga > 0 then
        self:entrega()
    end
    if acesso == "bloqueado" and self.prazo_bloqueio:tempo(dt) then
        self:libera_plataforma()
    end
    if estado == "tonto" then
        if self.prazo_tonto:tempo(dt) then
            self:sai_tonto()
        end
    elseif self.estado == "normal" and self.dir ~= 0 then
        self:anda(dt)
    end
end

-- a última seta pressionada vale até ser solta (também durante o atordoamento)
function Pinguim:evento (e)
    if e.tag == 'key.dn' then
        if e.key == 'Right' then self.dir = 1
        elseif e.key == 'Left' then self.dir = -1 end
    elseif e.tag == 'key.up' then
        if (e.key == 'Right' and self.dir == 1) or (e.key == 'Left' and self.dir == -1) then
            self.dir = 0
        end
    end
end

function Pinguim:desenha ()
    pico.output.draw.image(self.img, self.rect)
end

return Pinguim
