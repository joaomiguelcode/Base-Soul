
fx_version 'adamant' 
games { 'gta5' }

client_scripts {
	"@vrp/lib/Utils.lua",
	"NativeUI.lua",
	'config.lua',
	'client.lua'
}

server_script {
	"@vrp/lib/Utils.lua",
	'config.lua',
	"server.lua"
}