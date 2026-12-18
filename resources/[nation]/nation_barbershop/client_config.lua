_IsControlJustPressed = IsControlJustPressed
function IsControlJustPressed(...)
    if LocalPlayer.state.inEvent then
        return false
    else
        return _IsControlJustPressed(...)
    end
end

_RegisterCommand = RegisterCommand
function RegisterCommand(command, callback)
    _RegisterCommand(command, function(...)
        if not LocalPlayer.state.inEvent then
            return callback(...)
        end
    end)
end

local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
func = Tunnel.getInterface("nation_barbershop")
fclient = {}
Tunnel.bindInterface("nation_barbershop", fclient)


startCharLooping = false

---------------------------------------------------------------------------
-----------------------ANIMAÇÃO DE PARADO---------------------------
---------------------------------------------------------------------------

function LoadAnim(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Wait(10)
    end
end

function freezeAnim(dict, anim, flag, keep)
    if not keep then
        ClearPedTasks(PlayerPedId())
    end
    LoadAnim(dict)
    TaskPlayAnim(PlayerPedId(), dict, anim, 2.0, 2.0, -1, flag or 1, 0, false, false, false)
    RemoveAnimDict(dict)
end






---------------------------------------------------------------------------
-----------------------CÂMERAS--------------------------
---------------------------------------------------------------------------

local cameras = {
    body = { coords = vec3(0.0, 1.0, 0.15), bone = "IK_Head" }, 
    head = { coords = vec3(0.0, 0.6, 0.15), bone = "IK_Head" },
    eye = { coords = vec3(0.0, 0.45, 0.05), bone = "IK_Head" },
    mouth = { coords = vec3(0.0, 0.45, -0.05), bone = "IK_Head" },
    chest = { coords = vec3(0.0, 1.0, 0.4), bone = "BONETAG_SPINE3" }, 
}


componentCams = {
    ["chestHair"] = "chest",
    ["hair"] = "head",
    ["facialHair"] = "head",
    ["blush"] = "head",
    ["lipstick"] = "mouth",
    ["makeup"] = "head",
    ["eyes"] = "eye",
    ["bodyBlemishes"] = "chest",
    ["addBodyBlemishes"] = "chest",
    ["complexion"] = "head",
    ["blemishes"] = "head",
    ["sunDamage"] = "head",
    ["freckles"] = "head",
    ["ageing"] = "head",
}


local barberClothes = {
    [GetHashKey("mp_m_freemode_01")] = {
        ["bodyArmors"] = { 0, 0, 0 },
        ["torsos"] = { 15, 0, 2 },
        ["undershirts"] = { 15, 0, 2 },
        ["tops"] = { 15, 0, 2 },
        ["decals"] = { 0,0,0 },
    },

    [GetHashKey("mp_f_freemode_01")] = {
        ["bodyArmors"] = { 0, 0, 0 },
        ["torsos"] = { 15, 0, 2 },
        ["undershirts"] = { 14, 0, 2 },
        ["tops"] = { 15, 0, 2 },
        ["decals"] = { 0,0,0 },
    },
}

local activeCam

function interpCamera(cameraName)
    if cameras[cameraName] and cameraName ~= activeCam then
        local ped = PlayerPedId()
        if cameraName == "chest" then
            local model = GetEntityModel(ped)
            setClothes(barberClothes[model] or {})
        elseif activeCam == "chest" then
            setClothes(myClothes)
        end
        activeCam = cameraName
        local cam = cameras[cameraName]
        local bone = GetEntityBoneIndexByName(ped, cam.bone)
        local boneCoords = GetWorldPositionOfEntityBone(ped, bone)
        local coord = GetOffsetFromEntityInWorldCoords(ped,cam.coords.x, cam.coords.y, 0.0)
        local tempCam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coord.x, coord.y, cam.coords.z + boneCoords.z, 0,0,0, 50.0)
        SetCamActive(tempCam, true)
        SetCamActiveWithInterp(tempCam, fixedCam, 600, true, true)
        PointCamAtCoord(tempCam, boneCoords)
        if cam.f then cam.f() end
        maxCamHeading = GetEntityHeading(ped)
        CreateThread(function()
            Wait(600)
            DestroyCam(fixedCam)
            fixedCam = tempCam
        end)
    end
end


maxCamHeading = 0
function changeCamRotation(increase)
    local amount = 5
    if increase then amount = -amount end
    maxCamHeading = maxCamHeading + amount
    if maxCamHeading < 0 then maxCamHeading = f(360 - maxCamHeading) elseif maxCamHeading > 360 then maxCamHeading = f(0 + maxCamHeading) end
    local ped = PlayerPedId()
    local currentHeading = GetEntityHeading(ped)
    SetEntityHeading(ped, maxCamHeading)
    local cam = cameras[activeCam]
    local bone = GetEntityBoneIndexByName(ped, cam.bone)
    local boneCoords = GetWorldPositionOfEntityBone(ped, bone)
    local coord = GetOffsetFromEntityInWorldCoords(ped,cam.coords.x, cam.coords.y, 0.0)
    local tempCam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coord.x, coord.y, cam.coords.z + boneCoords.z, 0,0,0, 50.0)
    SetCamActive(tempCam, true)
    SetCamActiveWithInterp(tempCam, fixedCam, 0, true, true)
    PointCamAtCoord(tempCam, boneCoords)
    SetEntityHeading(ped, currentHeading)
    CreateThread(function()
        Wait(1)
        DestroyCam(fixedCam)
        fixedCam = tempCam
    end)
end



function createCamera()
    local ped = PlayerPedId()
    local groundCam = CreateCam("DEFAULT_SCRIPTED_CAMERA")
    AttachCamToEntity(groundCam, ped, 0.0, -1.5, 0.0)
    SetCamActive(groundCam, true)
    RenderScriptCams(true, false, 1, true, true)
    activeCam = "body"
    local cam = cameras[activeCam]
    local bone = GetEntityBoneIndexByName(ped, cam.bone)
    local boneCoords = GetWorldPositionOfEntityBone(ped, bone)
    local coord = GetOffsetFromEntityInWorldCoords(ped,cam.coords.x, cam.coords.y, 0.0)
    fixedCam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coord.x, coord.y, cam.coords.z + boneCoords.z, 0,0,0, 50.0)
    PointCamAtCoord(fixedCam, boneCoords)
    SetCamActive(fixedCam, true)
    SetCamActiveWithInterp(fixedCam, groundCam, 1000, true, true)
    if cam.f then cam.f() end
    maxCamHeading = GetEntityHeading(ped)
    CreateThread(function()
        Wait(1000)
        DestroyCam(groundCam)
    end)
end






getPopupText = function(total) -- TEXTO QUE VAI APARECER NO POPUP NA HORA DE COMPRAR
    return "você deseja pagar o valor de $ <b>"..format(total or 0).."</b> ?"
end




function teleport(ply,x, y, z)
    if type(x) == "vector3" then
        x,y,z = table.unpack(x)
    end
    FreezeEntityPosition(ply, true)
    SetEntityCoords(ply, x + 0.0001, y + 0.0001, z + 0.0001, 1, 0, 0, 1)
    while not HasCollisionLoadedAroundEntity(ply) do
        FreezeEntityPosition(ply, true)
        SetEntityCoords(ply, x + 0.0001, y + 0.0001, z + 0.0001, 1, 0, 0, 1)
        RequestCollisionAtCoord(x, y, z)
        Wait(500)
    end
    SetEntityCoords(ply, x + 0.0001, y + 0.0001, z + 0.0001, 1, 0, 0, 1)
    FreezeEntityPosition(ply, false)
    Wait(1000)
end



-- vRP desta base nao possui getWeapons/giveWeapons no client: helpers locais
local WEAPON_LIST = {
    "WEAPON_KNIFE","WEAPON_NIGHTSTICK","WEAPON_HAMMER","WEAPON_BAT","WEAPON_CROWBAR","WEAPON_GOLFCLUB","WEAPON_BOTTLE","WEAPON_DAGGER","WEAPON_HATCHET","WEAPON_KNUCKLE","WEAPON_MACHETE","WEAPON_FLASHLIGHT","WEAPON_SWITCHBLADE","WEAPON_POOLCUE","WEAPON_WRENCH","WEAPON_BATTLEAXE",
    "WEAPON_PISTOL","WEAPON_PISTOL_MK2","WEAPON_COMBATPISTOL","WEAPON_APPISTOL","WEAPON_STUNGUN","WEAPON_PISTOL50","WEAPON_SNSPISTOL","WEAPON_SNSPISTOL_MK2","WEAPON_HEAVYPISTOL","WEAPON_VINTAGEPISTOL","WEAPON_REVOLVER","WEAPON_REVOLVER_MK2","WEAPON_DOUBLEACTION","WEAPON_CERAMICPISTOL","WEAPON_NAVYREVOLVER","WEAPON_GADGETPISTOL","WEAPON_FLAREGUN",
    "WEAPON_MICROSMG","WEAPON_SMG","WEAPON_SMG_MK2","WEAPON_ASSAULTSMG","WEAPON_COMBATPDW","WEAPON_MACHINEPISTOL","WEAPON_MINISMG","WEAPON_GUSENBERG","WEAPON_MG","WEAPON_COMBATMG","WEAPON_COMBATMG_MK2",
    "WEAPON_PUMPSHOTGUN","WEAPON_PUMPSHOTGUN_MK2","WEAPON_SAWNOFFSHOTGUN","WEAPON_ASSAULTSHOTGUN","WEAPON_BULLPUPSHOTGUN","WEAPON_HEAVYSHOTGUN","WEAPON_DBSHOTGUN","WEAPON_AUTOSHOTGUN","WEAPON_COMBATSHOTGUN",
    "WEAPON_ASSAULTRIFLE","WEAPON_ASSAULTRIFLE_MK2","WEAPON_CARBINERIFLE","WEAPON_CARBINERIFLE_MK2","WEAPON_ADVANCEDRIFLE","WEAPON_SPECIALCARBINE","WEAPON_SPECIALCARBINE_MK2","WEAPON_BULLPUPRIFLE","WEAPON_BULLPUPRIFLE_MK2","WEAPON_COMPACTRIFLE","WEAPON_MILITARYRIFLE","WEAPON_HEAVYRIFLE","WEAPON_TACTICALRIFLE",
    "WEAPON_SNIPERRIFLE","WEAPON_HEAVYSNIPER","WEAPON_HEAVYSNIPER_MK2","WEAPON_MARKSMANRIFLE","WEAPON_MARKSMANRIFLE_MK2","WEAPON_MUSKET",
    "WEAPON_PETROLCAN","WEAPON_FIREEXTINGUISHER","WEAPON_PARACHUTE"
}

local function getPedWeapons(ped)
    local list = {}
    for _, name in ipairs(WEAPON_LIST) do
        local hash = GetHashKey(name)
        if HasPedGotWeapon(ped, hash, false) then
            list[name] = { ammo = GetAmmoInPedWeapon(ped, hash) }
        end
    end
    return list
end

local function givePedWeapons(ped, weapons)
    for name, data in pairs(weapons or {}) do
        GiveWeaponToPed(ped, GetHashKey(name), (data and data.ammo) or 0, false, false)
    end
end

function setGender(gender)    
    local model = "mp_m_freemode_01"
    if gender == "female" then
        model = "mp_f_freemode_01"
    elseif gender ~= "male" then
        model = gender
    end
    RequestModel(model)
    while not HasModelLoaded(model) do
        Citizen.Wait(100)   
    end
    local ped = PlayerPedId()
    local currentHealth, currentMaxHealth, currentArmour = GetEntityHealth(ped), GetPedMaxHealth(ped), GetPedArmour(ped)
    local weapons = getPedWeapons(ped)
    SetPlayerModel(PlayerId(), model)
    ped = PlayerPedId()
    SetPedMaxHealth(ped, currentMaxHealth) -- setar vida maxima 
    SetEntityHealth(ped, currentHealth)
    SetPedArmour(ped, currentArmour)
    givePedWeapons(ped, weapons)
end

function parseFloat(num)
    local n = tonumber(num..".0")
    if not n then n = tonumber(num) or num end
    return n
end

function f(num)
    local n = parseFloat(string.format("%.2f", tostring(num)))
    return n
end

function format(n)
	local left,num,right = string.match(n,'^([^%d]*%d)(%d*)(.-)$')
	return left..(num:reverse():gsub('(%d%d%d)','%1.'):reverse())..right
end

----------------------------------------------------------------------------
----------------------------------------------------------------------------
----------------------------------------------------------------------------

local barberShops = {
    [1] = { coords = vec3(-34.89,-150.09,57.09), perm = nil },
    [2] = { coords = vec3(1210.24,-474.85,66.22) },
    [3] = { coords = vec3(-281.05,6227.46,31.73) },
    [4] = { coords = vec3(-814.62,-182.79,37.57) },
    [5] = { coords = vec3(137.85,-1710.83,29.3) },
    [6] = { coords = vec3(1934.55,3730.16,32.86) },
    [7] = { coords = vec3(-1284.31,-1119.68,7.01) },
    [8] = { coords = vec3(88.08,-350.88,98.0) },
    [9] = { coords = vec3(-2016.5,738.15,164.12) },
    [10] = { coords = vec3(1340.23,-1435.56,71.56) },
    [12] = { coords = vec3(762.64,396.6,139.68) },
    [13] = { coords = vec3(-27.17,2737.1,73.58) },
    [14] = { coords = vec3( -1498.27,859.48,181.59) },
    [15 ] = { coords = vec3(-544.15,-2392.87,18.16) },
    [16] = { coords = vec3(-776.46,793.05,214.53) }, -- MUNI04 SOLICITADO POR BEKA
    [17] = { coords = vec3(1474.95,104.41,164.03) }, -- ARMA05 SOLICITADO POR BEKA
    [18] = { coords = vec3(-304.6,1601.7,347.27) }, -- Arma03 SOLICITADO POR BEKA
    [19] = { coords = vec3(1340.21,-1435.58,71.56) }, -- Arma02 SOLICITADO POR BEKA
    [21] = { coords = vec3(-604.16,-916.15,23.81) }, -- Jornal
    [22] = { coords = vec3(2550.15,2411.94,53.85) }, -- MUNI06 SOLICITADO POR BEKA
    [23] = { coords = vec3(853.23,-2381.28,30.35) }, -- DROGA06 SOLICITADO POR BEKA
    [24] = { coords = vec3(175.98,1712.01,227.39) }, -- DROGA02 SOLICITADO POR BEKA 
    [25] = { coords = vec3(732.93,-1017.07,5.26) }, -- Desmanche01 SOLICITADO POR BEKA
    [26] = { coords = vec3(-266.1,-736.07,125.23) }, -- Frank SOLICITADO BONES  
    [27] = { coords = vec3(-3673.78,3887.33,19.97) }, -- CUPULA
    [28] = { coords = vec3(-1030.03,-1474.25,10.75) }, -- Contrabando03
    [31] = { coords = vec3(344.91,834.48,201.37) }, -- Crestview
    [32] = { coords = vec3(-1262.65,4448.69,34.42) }, -- hydrusmountain
    [33] = { coords = vec3(1120.7,-4506.02,11.27) }, -- BBB
    [34] = { coords = vec3(503.91,894.66,218.68) }, -- LAVAGEM 06
    [35] = { coords = vec3(-1864.6,2061.8,140.95) }, -- MUNI04
    [36] = { coords = vec3(-3206.65,782.54,14.07) }, -- malibumansion
    [37] = { coords = vec3(-2785.74,1423.31,106.09) }, -- lavagem04
    [38] = { coords = vec3(-84.72,831.86,235.71) }, -- Muni04
    [41] = { coords = vec3(-183.82,3233.99,58.67) }, -- Lavagem06
    [42] = { coords = vec3(754.83,7234.69,28.89) }, -- AZZA
    [43] = { coords = vec3(2554.84,-739.68,78.52) }, -- Droga01
    [44] = { coords = vec3(152.02,722.91,215.68) }, -- lakeview
    [45] = { coords = vec3(551.58,-2770.21,6.08) }, -- Lavagem03
    [46] = { coords = vec3(-1973.02,-231.01,35.0) }, -- Droga01]
    [47] = { coords = vec3(-97.23,-2565.85,6.07) }, -- Muni01 
    [48] = { coords = vec3(-1134.71,-2069.93,21.3) }, -- Solicitado por Bones
    [49] = { coords = vec3(144.6,-3053.45,7.04) }, -- Desmanche03
    [50] = { coords = vec3(-287.27,-2774.59,10.18) }, -- Lavagem06
    [51] = { coords = vec3(-1718.92,-132.6,85.7) }, -- Arma03
    [52] = { coords = vec3(160.26,1349.15,273.96) }, -- Muni02
    [53] = { coords = vec3(-518.14,519.25,108.11) }, -- MANSÃO SOUL 7
    [54] = { coords = vec3(1760.11,6467.37,59.77) }, -- DROGA05
    [55] = { coords = vec3(-1135.83,368.71,74.96) }, -- mansaosoul5
    [56] = { coords = vec3(-1093.46,-831.98,14.27) }, -- DP DAS TATICAS
    [57] = { coords = vec3(758.19,-1292.79,26.29) }, -- Desmanche02
    [58] = { coords = vec3(829.06,-2929.56,1.79) }, -- Dip
    [59] = { coords = vec3(1400.02,1125.45,114.73) }, -- Lavagem03
    [60] = { coords = vec3(457.88,-992.58,30.68) }, -- DP PRAÇA
    [61] = { coords = vec3(-793.55,331.27,243.24) }, -- Roof to Eclipse
    [62] = { coords = vec3(748.96,3428.87,67.43) }, -- LAVAGEM02
    [63] = { coords = vec3(1558.04,-783.85,111.48) }, -- Contrabando07
    [64] = { coords = vec3(3440.75,4942.07,35.99) }, -- Nath
    [66] = { coords = vec3(-1133.96,367.28,74.93) }, -- mansaodanara
    [68] = { coords = vec3(-2793.56,-73.33,18.6) }, -- HP SUL
    [69] = { coords = vec3(1814.52,3669.04,34.9) }, -- HP NORTE
    [70] = { coords = vec3(1075.89,1767.87,152.32) }, -- Yamaguchi
    [71] = { coords = vec3(-3137.1,1749.24,34.63) }, -- Contrabando04
    [72] = { coords = vec3(-7926.77,-1585.74,3.74) }, -- EVENTO
    [73] = { coords = vec3(-7929.16,-1583.63,3.74) }, -- EVENTO
    [74] = { coords = vec3( -2674.85,1308.06,152.0) },
    [75] = { coords = vec3(-1818.46,438.04,132.3) }, -- Droga09
    [76] = { coords = vec3(1203.84,-3282.18,5.53) }, -- solicitado por voodo
    [78] = { coords = vec3(-1069.51, -3528.34, 14.41) },
    [79] = { coords = vec3(-1085.96, -3518.83, 14.41) },
    [80] = { coords = vec3(369.66,6612.28,28.75) }, -- Clubinho
    [81] = { coords = vec3(2752.66,3500.38,55.25) }, -- MEC NORTE
}

function addBlips()
    for _, v in pairs(barberShops) do
        local coords = v.coords
        if coords then
            local blip = AddBlipForCoord(coords)
            SetBlipSprite(blip, v.id or 71)
            SetBlipColour(blip, v.color or 13)
            SetBlipScale(blip, 0.4)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(v.name or "Barbearia")
            EndTextCommandSetBlipName(blip)
        end
    end
end


local barberChairs = {
    [1] = {
        { coords = vec3(-34.89,-150.09,57.09), h = 65.31, offset = vec3(0.03, -0.75, 0.0) },
        { coords = vec3(-35.39,-151.48,57.09), h = 67.31,  offset = vec3(-0.02, -0.75, 0.0) },
        { coords = vec3(-35.81,-152.85,57.09), h = 62.77,  offset = vec3(-0.04, -0.75, 0.0) }, 
    },
    [2] = {
        { coords = vec3(1210.24,-474.85,66.22), h = 168.42, offset = vec3(-0.05, -0.75, 0.0) }, 
        { coords = vec3(1211.76,-475.23,66.22), h = 164.1, offset = vec3(0.05, -0.75, 0.0) },
        { coords = vec3(1213.23,-475.43,66.22), h = 164.1, offset = vec3(0.02, -0.5, 0.0) }, 
    },
    [3] = {
        { coords = vec3(-281.05,6227.46,31.73), h = 133.0, offset = vec3(0.02, -0.7, 0.0) },     
        { coords = vec3(-279.99,6226.4,31.73), h = 133.0, offset = vec3(0.02, -0.7, 0.0) },
        { coords = vec3(-279.0,6225.42,31.73), h = 133.0, offset = vec3(-0.09, -0.7, 0.0) }, 
    },
    [4] = {
        { coords = vec3(-813.06,-180.41,37.47), h = 28.83, offset = vec3(-0.04, -0.6, -0.25), dict = "anim@amb@clubhouse@boardroom@crew@female@var_a@base@", anim = "base"  },     
        { coords = vec3(-814.8,-181.37,37.57), h = 28.83, offset = vec3(-0.04, -0.6, -0.35), dict = "anim@amb@clubhouse@boardroom@crew@female@var_a@base@", anim = "base" },
        { coords = vec3(-816.54,-182.32,37.57), h = 28.83, offset = vec3(-0.08, -0.6, -0.35), dict = "anim@amb@clubhouse@boardroom@crew@female@var_a@base@", anim = "base" }, 
        { coords = vec3(-818.3,-183.29,37.57), h = 28.83, offset = vec3(-0.08, -0.6, -0.35), dict = "anim@amb@clubhouse@boardroom@crew@female@var_a@base@", anim = "base" }, 
    },
    [5] = {
        { coords = vec3(137.85,-1710.83,29.3), h = 229.45, offset = vec3(-0.02, -0.7, 0.0) }, 
        { coords = vec3(138.83,-1709.68,29.3), h = 229.45, offset = vec3(-0.02, -0.7, 0.0) }, 
        { coords = vec3(139.78,-1708.58,29.3), h = 220.45, offset = vec3(0.02, -0.7, 0.0) },
    },
    [6] = {
        { coords = vec3(1934.55,3730.16,32.86), h = 296.86, offset = vec3(0.02, -0.6, 0.0) },   
        { coords = vec3(1933.87,3731.52,32.86), h = 296.86, offset = vec3(0.02, -0.7, 0.0) }, 
        { coords = vec3(1933.23,3732.79,32.86), h = 295.86, offset = vec3(-0.04, -0.75, 0.0) },
    },
    [7] = {
        { coords = vec3(-1284.31,-1119.68,7.01), h = 182.68, offset = vec3(-0.04, -0.68, 0.0) },   
        { coords = vec3(-1282.81,-1119.66,7.01), h = 183.68, offset = vec3(-0.04, -0.6, 0.0) },
        { coords = vec3(-1281.35,-1119.68,7.01), h = 173.68, offset = vec3(-0.01, -0.6, 0.0) }, 
    },    
    [8] = {
        { coords = vec3(88.08,-350.88,98.0), h = 68.04, offset = vec3(-0.04, -0.68, 0.0) },   
    }, 

    [9] = {
        { coords = vec3(-2016.5,738.15,164.12), h = 116.23, offset = vec3(-0.04, -0.68, 0.0) },   
    }, 
    [10] = {
        { coords = vec3(1340.23,-1435.56,71.56), h = 280.63, offset = vec3(-0.04, -0.68, 0.0) },   
    }, 
    [12] = {
        { coords = vec3(762.64,396.6,139.68), h = 153.08, offset = vec3(-0.04, -0.68, 0.0) },   
    }, 
    [13] = {
        { coords = vec3(-27.17,2737.1,73.58), h = 17.01, offset = vec3(-0.04, -0.68, 0.0) },   
    }, 
    [14] = {
        { coords = vec3(-1498.27,859.48,181.59), h = 215.44, offset = vec3(-0.04, -0.68, 0.0) },   
    }, 
    [15] = {
        { coords = vec3(-544.15,-2392.87,18.16), h = 232.45, offset = vec3(-0.04, -0.68, 0.0) },   
    }, 
    [16] = {
        { coords = vec3(-776.46,793.05,214.53), h = 291.97, offset = vec3(-0.04, -0.68, 0.0) }, -- BLIP SOLICITADO POR BEKA (MUNI04)
    }, 
    [17] = {
        { coords = vec3(1474.95,104.41,164.03), h = 2.84, offset = vec3(-0.04, -0.68, 0.0) }, -- ARMA05 SOLICITADO POR BEKA
    }, 
    [18] = {
        { coords = vec3(-304.6,1601.7,347.27), h = 96.38, offset = vec3(-0.04, -0.68, 0.0) }, -- Arma03 SOLICITADO POR BEKA
    }, 
    [19] = {
        { coords = vec3(1340.21,-1435.58,71.56), h = 283.47, offset = vec3(-0.04, -0.68, 0.0) }, -- Arma02 SOLICITADO POR BEKA
    }, 

    [21] = {
        { coords = vec3(-604.16,-916.15,23.81), h = 229.61, offset = vec3(-0.04, -0.68, 0.0) }, -- Jornal
    }, 
    [22] = {
        { coords = vec3(2550.15,2411.94,53.85), h = 28.35, offset = vec3(-0.04, -0.68, 0.0) }, -- MUNI06 SOLICITADO POR BEKA
    }, 
    [23] = {
        { coords = vec3(853.23,-2381.28,30.35), h = 357.17, offset = vec3(-0.04, -0.68, 0.0) }, -- DROGA06 SOLICITADO POR BEKA
    }, 
    [24] = {
        { coords = vec3(175.98,1712.01,227.39), h = 0.0, offset = vec3(-0.04, -0.68, 0.0) }, -- DROGA02 SOLICITADO POR BEKA
    }, 
    [25] = {
        { coords = vec3(732.93,-1017.07,5.26), h = 138.9, offset = vec3(-0.04, -0.68, 0.0) }, -- Desmanche01 SOLICITADO POR BEKA
    },
    [26] = {
        { coords = vec3(-266.1,-736.07,125.23), h = 70.87, offset = vec3(-0.04, -0.68, 0.0) }, -- Frank SOLICITADO BONES
    },
    [27] = {
        { coords = vec3(-3673.78,3887.33,19.97), h = 70.87, offset = vec3(-0.04, -0.68, 0.0) }, -- CUPULA SOLICITADO POR BEKA
    }, 
    [28] = {
        { coords = vec3(-1030.03,-1474.25,10.75), h = 70.87, offset = vec3(-0.04, -0.68, 0.0) }, -- Contrabando03
    }, 
    [31] = {
        { coords = vec3(344.91,834.48,201.37), h = 153.08, offset = vec3(-0.04, -0.68, 0.0) }, -- Crestview
    },
    [32] = {
        { coords = vec3(-1262.65,4448.69,34.42), h = 153.08, offset = vec3(-0.04, -0.68, 0.0) }, -- hydrusmountain
    },
    [33] = {
        { coords = vec3(1120.7,-4506.02,11.27), h = 153.08, offset = vec3(-0.04, -0.68, 0.0) }, -- BBB
    },
    [34] = {
        { coords = vec3(503.91,894.66,218.68), h = 300.48, offset = vec3(-0.04, -0.68, 0.0) }, -- LAVAGEM 06
    },
    [35] = {
        { coords = vec3(-1864.6,2061.8,140.95), h = 300.48, offset = vec3(-0.04, -0.68, 0.0) }, -- MUNI04
    },
    [36] = {
        { coords = vec3(-3206.65,782.54,14.07), h = 300.48, offset = vec3(-0.04, -0.68, 0.0) }, -- Malibu
    },
    [37] = {
        { coords = vec3(-2785.74,1423.31,106.09), h = 147.41, offset = vec3(-0.04, -0.68, 0.0) }, -- LAVAGEM04
    },
    [38] = {
        { coords = vec3(-84.72,831.86,235.71), h = 187.09, offset = vec3(-0.04, -0.68, 0.0) }, -- Muni04
    },

    [41] = {
        { coords = vec3(-183.82,3233.99,58.67), h = 102.05, offset = vec3(-0.04, -0.68, 0.0) }, -- Lavagem06
    },
    [42] = {
        { coords = vec3(754.83,7234.69,28.89), h = 272.13, offset = vec3(-0.04, -0.68, 0.0) }, -- AZZA
    },
    [43] = {
        { coords = vec3(2554.84,-739.68,78.52), h = 286.3, offset = vec3(-0.04, -0.68, 0.0) }, -- Droga01
    },
    [44] = {
        { coords = vec3(152.02,722.91,215.68), h = 14.18, offset = vec3(-0.04, -0.68, 0.0) }, -- lakeview
    },
    [45] = {
        { coords = vec3(551.58,-2770.21,6.08), h = 246.62, offset = vec3(-0.04, -0.68, 0.0) }, -- Lavagem03 vip
    },
    [46] = {
        { coords = vec3(-1973.02,-231.01,35.0), h = 144.57, offset = vec3(-0.04, -0.68, 0.0) }, -- Droga01
    },
    [47] = {
        { coords = vec3(-97.23,-2565.85,6.07), h = 325.99, offset = vec3(-0.04, -0.68, 0.0) }, -- DrogaMuni0108
    },
    [48] = {
        { coords = vec3(-1134.71,-2069.93,21.3), h = 226.78, offset = vec3(-0.04, -0.68, 0.0) }, -- Solicitado por Bones
    },
    [49] = {
        { coords = vec3(144.6,-3053.45,7.04), h = 79.38, offset = vec3(-0.04, -0.68, 0.0) }, -- Desmanche03
    },
    [50] = {
        { coords = vec3(-287.27,-2774.59,10.18), h = 184.26, offset = vec3(-0.04, -0.68, 0.0) }, -- Lavagem06
    },
    [51] = {
        { coords = vec3(-1718.92,-132.6,85.7), h = 08.98, offset = vec3(-0.04, -0.68, 0.0) }, -- Arma03
    },
    [52] = {
        { coords = vec3(160.26,1349.15,273.96), h = 25.52, offset = vec3(-0.04, -0.68, 0.0) }, -- Muni02
    },
    [53] = {
        { coords = vec3(-518.14,519.25,108.11), h = 223.94, offset = vec3(-0.04, -0.68, 0.0) }, -- MANSÃO SOUL 7
    },
    [54] = {
        { coords = vec3(1760.11,6467.37,59.77), h = 240.95, offset = vec3(-0.04, -0.68, 0.0) }, -- DROGA05
    },
    -- [55] = {
    --     { coords = vec3(-1135.83,368.71,74.96), h = 249.45, offset = vec3(-0.04, -0.68, 0.0) }, -- mansaosoul5
    -- },
    [56] = {
        { coords = vec3(-1093.46,-831.98,14.27), h = 124.73, offset = vec3(-0.04, -0.68, 0.0) }, -- DP DAS TATICAS
    },
    [57] = {
        { coords = vec3(758.19,-1292.79,26.29), h = 175.75, offset = vec3(-0.04, -0.68, 0.0) }, -- Desmanche02
    },
    [58] = {
        { coords = vec3(829.06,-2929.56,1.79), h = 354.34, offset = vec3(-0.04, -0.68, 0.0) }, -- Dip
    },

}  



local defaultPrices = {
    ["blemishes"] = 10,
    ["blemishes-opacity"] = 5,
    ["facialHair"] = 30,
    ["facialHair-color"] = 20,
    ["facialHair-opacity"] = 10,
    ["eyebrows"] = 10,
    ["eyebrows-color"] = 5,
    ["eyebrows-opacity"] = 5,
    ["ageing"] = 10,
    ["ageing-opacity"] = 5,
    ["makeup"] = 20,
    ["makeup-color"] = 20,
    ["makeup-opacity"] = 5,
    ["blush"] = 15,
    ["blush-color"] = 10,
    ["blush-opacity"] = 5,
    ["complexion"] = 10,
    ["complexion-opacity"] = 5,
    ["sunDamage"] = 10,
    ["sunDamage-opacity"] = 10,
    ["lipstick"] = 15,
    ["lipstick-color"] = 10,
    ["lipstick-opacity"] = 5,
    ["freckles"] = 10,
    ["freckles-opacity"] = 5,
    ["chestHair"] = 15,
    ["chestHair-color"] = 10,
    ["chestHair-opacity"] = 5,
    ["bodyBlemishes"] = 10,
    ["bodyBlemishes-opacity"] = 5,
    ["addBodyBlemishes"] = 10,
    ["addBodyBlemishes-opacity"] = 5,
    ["eyes"] = 100,
    ["noseWidth"] = 5,    
    ["nosePeakHeight"] = 5,
    ["nosePeakLength"] = 5,
    ["noseBoneHigh"] = 5,
    ["nosePeakLowering"] = 5,
    ["noseBoneTwist"] = 5,
    ["eyeBrownHigh"] = 5,
    ["eyeBrownForward"] = 5,
    ["cheeksBoneHigh"] = 5,
    ["cheeksBoneWidth"] = 5,
    ["cheeksWidth"] = 5,
    ["eyesOpenning"] = 5,
    ["lipsThickness"] = 5,
    ["jawBoneWidth"] = 5,
    ["jawBoneBackLength"] = 5,
    ["chinBoneLowering"] = 5,
    ["chinBoneLength"] = 5,
    ["chinBoneWidth"] = 5,
    ["chinHole"] = 5,
    ["neckThickness"] = 5,
    ["hair"] = 250,
    ["hair-color"] = 40,
    ["hair-highlightcolor"] = 40,
    ["overlay"] = 100,
}

local customBarbers = {
    --[[ ["admin"] = {
        ["eyes"] = {
            blocked = true,
            male = {
                type = "remove",
                [2] = 500
            }
        },
        ["skin"] = {
            blocked = true,
        },
        ["overlay"] = {
            blocked = true,
        },
    }, ]]
}

function isComponentBlocked(id, component)
    return customBarbers[id] and customBarbers[id][component] and customBarbers[id][component].blocked
end

function isItemBlocked(id, component, index, gender)
    if customBarbers[id] and customBarbers[id][component] and customBarbers[id][component][gender] then
        local c = customBarbers[id][component][gender]
        if not c.type then c.type = "remove" end
        return (c.type == "insert" and (not c[index] or (type(c[index]) == "table" and c[index].blocked))) or (c.type == "remove" and c[index] and (type(c[index]) == "boolean" or (type(c[index]) == "table" and c[index].blocked)))
    end
    return false
end

function getItemPrice(id, key, value, gender)
    local price = defaultPrices[key] or 0
    if customBarbers[id] and customBarbers[id][key] and customBarbers[id][key][gender] then
        local c = customBarbers[id][key][gender]
        if c[value] then
            price = c[value]
            if type(price) == "table" then
                price = price.price or c.defaultPrice or defaultPrices[key]
            elseif type(price) == "boolean" then
                price = c.defaultPrice or defaultPrices[key]
            end
        else 
            price = c.defaultPrice or defaultPrices[key]
        end
    end
    if key == "overlay" and value == 0 then price = 0 end
    return price, "$ "..format(price)
end

function getItemsInfo(id)
    local items = getAllItems()
    local gender = getGender()
    for k, v in pairs(items) do
        v.blocked = isComponentBlocked(id, k)
        v.price = getItemPrice(id, k, 0, gender)
        if not v.blocked then
            for index, j in pairs(v) do
                if type(index) == "number" then
                    local price, priceStr = getItemPrice(id, k, index, gender)
                    j.hidePrice = price == 0
                    j.price = priceStr
                    j.blocked = isItemBlocked(id, k, index, gender)
                end
            end
        end
    end
    return items
end

function getCartTotal(cart, oldPlayer, id)
    local total = 0
    local gender = getGender()
    for key, value in pairs(cart) do
        if oldPlayer[key] then
            local v = oldPlayer[key]
            if value >= 0 and value ~= v then
                total = math.floor(total + getItemPrice(id, key, value, gender))
            end
        end
    end
    return total, "valor: $ "..format(total)
end

function getNearestBarberShop()
    local ped = PlayerPedId()
    local myCoords = GetEntityCoords(ped)
    for i, v in pairs(barberShops) do
        local coords = v.coords
        local distance = #(myCoords - coords)
        if distance < 6 then
            return i, v
        end
    end
end

function getNearestBarberChair()
    local ped = PlayerPedId()
    local myCoords = GetEntityCoords(ped)
    local chair, chairIndex
    local d = 100
    for i, object in ipairs(barberChairs[barberId] or {}) do
        local objectCoords = object.coords
        local distance = #(myCoords - objectCoords)
        if distance < 2 and distance < d then
            chair = object
            d = distance
            chairIndex = i
        end
    end
    return chair, chairIndex
end

function drawChairMarkers()
    if not barberId then return end
    if barberChairs[barberId] and #barberChairs[barberId] > 0 then
        for k,v in ipairs(barberChairs[barberId]) do
            local x,y,z = table.unpack(v.coords)
            DrawMarker(0,x,y,z+0.5,0,0,0,0,0,0,0.25,0.25,0.25,86,196,242,100,1,1,1,1)
        end
    else
        local shop = barberShops[barberId]
        if shop and shop.coords then
            local x,y,z = shop.coords.x, shop.coords.y, shop.coords.z
            DrawMarker(0,x,y,z+0.5,0,0,0,0,0,0,0.25,0.25,0.25,86,196,242,100,1,1,1,1)
        end
    end
end

function nearBarber()
    local idle = 500
    while nearestBarbershop do
        if not inMenu then
            idle = 0
            local ped = PlayerPedId()
            local myCoords = GetEntityCoords(ped)
            local distance = #(myCoords - nearestBarbershop.coords)
            if distance >= 2 or GetEntityHealth(ped) <= 101 then
                nearestBarbershop = nil
                barberId = nil
                if inMenu then
                    closeMenu()
                end
                break
            end
            drawChairMarkers()
            nearestChair, chairIndex = getNearestBarberChair()
            if IsDisabledControlJustPressed(0, 38) and GetEntityHealth(ped) > 101 and func.checkChair(barberId, chairIndex, nearestBarbershop.perm) then
                startBarbershop(barberId)
            end
        end
        Wait(idle)
    end
end

mainThread = function()
    --addBlips() -- comentar caso nao queria os blips no mapa
    while true do
        local idle = 500
        if not inMenu then
            barberId, nearestBarbershop = getNearestBarberShop()
            if barberId then
                nearBarber()
            end
        end
        Wait(idle)
    end
end

CreateThread(mainThread)

function initBarbershop()
    if barberId then
        nearestChair, chairIndex = getNearestBarberChair()
    end
    TriggerEvent('nation_hud:updateHud', false)
    local ped = PlayerPedId()
    myClothes = getMyClothes()
    local dict, anim = "misshair_shop@barbers", "player_base"
    freezeAnim("move_f@multiplayer", "idle")
    if nearestChair then
        FreezeEntityPosition(ped, true)
        SetEntityCoordsNoOffset(ped, nearestChair.coords)
        SetEntityHeading(ped, nearestChair.h)
        if nearestChair.offset then
            local startCoords = GetOffsetFromEntityInWorldCoords(ped, 0.45, -0.7, 0.0)
            local coords = GetOffsetFromEntityInWorldCoords(ped, nearestChair.offset)
            SetEntityCoordsNoOffset(ped, startCoords)
            freezeAnim("misshair_shop@barbers", "player_enterchair", 1, true)
            Wait(1700)
            SetEntityCoordsNoOffset(ped, coords)
            maxCamHeading = GetEntityHeading(ped)
            if nearestChair.dict then
                dict, anim = nearestChair.dict, nearestChair.anim
            end
            freezeAnim(dict, anim, 1, true)
        end
    end
    SetFacialIdleAnimOverride(ped, "pose_normal_1", 0)
    Wait(500)
end

function finishBarbershop()
    local ped = PlayerPedId()
    setClothes(myClothes)
    if nearestChair and nearestChair.offset then
        local coord = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.7, 0.0)
        freezeAnim("misshair_shop@barbers", "player_exitchair", 1, true)
        Wait(1800)
        SetEntityCoordsNoOffset(ped, coord)
    end
    FreezeEntityPosition(ped, false)
    ClearPedTasks(ped)
    ClearFacialIdleAnimOverride(ped)
    TriggerEvent('nation_hud:updateHud', true)
    func._leaveChar()
    func._setPlayerTattoos()
    nearestChair = nil
    chairIndex = nil
end

local overlays =  {
	[GetHashKey("mp_m_freemode_01")] = {
        { collection = 'mpbeach_overlays', overlay = 'FM_Hair_Fuzz' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_000_M' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_001_M' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_002_M' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_003_M' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_004_M' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_005_M' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_006_M' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_M_Hair_000_a' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_M_Hair_000_b' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_M_Hair_000_c' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_M_Hair_000_d' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_M_Hair_000_e' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_M_Hair_001_a' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_M_Hair_001_b' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_M_Hair_001_c' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_M_Hair_001_d' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_M_Hair_001_e' },
		{ collection = 'mpgunrunning_overlays', overlay = 'MP_Gunrunning_Hair_M_000_M' },
		{ collection = 'mpgunrunning_overlays', overlay = 'MP_Gunrunning_Hair_M_001_M' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_M_Hair_000_a' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_M_Hair_000_b' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_M_Hair_000_c' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_M_Hair_000_d' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_M_Hair_000_e' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_M_Hair_001_a' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_M_Hair_001_b' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_M_Hair_001_c' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_M_Hair_001_d' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_M_Hair_001_e' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Disc_M_Hair_001_a' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Disc_M_Hair_001_b' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Disc_M_Hair_001_c' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Disc_M_Hair_001_d' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Disc_M_Hair_001_e' },
		{ collection = 'mplowrider2_overlays', overlay = 'LR_M_Hair_004' },
		{ collection = 'mplowrider2_overlays', overlay = 'LR_M_Hair_005' },
		{ collection = 'mplowrider2_overlays', overlay = 'LR_M_Hair_006' },
		{ collection = 'mplowrider_overlays', overlay = 'LR_M_Hair_000' },
		{ collection = 'mplowrider_overlays', overlay = 'LR_M_Hair_001' },
		{ collection = 'mplowrider_overlays', overlay = 'LR_M_Hair_002' },
		{ collection = 'mplowrider_overlays', overlay = 'LR_M_Hair_003' },
		{ collection = 'mpvinewood_overlays', overlay = 'MP_Vinewood_Hair_M_000_M' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_001_a' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_001_b' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_001_c' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_001_d' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_001_e' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_003_a' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_003_b' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_003_c' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_003_d' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_003_e' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_006_a' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_006_b' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_006_c' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_006_d' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_006_e' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_008_a' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_008_b' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_008_c' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_008_d' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_008_e' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_long_a' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_long_b' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_long_c' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_long_d' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_M_Hair_long_e' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_013'},
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_001' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_002' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_003' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_004' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_005' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_006' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_007' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_008' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_009' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_011' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_012' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_013' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_014' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_015' },
        -- { collection = 'multiplayer_overlays', overlay = 'NGBea_M_Hair_000' },
        -- { collection = 'multiplayer_overlays', overlay = 'NGBea_M_Hair_001' },
        { collection = 'multiplayer_overlays', overlay = 'NGBus_M_Hair_000' },
        { collection = 'multiplayer_overlays', overlay = 'NGBus_M_Hair_001' },
        { collection = 'multiplayer_overlays', overlay = 'NGHip_M_Hair_000' },
        { collection = 'multiplayer_overlays', overlay = 'NGHip_M_Hair_001' },
        { collection = 'multiplayer_overlays', overlay = 'NGInd_M_Hair_000' },
	},
	[GetHashKey("mp_f_freemode_01")] = {
        { collection = 'mpbeach_overlays', overlay = 'FM_Hair_Fuzz' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_000_F' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_001_F' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_002_F' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_003_F' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_004_F' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_005_F' },
		{ collection = 'mpbiker_overlays', overlay = 'MP_Biker_Hair_006_F' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_F_Hair_a' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_F_Hair_b' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_F_Hair_c' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_F_Hair_d' },
		{ collection = 'mpbusiness_overlays', overlay = 'FM_Bus_F_Hair_e' },
		{ collection = 'mpgunrunning_overlays', overlay = 'MP_Gunrunning_Hair_F_000_F' },
		{ collection = 'mpgunrunning_overlays', overlay = 'MP_Gunrunning_Hair_F_001_F' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_F_Hair_000_a' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_F_Hair_000_b' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_F_Hair_000_c' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_F_Hair_000_d' },
		{ collection = 'mphipster_overlays', overlay = 'FM_Hip_F_Hair_000_e' },
		{ collection = 'mphipster_overlays', overlay = 'FM_F_Hair_017_a' },
		{ collection = 'mphipster_overlays', overlay = 'FM_F_Hair_017_b' },
		{ collection = 'mphipster_overlays', overlay = 'FM_F_Hair_017_c' },
		{ collection = 'mphipster_overlays', overlay = 'FM_F_Hair_017_d' },
		{ collection = 'mphipster_overlays', overlay = 'FM_F_Hair_017_e' },
		{ collection = 'mphipster_overlays', overlay = 'FM_F_Hair_020_a' },
		{ collection = 'mphipster_overlays', overlay = 'FM_F_Hair_020_b' },
		{ collection = 'mphipster_overlays', overlay = 'FM_F_Hair_020_c' },
		{ collection = 'mphipster_overlays', overlay = 'FM_F_Hair_020_d' },
		{ collection = 'mphipster_overlays', overlay = 'FM_F_Hair_020_e' },
		{ collection = 'mplowrider2_overlays', overlay = 'LR_F_Hair_003' },
		{ collection = 'mplowrider2_overlays', overlay = 'LR_F_Hair_004' },
		{ collection = 'mplowrider2_overlays', overlay = 'LR_F_Hair_006' },
		{ collection = 'mplowrider_overlays', overlay = 'LR_F_Hair_000' },
		{ collection = 'mplowrider_overlays', overlay = 'LR_F_Hair_001' },
		{ collection = 'mplowrider_overlays', overlay = 'LR_F_Hair_002' },
		{ collection = 'mpvinewood_overlays', overlay = 'MP_Vinewood_Hair_F_000_F' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_005_a' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_005_b' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_005_c' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_005_d' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_005_e' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_006_a' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_006_b' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_006_c' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_006_d' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_006_e' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_013_a' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_013_b' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_013_c' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_013_d' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_013_e' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_014_a' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_014_b' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_014_c' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_014_d' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_014_e' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_long_a' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_long_b' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_long_c' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_long_d' },
		{ collection = 'multiplayer_overlays', overlay = 'FM_F_Hair_long_e' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_001' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_002' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_003' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_004' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_005' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_006' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_007' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_008' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_009' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_010' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_011' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_012' },
        { collection = 'multiplayer_overlays', overlay = 'NG_F_Hair_013' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_014' },
        { collection = 'multiplayer_overlays', overlay = 'NG_M_Hair_015' },
        { collection = 'multiplayer_overlays', overlay = 'NGBea_F_Hair_000' },
        { collection = 'multiplayer_overlays', overlay = 'NGBea_F_Hair_001' },
        { collection = 'multiplayer_overlays', overlay = 'NGBus_F_Hair_000' },
        { collection = 'multiplayer_overlays', overlay = 'NGBus_F_Hair_001' },
        { collection = 'multiplayer_overlays', overlay = 'NGHip_F_Hair_000' },
        { collection = 'multiplayer_overlays', overlay = 'NGInd_F_Hair_000' },
	},
}

function getOverlays()
    if GetResourceState("nation_tattoos") == "started" then
        return exports["nation_tattoos"].getOverlays()
    end
    return overlays[GetEntityModel(PlayerPedId())] or {}
end

function getOverlayByIndex(index)
    if GetResourceState("nation_tattoos") == "started" then
        return exports["nation_tattoos"].getOverlayByIndex(index)
    end
    return getOverlays()[index]
end

exports("getOverlays", getOverlays)
exports("getOverlayByIndex", getOverlayByIndex)


RegisterNetEvent("nation_barbershop:init")
AddEventHandler("nation_barbershop:init", function(char)
    if char then
        player = char
    end

    startCharLooping = true
end)

RegisterNetEvent("nation_barbershop:stop")
AddEventHandler("nation_barbershop:stop", function()
    startCharLooping = false
end)

RegisterNetEvent("nation_barbershop:reloadOverlay")
AddEventHandler("nation_barbershop:reloadOverlay", function()
    local ped = PlayerPedId()
    if player.overlay and player.overlay > 0 then
        local decoration = getOverlayByIndex(player.overlay)
        if decoration then
            local collection = GetHashKey(decoration.collection)
            local overlay = GetHashKey(decoration.overlay)
            AddPedDecorationFromHashesInCorona(ped, collection, overlay)
        end
    end
end)

function setClothing(data)
	local ped = PlayerPedId()
    if not data then
        return
    end
    if not data.pants then
        return setClothes(data)
    end

    local components = { mask = 1, arms = 3, pants = 4, backpack = 5, shoes = 6, accessory = 7, tshirt = 8, vest = 9, decals = 10, torso = 11 }
    local props = { hat = 0, glass = 1, ear = 2, watch = 6, bracelet = 7 }
    for comp, i in pairs(components) do
        if data[comp] then
            SetPedComponentVariation(ped,i,data[comp].item,data[comp].texture,2)
        end
    end
    for prop, i in pairs(props) do
        if data[prop] and data[prop].item > 0 then
            SetPedPropIndex(ped,i,data[prop].item,data[prop].texture,2)
        else
            ClearPedProp(ped,i)
        end
    end
end

fclient.setClothing = setClothing

function GetHeadBlendData(ped)
    local p = {Citizen.InvokeNative(0x2746BD9D88C5C5D0, ped, Citizen.PointerValueIntInitialized(0), Citizen.PointerValueIntInitialized(0), Citizen.PointerValueIntInitialized(0), Citizen.PointerValueIntInitialized(0), Citizen.PointerValueIntInitialized(0), Citizen.PointerValueIntInitialized(0), Citizen.PointerValueFloatInitialized(0), Citizen.PointerValueFloatInitialized(0), Citizen.PointerValueFloatInitialized(0))}
    local headBlendData = {
        shapeFirst = p[1],
        shapeSecond = p[2],
        shapeThird = p[3],
        skinFirst = p[4],
        skinSecond = p[5],
        skinThird = p[6],
        shapeMix = p[7],
        skinMix = p[8],
        thirdMix = p[9]
    }
    return headBlendData
end

RegisterCommand("barbershop", function() -- abrir menu do barbershop (admin)
    if func.checkPermission({"Admin","Cupula","Ilegal","permNation","Clothes","Artista","SocialMedia"}) then
        startBarbershop("admin")
    end
end)

RegisterNetEvent("nation_barbershop:openById")
AddEventHandler("nation_barbershop:openById", function(id)
    local targetId = tonumber(id)
    if targetId and barberShops[targetId] then
        barberId = targetId
        nearestBarbershop = barberShops[targetId]
        nearestChair, chairIndex = getNearestBarberChair()
        startBarbershop(targetId)
        return
    end
    startBarbershop("admin")
end)


charThread = function()
    local headOverlays = {
        [0] = "blemishes",
        [1] = "facialHair",
        [2] = "eyebrows",
        [3] = "ageing",
        [4] = "makeup",
        [5] = "blush",
        [6] = "complexion",
        [7] = "sunDamage",
        [8] = "lipstick",
        [9] = "freckles",
        [10] = "chestHair",
        [11] = "bodyBlemishes",
        [12] = "addBodyBlemishes",
    }
    local faceFeatures = {
        [0] = "noseWidth",
        [1] = "nosePeakHeight",
        [2] = "nosePeakLength",
        [3] = "noseBoneHigh",
        [4] = "nosePeakLowering",
        [5] = "noseBoneTwist",
        [6] = "eyeBrownHigh",
        [7] = "eyeBrownForward",
        [8] = "cheeksBoneHigh",
        [9] = "cheeksBoneWidth",
        [10] = "cheeksWidth",
        [11] = "eyesOpenning",
        [12] = "lipsThickness",
        [13] = "jawBoneWidth",
        [14] = "jawBoneBackLength",
        [15] = "chinBoneLowering",
        [16] = "chinBoneLength",
        [17] = "chinBoneWidth",
        [18] = "chinHole",
        [19] = "neckThickness"
    }
    while true do
        if startCharLooping and player then
            local ped = PlayerPedId()
            SetPedHeadBlendData(ped, player.shapeFirst, player.shapeSecond, player.shapeThird or 0, player.skinFirst, player.skinSecond, player.skinThird or 0, player.shapeMix, player.skinMix, player.thirdMix or f(0), false)
            SetPedComponentVariation(ped, 2, player["hair"], 0, 0)
            SetPedHairColor(ped, player["hair-color"], player["hair-highlightcolor"])
            SetPedEyeColor(ped, player.eyes)
            for overlayId, key in pairs(headOverlays) do
                local colourType = 0
                if key:find("eyebrows") or key:find("facialHair") or key:find("chestHair") then
                    colourType = 1
                elseif key:find("blush") or key:find("lipstick") or key:find("makeup") then
                    colourType = 2
                end
                SetPedHeadOverlay(ped, overlayId, player[key], player[key.."-opacity"])
                SetPedHeadOverlayColor(ped, overlayId, colourType, player[key.."-color"], player[key.."-color"])
            end
            for index, key in pairs(faceFeatures) do
                SetPedFaceFeature(ped, index, player[key])
            end
        end
        Wait(1000) -- tempo do looping para setar as customizações
    end 
end

CreateThread(charThread)

function updatemakeup(val, opacity)
	if not player then
		return
	end
	player["makeup"] = val
	if opacity ~= nil then
		player["makeup-opacity"] = opacity
	end
end
exports("UpdateMakeup", updatemakeup)

function updatehair(val)
	if not player then
		return
	end
	player["hair"] = val
end
exports("Updatehair", updatehair)

function updatechesthair(val, opacity)
	if not player then
		return
	end
	player["chestHair"] = val
	if opacity ~= nil then
		player["chestHair-opacity"] = opacity
	end
end
exports("UpdateChestHair", updatechesthair)