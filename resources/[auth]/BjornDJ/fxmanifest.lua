fx_version "cerulean"
game "gta5"
lua54 "yes"
version "1.0.0"
author "Bjorn - bjorn_01"
name "Bjorn Store | Todos os direitos reservados ©"
description "Loja: https://discord.gg/PJRRHQtavX"


license "PE5G7ZVHGWJOOB9IDOVRJ2EGYBV918"


ui_page "ui/index.html"

shared_scripts {
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Utils.lua",
	"bridge/*.lua",
    "config.lua",
}

client_scripts {
    "client/*.lua",
}

server_scripts {
    "server/*.lua",
}

files {
    "ui/index.html",
    "ui/script.js",
    "ui/styles.css",
    "ui/images/*"
}

escrow_ignore {
    "bridge/**/*",
    "config.lua"
}

dependency "xsound"