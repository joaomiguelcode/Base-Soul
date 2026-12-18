fx_version "cerulean"
game "gta5"

ui_page "web/build/index.html"
files {
  "web/build/**",
}

shared_script {
  '@ox_lib/init.lua',
  '@vrp/lib/Utils.lua',
  'adapter/*.lua',
  'config/*.lua',
}

client_scripts {
  "client/*.lua"
}

server_scripts {
  "server/*.lua",
}

files {
  "stream/*.ytd"
}
