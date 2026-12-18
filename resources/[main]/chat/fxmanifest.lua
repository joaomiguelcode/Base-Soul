fx_version 'adamant'
game 'gta5'

ui_page 'web/build/index.html'

shared_scripts { '@vrp/lib/Utils.lua', 'definitions.lua', 'prefixes.lua', 'channelColors.lua' }

client_scripts { 'chatsCategory.lua', 'cl_chat.lua' }

server_scripts { '@vrp/lib/Utils.lua', 'sv_chat.lua' }

files { 'web/build/**/*', 'web/build/*' }