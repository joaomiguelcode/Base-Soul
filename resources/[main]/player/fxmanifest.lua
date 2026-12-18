
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

client_script '@ox_lib/init.lua'

client_scripts {
	"@vrp/config/Native.lua",
	"@PolyZone/client.lua",
	"@vrp/lib/Utils.lua",
	"client-side/*"
}



server_scripts {
	"@vrp/config/Item.lua",
	"@vrp/lib/Utils.lua",
	"server-side/*",
}              

files {
	"web/*"
}

ui_page "web/index.html"