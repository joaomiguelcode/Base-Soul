fx_version 'adamant'
game 'gta5'

author 'Nolis'

client_scripts {
    '@vrp/config/Native.lua',
    '@vrp/lib/Utils.lua',
    'client.lua'
}

server_scripts {
    '@vrp/config/Groups.lua',
    '@vrp/lib/Utils.lua',
    'server.lua'
}


escrow_ignore {
    'client.lua',
    'server.lua'
}

-- Use Lua 5.4
lua54 'yes'
dependency '/assetpacks'