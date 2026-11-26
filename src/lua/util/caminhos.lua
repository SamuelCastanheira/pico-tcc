-- Caminho das imagens do jogo, calculado a partir da posição deste arquivo
-- (src/<versão>/util/), e não da pasta de onde o jogo foi chamado: assim o
-- jogo roda de qualquer pasta. As duas versões têm este mesmo arquivo.
local fonte = debug.getinfo(1, "S").source:gsub("^@", "")
local pasta = fonte:match("^(.*)/[^/]*$") or "."

return {
    IMGS = pasta .. "/../../../assets/imgs/",
}
