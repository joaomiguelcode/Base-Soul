fx_version "cerulean"
game "gta5"
lua54 "yes"

files {
  "web/**",
  "stream/psk_urna.ydr",
  "stream/psk_urna.ytyp"
}

data_file "DLC_ITYP_REQUEST" "stream/psk_urna.ytyp"

ui_page "web/index.html"

shared_scripts {
  "@ox_lib/init.lua",
  "shared/*.lua"
}

client_scripts {
  "@vrp/config/Native.lua",
  "@vrp/config/Vehicle.lua",
  "@vrp/lib/Utils.lua",
  "client-side/*.lua"
}

server_scripts {
  "@vrp/config/Groups.lua",
  "@vrp/config/Item.lua",
  "@vrp/config/Vehicle.lua",
  "@vrp/lib/Utils.lua",
  "server-side/*.lua"
}