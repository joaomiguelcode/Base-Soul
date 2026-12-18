
fx_version 'bodacious'
game 'gta5'
lua54 'yes'

client_scripts {
	"@vrp/lib/Utils.lua",
    '@ox_lib/init.lua',
	"client.lua",
}

server_scripts {
	"@vrp/lib/Utils.lua",
    "config.lua",
	"custom.lua",
	"server.lua",
}