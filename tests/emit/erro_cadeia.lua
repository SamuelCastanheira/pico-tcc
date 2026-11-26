-- O mesmo erro na versão com objetos: o Emissor chama B, que chama C, que
-- lança o erro. O traceback comum do Lua já mostra a cadeia, porque o
-- acoplamento é uma chamada de método (estático).
-- Uso: lua5.4 tests/emit/erro_cadeia.lua   (ADEQUACOES_NYSTROM.md, seção 10.4)
local C = {}
function C:ao_b () error("erro em C") end

local B = { c = C }
function B:ao_a () self.c:ao_b() end

local Emissor = { b = B }
function Emissor:avisa () self.b:ao_a() end

Emissor:avisa()
