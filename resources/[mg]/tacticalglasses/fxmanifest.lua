fx_version 'bodacious'
game 'gta5'
lua54 'yes'
author 'https://miguelldev.com/'

shared_script 'config/config.lua'

client_scripts {
    '@vrp/lib/Utils.lua',
    'client/main.lua',
}

server_scripts {
    '@vrp/lib/Utils.lua',
    'server/main.lua',
}
