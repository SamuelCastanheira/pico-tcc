-- Substitui src/atmos/ambiente.lua no teste com EQ_AMBIENTE: o jogo usa o
-- atmos.env.pico proposto (proposta_env/atmos/env/pico), sem ambiente
-- próprio. EQ_PASSO escolhe o modo: 'fixo' (padrão, a opção [2]) ou 'real'
-- (a correção [1], que lê o relógio virtual do harness).
local env = require "atmos.env.pico"
env.fps = 60
env.passo = os.getenv("EQ_PASSO") or 'fixo'
return env
