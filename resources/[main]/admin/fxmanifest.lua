fx_version 'bodacious'
game 'gta5'
lua54 'yes'



client_scripts {
    "@vrp/config/Native.lua",
    "@vrp/config/Vehicle.lua",
    "@vrp/lib/Utils.lua",
    "client-side/**"
}

server_scripts {
    "@vrp/config/Groups.lua",
    "@vrp/config/Item.lua",
    "@vrp/config/Vehicle.lua",
    "@vrp/lib/Utils.lua",
    "server-side/**"
}

shared_scripts {
    '@ox_lib/init.lua',
}

