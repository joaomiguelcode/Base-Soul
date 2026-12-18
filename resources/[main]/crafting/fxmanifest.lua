
fx_version "bodacious"
game "gta5"
lua54 "yes"

shared_scripts {
	"shared/config.lua",
}

-- Bibliotecas do VRP
client_script '@vrp/lib/Utils.lua'
server_script '@vrp/lib/Utils.lua'

-- Configuração dos itens
server_scripts {
    "@vrp/config/Item.lua",
}

-- Definindo o protocolo do NUI e a página principal
nui_protocol 'https'
ui_page "web-side/dist/index.html"

files {
    "web-side/dist/index.html",
    "web-side/dist/assets/*"
}

-- Scripts do cliente
client_scripts { "client-side/client.lua" }



-- Scripts do servidor
server_scripts {
    "server-side/Webhooks.lua",
    "server-side/itens.lua",
    "server-side/s_menu.lua",
    "server-side/core.lua",
    "server-side/production_slots.lua",
    "server-side/time_upgrades.lua"
}

-- Se você estiver usando a função 'require' para importar o Webhooks.lua no código
-- (No server-side/core.lua ou outros scripts, adicione 'require("Webhooks")')
