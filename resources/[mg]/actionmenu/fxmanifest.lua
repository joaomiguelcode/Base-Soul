fx_version 'cerulean'
game 'gta5'
author 'https://miguelldev.com/'
description 'Sistema de Escalação'
version '1.0.0'
lua54 'yes'

dependencies {
    'vrp',
    'oxmysql',
    'ox_lib',
    'pma-voice',
}

shared_scripts {
    '@ox_lib/init.lua',
    '@vrp/lib/Utils.lua',
    'config.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/database.lua',
    'server/main.lua'
}

client_scripts {
    'client/main.lua'
}

ui_page 'web-side/dist/index.html'

files {
    'web-side/dist/index.html',
    'web-side/dist/**/*',
    'sql/indexes.sql'
}
