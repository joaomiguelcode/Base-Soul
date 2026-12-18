fx_version "cerulean"
game "gta5"
author 'https://miguelldev.com/'
lua54 "yes"

shared_scripts {
    "@vrp/lib/Utils.lua",
    "config.lua",
}

client_scripts {
    "client/client.lua",
}

server_scripts {
    "server/server.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/css/style.css",
    "html/js/app.js",
}
