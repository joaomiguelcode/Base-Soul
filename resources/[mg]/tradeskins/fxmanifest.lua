fx_version 'cerulean'
author 'https://miguelldev.com/'
game 'gta5'
lua54 'yes'

ui_page 'web-side/dist/index.html'

shared_scripts {
    '@vrp/lib/Utils.lua',
    'shared/config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/services/skins.lua',
    'server/services/trade.lua',
    'server/main.lua'
}

files {
    'web-side/dist/index.html',
    'web-side/dist/assets/*.js',
    'web-side/dist/assets/*.css',
    'web-side/dist/assets/*.woff',
    'web-side/dist/assets/*.woff2'
}
