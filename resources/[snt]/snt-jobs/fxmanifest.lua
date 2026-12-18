fx_version 'cerulean'
lua54 'yes'
game 'gta5'
author 'Albe <albe@snt.gg>'
dependency 'snt-core'

files {
    'web/*',
    'web/**/*',
    'config/interface.js'
}

shared_scripts {
    '@snt-core/lib/snt.lua',
    'config/agencies.lua',
    'config/bonuses.lua',
    'config/notify.lua'
}

server_scripts {
    '@snt-core/framework-server.lua',
    'config/*.lua',
    'src/server.lua'
}

client_scripts {
    '@snt-core/framework-client.lua',
    'src/client.lua',
    'src/profissions.lua'
}

escrow_ignore {
    '*.sql',
    'config/*',
    'web/*',
    'web/**/*',
    'src/profissions.lua'
}

ui_page 'web/ui.html'