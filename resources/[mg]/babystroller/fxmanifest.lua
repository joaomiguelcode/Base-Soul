fx_version "bodacious"
author "https://miguelldev.com/"
game "gta5"
lua54 "yes"

ui_page "html/index.html"

client_scripts {
    "@vrp/lib/Utils.lua",
    "client/client.lua"
}

server_scripts {
    "@vrp/lib/Utils.lua",
    "server/server.lua"
}

files {
    "html/*",
}

data_file 'DLC_ITYP_REQUEST' 'stream/carrinhodebebe_by_joao.ytyp'
