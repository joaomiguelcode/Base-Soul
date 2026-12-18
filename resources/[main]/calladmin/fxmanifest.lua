fx_version "adamant"
game "gta5"

ui_page "assets/web/index.html"

shared_scripts {
    "@vrp/lib/Utils.lua",
    "config.lua"
}

client_scripts {
    "assets/client.lua"
}

server_scripts {
    "assets/server.lua",
}

files {
    "assets/web/**/*.*"
}              
              