fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'lights'
author 'https://miguelldev.com/'
description 'Painel de Luzes'
version '1.0.0'

dependencies {
	'vrp',
}

shared_scripts {
	'@vrp/lib/Utils.lua',
	'config.lua',
}

client_scripts {
	'client.lua',
}

server_scripts {
	'server.lua',
}

ui_page 'nui/index.html'

files {
	'nui/index.html',
	'nui/style.css',
	'nui/script.js',
	'nui/images/*.png',
	'nui/images/*.svg',
}


data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_dream_of_lights.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_light_little_color_pack.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/bzzz_light_stage.ytyp'