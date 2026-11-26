-- Tipos de carga do Bean Counters (Type Object): o que é comum a todas as
-- cargas de um tipo. Cada carga guarda uma referência ao seu tipo, e o layer
-- da imagem de cada tipo é criado uma vez por partida e compartilhado pelas
-- cargas (Flyweight).
--
--   img       imagem da carga (também é o nome do layer)
--   cafe      se o pinguim pode pegar
--   atingido  imagem do pinguim derrubado por esta carga (no café, o
--             pinguim com um saco a mais que a carga máxima)
local BASE = require("util.caminhos").IMGS .. "bean_counters/"

local CAFE = { img = BASE.."Coffe_bag.webp", cafe = true, atingido = BASE.."penguin6.webp" }

-- a ordem importa: a carga sorteia o tipo pela posição na lista
local TIPOS = {
    { img = BASE.."Anvil.webp",              cafe = false, atingido = BASE.."penguin_anvil.webp" },
    { img = BASE.."Flower_pot.webp",         cafe = false, atingido = BASE.."penguin_pot.webp" },
    CAFE,
    { img = BASE.."Fish_bean_counters.webp", cafe = false, atingido = BASE.."penguin_fish.webp" },
}
TIPOS.CAFE = CAFE           -- as pilhas da plataforma desenham sacos de café

return TIPOS
