fx_version 'cerulean'
game 'gta5'
lua54 'yes'

description 'Soul Wardrobe'

dependencies {
    'vrp',
    'oxmysql'
}

shared_scripts {
    '@vrp/lib/Utils.lua',
    'config.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}
