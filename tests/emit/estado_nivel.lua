-- Estado guardado como campo é um nível: qualquer um consulta quando quiser.
--
-- O par do tests/emit/estado_borda.atm na versão com objetos. Quem nasce
-- depois lê o campo e sabe o estado (as falhas de borda não existem). Em
-- troca, quem lê antes de quem escreve, na ordem do passo, vê o valor
-- anterior, e cada leitor precisa lembrar de testar o campo.
-- Uso: lua5.4 tests/emit/estado_nivel.lua   (docs/ESTADO_COMPARTILHADO.md)

local Pinguim = { estado = "normal" }
function Pinguim:tempo (atingido)
    if atingido then self.estado = "tonto" end
end

local function leitor (nome)        -- um dependente: lê o campo no passo
    return function ()
        print("  " .. nome .. ": lê estado = " .. Pinguim.estado)
    end
end

print("1. quem nasce depois lê o nível")
Pinguim.estado = "tonto"
leitor("B")()                       -- criado com o pinguim já tonto: sabe
Pinguim.estado = "normal"

print("2. a ordem do passo: quem lê antes de quem escreve vê o valor anterior")
local antes, depois = leitor("antes do pinguim"), leitor("depois do pinguim")
local function passo (atingido)     -- a ordem é escrita à mão
    antes()
    Pinguim:tempo(atingido)
    depois()
end
passo(true)                         -- o pinguim é atingido neste passo
