fx_version 'cerulean'
game 'gta5'

name 'manager'
dependencies {
    'vrp',
}
description 'Manager Soul'
author 'https://miguelldev.com/'
version '1.0.0'

ui_page 'web-side/build/index.html'

files {
    'web-side/build/*',
    'web-side/build/**/*'
}

client_scripts {
  '@vrp/lib/Utils.lua',
  'client/main.lua'
}

server_scripts {
  '@vrp/lib/Utils.lua',
  'server/main.lua'
}
