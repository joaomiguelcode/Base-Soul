fx_version 'cerulean'
game 'gta5'

ui_page 'web-side/index.html'

shared_scripts {
    '@vrp/lib/Utils.lua',
    'config.lua'
}

client_scripts {
    '@vrp/config/Global.lua',
    '@vrp/config/Native.lua',
    '@vrp/config/Vehicle.lua',
    '@vrp/lib/Utils.lua',
    'client-side/core.lua'
}

server_scripts {
    '@vrp/lib/Utils.lua',
    '@vrp/config/Global.lua',
    '@vrp/config/Vehicle.lua',
    '@vrp/lib/Utils.lua',
    'server-side/core.lua'
}

files {
    'web-side/index.html',
    'web-side/style.css',
    'web-side/script.js'
}