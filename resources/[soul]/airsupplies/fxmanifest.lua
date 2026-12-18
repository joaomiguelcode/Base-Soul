fx_version "bodacious"
game "gta5"

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}

client_scripts {
	"@vrp/lib/Utils.lua",
	"lib/client-lib.lua*",
	"client/*"
}
server_scripts {
	"@vrp/lib/Utils.lua",
	"lib/server-lib.lua*",
	"modules/*",
}
shared_scripts {
	"shared/*"
}