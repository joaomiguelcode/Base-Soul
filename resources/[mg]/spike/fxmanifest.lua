fx_version "cerulean"
game "gta5"
lua54 "yes"

author "https://miguelldev.com/"
name "Spike"
description "Sistema de faixa de espinhos para policia"
version "1.0.0"

shared_scripts {
    "config.lua",
}

client_scripts {
    "@vrp/lib/Utils.lua",
    "client/main.lua",
}

server_scripts {
    "@vrp/lib/Utils.lua",
    "server/main.lua",
}
