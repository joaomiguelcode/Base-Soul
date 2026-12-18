fx_version "bodacious"
game "gta5"
description 'DS-Homes'
version '1.0.0'
lua54 'yes'
author 'ruanjkzz'

ui_page 'web/build/index.html'
files {
    'web/build/index.html',
    'web/build/**/*',
    'locales/*.json',
    'foto-interiores/**/*'
}

shared_script {
    '@ox_lib/init.lua',
    '@vrp/lib/Utils.lua',
    'config/*.lua',
    	"@vrp/config/Vehicle.lua",
	"@vrp/config/Item.lua",
	"@vrp/lib/Utils.lua",
    'shared/*.lua',
}

client_scripts {
    "client/_index.lua",
    "client/modules/*.lua",
}

server_scripts {
    "server/_index.lua",
    "server/modules/*.lua",
}


escrow_ignore {
    'config/*.lua',
    'shared/*.lua',
    'locales/*.json',
}
