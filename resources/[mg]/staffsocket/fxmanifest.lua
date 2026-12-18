fx_version 'cerulean'
game 'gta5'

name        'staffsocket'
description 'HTTP socket'
author      'https://miguelldev.com/'
version     '1.0.0'

dependency 'vrp'

server_scripts {
  '@vrp/lib/Utils.lua',
  'config.lua',
  'server/main.lua',
}
