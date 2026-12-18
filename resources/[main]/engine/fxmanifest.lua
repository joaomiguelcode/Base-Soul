fx_version 'adamant'
game 'gta5'
lua54 'yes'

ui_page 'src/ui/build/index.html'

author 'proelias7 by Soul'
description 'sistema de combustivel para fivem'
version '1.0'

client_scripts {
    "src/client/*.lua",
}

server_scripts {
    "src/server/*.lua",
}

shared_script {
    "@vrp/lib/Utils.lua",
    "src/utils/*.lua",
    "config/*.lua",
}

files {
    'src/ui/build/*',
    'src/ui/build/**/*',
}
