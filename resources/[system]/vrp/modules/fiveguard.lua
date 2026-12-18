
ExecuteCommand("add_ace group.bypassPermGroup command allow")
ExecuteCommand("add_principal resource." .. GetCurrentResourceName() .. " group.bypassPermGroup")

local permissionsGroups = {
    ["Admin-1"] = {
--[[ AdminMenu ]]  --
        "AdminMenuAccess",
        "AnnouncementAccess",
        "ESPAccess",
        "ClearEntitiesAccess",
        "BanAndKickAccess",
        "GotoAndBringAccess",
        "VehicleAccess",
        "MiscAccess",
        "LogsAccess",
        "PlayerSelectorAccess",
        "BanListAndUnbanAccess",
        "ModelChangerAccess",
--[[ Client ]] --
        "BypassSpectate",
        "BypassGodMode",
        "BypassInvisible",
        "BypassStealOutfit",
        "BypassInfStamina",
        "BypassNoclip",
        "BypassSuperJump",
        "BypassFreecam",
        "BypassSpeedHack",
        "BypassTeleport",
        "BypassNightVision",
        "BypassThermalVision",
        "BypassOCR",
        "BypassNuiDevtools",
        "BypassBlacklistedTextures",
        "BlipsBypass",
        "BypassCbScanner",
--[[ Weapon ]] --
        "BypassWeaponDmgModifier",
        "BypassInfAmmo",
        "BypassNoReload",
        "BypassRapidFire",
--[[ Vehicle ]] --
        "BypassVehicleFixAndGodMode",
        "BypassVehicleHandlingEdit",
        "BypassVehicleModifier",
        "BypassBulletproofTires",
--[[ Blacklist ]] --
        "BypassModelChanger",
        "BypassWeaponBlacklist",
--[[ Misc ]] --
        "FGCommands",
        "BypassVPN",
        "BypassExplosion",
        "BypassClearTasks",
        "BypassParticle"
    },

    ["Admin-2"] = {
--[[ Client ]] --
        "BypassSpectate",
        "BypassGodMode",
        "BypassInvisible",
        "BypassStealOutfit",
        "BypassInfStamina",
        "BypassNoclip",
        "BypassSuperJump",
        "BypassFreecam",
        "BypassSpeedHack",
        "BypassTeleport",
        "BypassNightVision",
        "BypassThermalVision",
        "BypassOCR",
        "BypassNuiDevtools",
        "BypassBlacklistedTextures",
        "BlipsBypass",
        "BypassCbScanner",
--[[ Weapon ]] --
        "BypassWeaponDmgModifier",
        "BypassInfAmmo",
        "BypassNoReload",
        "BypassRapidFire",
--[[ Vehicle ]] --
        "BypassVehicleFixAndGodMode",
        "BypassVehicleHandlingEdit",
        "BypassVehicleModifier",
        "BypassBulletproofTires",
--[[ Blacklist ]] --
        "BypassModelChanger",
        "BypassWeaponBlacklist",
--[[ Misc ]] --
        "FGCommands",
        "BypassVPN",
        "BypassExplosion",
        "BypassClearTasks",
        "BypassParticle"
    }
}


for groupName, permissionsObject in pairs(permissionsGroups) do
    for _, permissionValue in ipairs(permissionsObject) do
        ExecuteCommand("add_ace group." .. groupName .. "_FgGroup " .. permissionValue .. " allow")
    end
end

function vRP.AddFiveGuardGroup(source, group)
    local identifier = GetPlayerIdentifier(source, 0)
    ExecuteCommand("add_principal identifier." .. identifier .. " group." .. group .. "_FGGroup")
    print("Permissão adicionada: " .. group .. " para ID:" .. vRP.Passport(source))
end

function vRP.RemoveFiveGuardGroup(source)
    local identifier = GetPlayerIdentifier(source, 0)
    ExecuteCommand("remove_principal identifier." .. identifier .. " group.admin_FGGroup")
    ExecuteCommand("remove_principal identifier." .. identifier .. " group.supporter_FGGroup")
    print("Permissões removidas para ID:" .. vRP.Passport(source))
end
