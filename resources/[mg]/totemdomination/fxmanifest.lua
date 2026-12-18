fx_version 'cerulean'
game 'gta5'
author 'https://miguelldev.com/'
description 'Sistema de Dominação de Totem'
version '1.0.0'
lua54 'yes'

ui_page 'web/index.html'

shared_scripts {
    '@vrp/lib/Utils.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

files {
    'web/index.html',
    'web/style.css',
    'web/script.js',
    'web/fonts/geist-latin-400-normal.woff2',
    'web/fonts/geist-latin-700-normal.woff2'
}
