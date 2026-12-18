fx_version "adamant"
game "gta5"
lua54 'yes'


shared_scripts {
   "@vrp/lib/Utils.lua",
   "config.lua",
   "utils.lua"
}

server_scripts {
   "server.lua",
}

client_scripts {
   "client.lua",
}

files {
   "nui/**/*",
}

escrow_ignore {
   'config.lua',
   'utils.lua'
}


ui_page "nui/index.html"
dependency '/assetpacks'