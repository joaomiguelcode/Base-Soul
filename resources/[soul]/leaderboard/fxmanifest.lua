fx_version "bodacious"
game "gta5"

ui_page_preload "yes"
ui_page "web-side/build/index.html"

shared_scripts {
	"config.lua"
}

client_scripts {
	"@vrp/lib/Utils.lua",
	"client-side/*"
}

server_scripts {
	"@vrp/lib/Utils.lua",
	"server-side/prepares.lua",
	"server-side/server.lua",
	"server-side/delivery.lua"
}

files {
	"web-side/build/*",
	"web-side/build/**/*"
}