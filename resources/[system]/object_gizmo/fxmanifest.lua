fx_version 'cerulean'
game 'gta5'
lua54 'yes'

version '2.1.0'

client_scripts {
	'@vrp/lib/Utils.lua',
	"client/gizmo.lua",
	'client/test.lua',
	'client/hall_builder.lua'
}

shared_scripts {
	'@ox_lib/init.lua'
}

files {
	'locales/*.json',
	'client/dataview.lua',
}

server_scripts {
	'@vrp/lib/Utils.lua',
	'version.lua',
	'server/hall_builder.lua'
}

dependencies {
	'ox_lib',
	'vrp'
}