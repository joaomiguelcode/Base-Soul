
fx_version 'bodacious'
game 'gta5'
lua54 ''
author 'Lucca. (luccathereal) & Jax'
description 'https://discord.gg/4YDS7mW6UE'
version '1.0.1'
ui_page 'ui/ui.html'
files {
    'ui/*',
    'ui/fontes/*'
}
server_scripts {
	"webhooks.lua",  --- COLOCA SEMPRE COMO O PRIMEIRO
	"@vrp/lib/Utils.lua",
	"config.lua",
	"server.lua",
	"infos.lua",
}
client_scripts {
	"@vrp/lib/Utils.lua",
	"config.lua",
	"client.lua",
}