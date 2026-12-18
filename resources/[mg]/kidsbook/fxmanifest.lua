fx_version "bodacious"
author "https://miguelldev.com/"
game "gta5"
lua54 "yes"

ui_page "web/index.html"

client_scripts {
    "@vrp/lib/Utils.lua",
    "client/*"
}

server_scripts {
    "@vrp/lib/Utils.lua",
    "server/*"
}

files {
    "web/*"
}
