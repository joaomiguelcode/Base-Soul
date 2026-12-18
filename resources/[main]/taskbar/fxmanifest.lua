fx_version "adamant"
game "gta5"

server_scripts {
   "@vrp/lib/Utils.lua",
   "server/main.lua",
}

client_scripts {
   "@vrp/lib/Utils.lua",
   "client/main.lua"
}

files {
   "web/**/*",
}

ui_page "web/index.html"