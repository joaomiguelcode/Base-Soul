fx_version "bodacious"
game "gta5"
lua54 "yes"
client_scripts {
	"@vrp/lib/Utils.lua",
	"metas-side/**/*"
}

files {
	"data/*",
	"metas-side/**/*"
}

data_file "WEAPONCOMPONENTSINFO_FILE" "data/weaponcomponents.meta"
data_file "WEAPON_METADATA_FILE" "data/weaponarchetypes.meta"

data_file "WEAPON_ANIMATIONS_FILE" "metas-side/extended/animations/*.meta"

data_file "WEAPONINFO_FILE" "metas-side/**/*.meta"

data_file "WEAPONINFO_FILE_PATCH" "metas-side/**/*.meta"
dependency '/assetpacks'