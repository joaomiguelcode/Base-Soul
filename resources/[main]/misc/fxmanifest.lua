fx_version 'adamant' 
game 'gta5'
lua54 'yes'

author 'anticl'
description 'Anticl'
version '4.0'

ui_page 'src/interface/index.html'

dependencies {
    'ox_lib',
    'oxmysql',
}

shared_script '@ox_lib/init.lua'


client_scripts {
    "@PolyZone/client.lua",
    "src/scripts/**/client/*",
}

server_scripts {
    "@vrp/config/Item.lua",
    "src/scripts/**/server/*",
}

shared_script {
    "@vrp/lib/Utils.lua",
    "src/utils/*.lua",
    "config/*.lua",
}

files {
    'src/interface/*',
    'src/interface/**/*',
    'src/interface/**/**/*',
}