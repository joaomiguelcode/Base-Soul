
fx_version 'cerulean'
game 'gta5'
author 'https://miguelldev.com/'
description 'Sistema de Corridas'
version '1.0.0'
lua54 'yes'

dependencies {
    'vrp',
    'oxmysql',
    'ox_lib'
}

shared_scripts {
    '@ox_lib/init.lua',
    '@vrp/lib/Utils.lua',
    'config.lua',
    'config_shop.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/race-database.lua',
    'server/race-cache.lua',
    'server/race-structure.lua',
    'server/race-main.lua'
}

client_scripts {
    'client/race-main.lua',
    'client/race-creation.lua',
    'client/race-types.lua',
    'client/race-system.lua'
}

ui_page 'web-side/dist/index.html'

files {
    'web-side/dist/index.html',
    'web-side/dist/**/*',
    'web-side/dist/gtav.jpg',
    'web-side/waypoint.html',
    'web-side/pin.svg',
    'sql/database.sql'
}