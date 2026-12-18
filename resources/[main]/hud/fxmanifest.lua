fx_version 'adamant'
game {'gta5'}

client_scripts {
	"@vrp/config/Native.lua",
	"@vrp/config/Item.lua",
	"@vrp/lib/Utils.lua",
    "config/config.lua",
	"client-side/*",
}

server_scripts {
	"@vrp/lib/Utils.lua",
	"server-side/*",
}

files {
	'web-side/build/**/*'
}

ui_page "web-side/build/index.html"
