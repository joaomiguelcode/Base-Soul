fx_version 'cerulean'
game 'gta5'

ui_page 'web-side/dist/index.html'

client_scripts {
    '@vrp/lib/Utils.lua',
    'client-side/core.lua'
}

server_scripts {
    '@vrp/lib/Utils.lua',
    'server-side/core.lua'
}

files {
    'web-side/dist/index.html',
    'web-side/dist/assets/*.js',
    'web-side/dist/assets/*.css'
}