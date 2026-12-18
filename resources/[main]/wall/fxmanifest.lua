game "gta5"
fx_version "cerulean"
lua54 "yes"
version "1.0.3"
author "swervin_"
description "A simple script that allows you view all players in the server."

ui_page "web-side/index.html"

server_scripts {
    "@vrp/lib/Utils.lua",
    "server/*"
}

client_scripts {
    "@vrp/lib/Utils.lua",
    "client/*"
}

files {
    "web-side/*"
}