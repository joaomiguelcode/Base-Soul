
fx_version 'cerulean'
game 'gta5'

author 'Danzo'
description 'Advanced Drone - Made by Danzo - Discord: https://discord.gg/8nFqCR4xVC - Adaptado para VRP'
version '1.1.6'

shared_scripts {
	"@vrp/lib/Utils.lua",
	"config.lua",
}

dependency 'vrp'

client_scripts {
	"@vrp/lib/Utils.lua",
	'client/functions.lua',
	'client/client.lua',
}

server_scripts {
	"@vrp/lib/Utils.lua",
	'@mysql-async/lib/MySQL.lua',
	'@oxmysql/lib/MySQL.lua',
	'server/server.lua',
}

escrow_ignore {
	'config.lua',
	'client/client.lua',
	'server/server.lua',
	'stream/ch_prop_casino_drone_02a.yft',
}

ui_page 'html/index.html'

files {
	'html/**/**',
}

lua54 'yes'
dependency '/assetpacks'