fx_version "bodacious"
game "gta5"
lua54 "yes"
version "1.6.1"
author "ImagicTheCat"
creative_network "yes"

client_scripts {
	"config/Global.lua",
	"config/Groups.lua",
	"config/Item.lua",
	"config/Native.lua",
	"config/Vehicle.lua",
	"lib/Utils.lua",
	"client/base.lua",
	"client/gui.lua",
	"client/iplloader.lua",
	"client/noclip.lua",
	"client/objects.lua",
	"client/playanim.lua",
	"client/player.lua",
	"client/vehicles.lua",
    "client/baseevents.lua"
}

server_scripts {
	"config/*",
	"lib/Utils.lua",
	"modules/vrp.lua",
	"modules/misc.lua",
	"modules/base.lua",
	"modules/drugs.lua",
	"modules/groups.lua",
	"modules/identity.lua",
	"modules/breve.lua",
	"modules/titulo_eleitor.lua",
	"modules/carteira_oab.lua",
	"modules/carteira_porte.lua",
	"modules/inventory.lua",
	"modules/money.lua",
	"modules/party.lua",
	"modules/rolepass.lua",
	"modules/player.lua",
	"modules/prepare.lua",
	"modules/queue.lua",
	"modules/vehicles.lua",
	"modules/serial.lua",
	"modules/misc.lua",
	"modules/salary.lua",
	"modules/policecoins.lua",
	"modules/bombeirocoins.lua",
	"modules/paramediccoins.lua",
	"modules/racecoins.lua",
    "misc/*.lua",
	"modules/Webhooks.lua"
}

files {
	"lib/*",
}