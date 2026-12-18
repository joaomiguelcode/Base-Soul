fx_version 'bodacious'
game 'gta5'
author 'https://miguelldev.com/'
description 'Sistema de Totem de Vendas'
version '1.0.0'
lua54 'yes'

dependencies {
    'vrp',
    'oxmysql',
    'ox_lib',
}

shared_scripts {
    '@ox_lib/init.lua',
    '@vrp/lib/Utils.lua',
    'config.lua'
}

server_scripts {
    '@vrp/config/Item.lua',
    '@oxmysql/lib/MySQL.lua',
    'server/database.lua',
    'server/cache.lua',
    'server/restaurants.lua',
    'server/totem.lua',
    'server/main.lua',
}

client_scripts {
    'client/main.lua',
    'client/totem.lua'
}

ui_page 'web-side/dist/index.html'

files {
    'web-side/dist/index.html',
    'web-side/dist/**/*',
    'sql/database.sql',
    'stream/*'
}

data_file 'DLC_ITYP_REQUEST' 'stream/tiutoxico_totens.ytyp'

-- install 'sql/database.sql'
