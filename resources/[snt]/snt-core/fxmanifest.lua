fx_version 'bodacious'
lua54 'yes'
game 'gta5'
author 'Albe <albe@snt.gg>'

files {
    'web/*',
    'web/**/*',
    'lib/snt.lua'
}

shared_scripts 'lib/snt.lua'

server_scripts {
    'framework-server.lua',
    'src/_server.lua'
}

client_scripts {
    'framework-client.lua',
    'src/_client.lua'
}

ui_page 'web/ui.html'

