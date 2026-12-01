-- Cobertura de linhas para o teste de equivalência (usado por cobertura.py).
--
-- Uso 1, antes do run_lua.lua ou do run_atm.lua, com EQ_COBERTURA=<arquivo>:
--   lua5.4 -e 'package.path="tests/equiv/?.lua;"..package.path
--              require("cobertura").instalar(os.getenv("EQ_COBERTURA"))' \
--          tests/equiv/run_lua.lua
-- Liga um hook de linha na thread principal e em cada corrotina criada
-- depois (as tarefas do Atmos são corrotinas, que não herdam a função do
-- hook). Ao sair, por os.exit ou pelo fim normal, grava uma linha
-- "fonte<TAB>linha<TAB>vezes" por linha executada, só das fontes relativas
-- à pasta do jogo (fica de fora o que está em tests/equiv e nas bibliotecas).
--
-- Uso 2: lua5.4 tests/equiv/cobertura.lua --gera <arquivo.atm>
-- Escreve o Lua que o compilador do Atmos gera para o arquivo, embrulhado
-- como o atm_loadfile faz; as linhas do Lua gerado são as do .atm.
local M = {}

-- "@./screens/x.lua" -> "screens/x.lua"; "main.atm" fica; caminhos
-- absolutos e trechos sem arquivo ("=[C]", "[string ...]") saem
local function normaliza (src)
    src = src:gsub("^@", ""):gsub("^%./", "")
    if src:find("^/") or src:find("^=") or src:find("^%[") then
        return nil
    end
    return src
end

function M.instalar (saida)
    local hits = {}
    local getinfo = debug.getinfo
    local function hook (_, linha)
        local src = getinfo(2, "S").source
        local t = hits[src]
        if not t then
            t = {}
            hits[src] = t
        end
        t[linha] = (t[linha] or 0) + 1
    end
    debug.sethook(hook, "l")

    local create = coroutine.create
    coroutine.create = function (f)
        local co = create(f)
        debug.sethook(co, hook, "l")
        return co
    end

    local gravado = false
    local function grava ()
        if gravado then return end
        gravado = true
        debug.sethook()
        local f = assert(io.open(saida, "w"))
        for src, t in pairs(hits) do
            local nome = normaliza(src)
            if nome then
                for linha, vezes in pairs(t) do
                    f:write(nome, "\t", linha, "\t", vezes, "\n")
                end
            end
        end
        f:close()
    end
    local exit = os.exit
    os.exit = function (...)
        grava()
        return exit(...)
    end
    M.guarda = setmetatable({}, {__gc = grava})   -- fim normal do programa
end

if arg and arg[0] and arg[0]:match("cobertura%.lua$") and arg[1] == "--gera" then
    atmos = require "atmos"
    require "atmos.lang.exec"
    local f = assert(io.open(arg[2]))
    local src = "(func (...) { " .. f:read("a") .. "\n})(...)"
    f:close()
    io.write(atm_to_lua(arg[2], src))
end

return M
