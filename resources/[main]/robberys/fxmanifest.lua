fx_version "bodacious"
game "gta5"
lua54 "yes"
shared_scripts {
	'shared/shared.lua'
}
client_scripts {
	"@vrp/config/Native.lua",
	"@vrp/lib/Utils.lua",
	"client-side/*"
}
server_scripts {
	"@vrp/config/Item.lua",
	"@vrp/lib/Utils.lua",
	"server-side/*"
}