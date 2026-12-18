-----------------------------------------------------------------------------------------------------------------------------------------
-- SUPPLY
-----------------------------------------------------------------------------------------------------------------------------------------
Supply = {}
Supply.Time = 1500

Supply.autoStarts = {
    ["14:00"] = "melee_event",
    ["15:00"] = "pistol_event",
    ["16:00"] = "smg_event",
    ["17:00"] = "rifle_event",
    ["18:00"] = "pistol_event",
    ["19:00"] = "smg_event",
    ["20:00"] = "melee_event",
    ["21:00"] = "rifle_event",
    ["22:00"] = "smg_event",
    ["23:00"] = "melee_event",
    ["00:00"] = "pistol_event",
    ["01:00"] = "smg_event",
    ["02:00"] = "rifle_event",
    ["03:00"] = "smg_event",
}

Supply.Properties = {
    ["airSupply"] = {
        coords = nil
    },
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONFIG
-----------------------------------------------------------------------------------------------------------------------------------------
Supply.eventsType = {
    ["melee_event"] ={
        name = "Armas Brancas",
        color = {255, 255, 0},
        weapons = {
            ["WEAPON_KNIFE"] = true,
            ["WEAPON_POOLCUE"] = true,
            ["WEAPON_HATCHET"] = true,
            ["WEAPON_BAT"] = true,
            ["WEAPON_KATANA"] = true,
            ["WEAPON_THERMAL"] = true,
            ["WEAPON_FROST"] = true,
            ["WEAPON_KARAMBIT"] = true,
            ["WEAPON_BATTLEAXE"] = true,
            ["WEAPON_CROWBAR"] = true,
            ["WEAPON_GOLFCLUB"] = true,
            ["WEAPON_HAMMER"] = true,
            ["WEAPON_MACHETE"] = true,
            ["WEAPON_STONE_HATCHET"] = true,
            ["WEAPON_WRENCH"] = true,
            ["WEAPON_KNUCKLE"] = true,
            ["WEAPON_FLASHLIGHT"] = true,
            ["WEAPON_NIGHTSTICK"] = true,
            ["WEAPON_BOTTLE"] = true,
            ["WEAPON_DAGGER"] = true,
            ["WEAPON_SWITCHBLADE"] = true,
        }
    },
    ["pistol_event"] ={
        name = "Pistola",
        color = {0, 0, 255},
        weapons = {
            ["WEAPON_PISTOL_MK2"] = true,
            ["WEAPON_COMBATPISTOL"] = true,
        }
    },
    ["smg_event"] ={
        name = "Submetralhadoras",
        color = {0, 255, 0},
        weapons = {
            ["WEAPON_SMG"] = true,
            ["WEAPON_SMG_MK2"] = true,
            ["WEAPON_ASSAULTSMG"] = true,
            ["WEAPON_MACHINEPISTOL"] = true,
            ["WEAPON_APPISTOL"] = true,
            ["WEAPON_GLOCK"] = true,
        }
    },
    ["rifle_event"] ={
        name = "Fuzils",
        color = {255, 0, 0},
        weapons = {
            ["WEAPON_SPECIALCARBINE_MK2"] = true,
            ["WEAPON_ASSAULTRIFLE_MK2"] = true,
            ["WEAPON_TACTICALRIFLE"] = true,
            ["WEAPON_CARBINERIFLE_MK2"] = true,
            ["WEAPON_FAL_VANILA"] = true,
        }
    },
}

for _, ev in pairs(Supply.eventsType) do
	local weapons = ev.weapons
	if weapons then
		local byHash = {}
		for name, allowed in pairs(weapons) do
			if type(name) == "string" and allowed then
				byHash[GetHashKey(name)] = true
			end
		end
		for h, allowed in pairs(byHash) do
			weapons[h] = allowed
		end
	end
end

Supply.Config = {
    ["airSupply"] = {
        ["eventName"] = {"common:airsupply:client:start", "common:airsupply:client:stop"},
        ["positions"] = {
            { coords = vec4(-1514.54,4659.88,32.1,155.91) },
            { coords = vec4(3798.14,4462.33,5.14,274.97) },
            { coords = vec4(97.24,6916.8,20.96,124.73) },
            { coords = vec4(2217.83,2068.62,132.49,34.02) },
            { coords = vec4(1590.64,-1838.62,94.85,107.72) },
            -- { coords = vec4(2855.6,4632.77,48.88,286.3) },      
            { coords = vec4(2335.63,5182.73,54.69,48.19) },     
        },
        ["rewards"] = {

            ['melee_event'] = {
                { item = "DarkSoul", amount = 50 },
                { item = "dollars2", amount = 200000 },
            },

            ['pistol_event'] = {
                { item = "DarkSoul", amount = 50 },
                { item = "dollars2", amount = 300000 },
                { item = "WEAPON_PISTOL_MK2", amount = 3 },
                { item = "WEAPON_PISTOL_AMMO", amount = 300 },
            },

            ['smg_event'] = {
                { item = "DarkSoul", amount = 50 },
                { item = "dollars2", amount = 400000 },
                { item = "WEAPON_SMG_MK2", amount = 2 },
                { item = "WEAPON_SMG_AMMO", amount = 300 },
            },

            ['rifle_event'] = {
                { item = "DarkSoul", amount = 50 },
                { item = "dollars2", amount = 500000 },
                { item = "WEAPON_SPECIALCARBINE_MK2", amount = 2 },
                { item = "WEAPON_RIFLE_AMMO", amount = 300 },
            },
        },
    },
}