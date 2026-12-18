local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
func = Tunnel.getInterface("nation_skinshop")
fclient = {}
Tunnel.bindInterface("nation_skinshop", fclient)


---------------------------------------------------------------------------
------------------------------ANIMAÇÃO DE PARADO---------------------------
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

handsUp = false
handsup = function()
    handsUp = not handsUp
    if handsUp then
        freezeAnim("random@mugging3", "handsup_standing_base", 49)
    else
        freezeAnim("move_f@multiplayer", "idle")
    end
end



---------------------------------------------------------------------------
---------------------------------CÂMERAS-----------------------------------
---------------------------------------------------------------------------

local cameras = {
    body = { coords = vec3(0.4, 2.1, 0.9), point = vec3(-0.7,-0.1,-0.2) }, 
    head = { coords = vec3(0.0, 0.7, 0.8), point = vec3(-0.1,0.0,0.6) },
    chest = { coords = vec3(0.0, 1.4, 0.7), point = vec3(-0.4,0.0,0.2) },
    legs = { coords = vec3(0.0, 1.3, 0.2), point = vec3(-0.4,0.0,-0.5) },
    feet = { coords = vec3(0.0, 0.8, -0.5), point = vec3(-0.25,0.0,-1.0) }
}


componentCams = {
    ["masks"] = "head",
    ["torsos"] = "chest",
    ["legs"] = "legs",
    ["bags"] = "chest",
    ["shoes"] = "feet",
    ["accessories"] = "body",
    ["undershirts"] = "chest",
    ["bodyArmors"] = "chest",
    ["decals"] = "body",
    ["tops"] = "chest",
    ["hats"] = "head",
    ["glasses"] = "head",
    ["ears"] = "head",
    ["watches"] = "legs",
    ["bracelets"] = "legs",
}

local activeCam

function interpCamera(cameraName)
    if cameras[cameraName] then
        if cameraName == activeCam then return end
        activeCam = cameraName
        local ped = PlayerPedId()
        local cam = cameras[cameraName]
        local coord = GetOffsetFromEntityInWorldCoords(ped,cam.coords)
        local tempCam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coord, 0,0,0, 50.0)
        local pointCoords = GetOffsetFromEntityInWorldCoords(ped,cam.point)
        SetCamActive(tempCam, true)
        SetCamActiveWithInterp(tempCam, fixedCam, 600, true, true)
        PointCamAtCoord(tempCam, pointCoords)
        CreateThread(function()
            Wait(600)
            DestroyCam(fixedCam)
            fixedCam = tempCam
        end)
    end
end


function createCamera()
    local ped = PlayerPedId()
    local groundCam = CreateCam("DEFAULT_SCRIPTED_CAMERA")
    if store and store.coords then
        SetEntityCoords(ped, store.coords.x, store.coords.y, store.coords.z-0.97)
        if store.h then
            SetEntityHeading(ped, store.h)
        end
    end
    AttachCamToEntity(groundCam, ped, 0.5, -1.6, 0.0)
    SetCamRot(groundCam, 0, 0.0, 0.0)
    SetCamActive(groundCam, true)
    RenderScriptCams(true, false, 1, true, true)
    activeCam = "body"
    local cam = cameras[activeCam]
    local coord = GetOffsetFromEntityInWorldCoords(ped,cam.coords)
    fixedCam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", coord, 0,0,0, 50.0)
    local pointCoords = GetOffsetFromEntityInWorldCoords(ped,cam.point)
    PointCamAtCoord(fixedCam, pointCoords)
    SetCamActive(fixedCam, true)
    SetCamActiveWithInterp(fixedCam, groundCam, 1000, true, true)
    CreateThread(function()
        Wait(1000)
        DestroyCam(groundCam)
    end)
end

---------------------------------------------------------------------------
-----------------------DEIXAR OUTROS PLAYERS INVISÍVEIS--------------------
---------------------------------------------------------------------------

function setPlayersVisible(bool)
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, not bool)
    SetEntityInvincible(ped, false)--mqcu
    if bool then
        for _, player in ipairs(GetActivePlayers()) do
            local otherPlayer = GetPlayerPed(player)
            if ped ~= otherPlayer then
                SetEntityVisible(otherPlayer, bool)
            end
        end
    else
        CreateThread(function()
            while inMenu do
                for _, player in ipairs(GetActivePlayers()) do
                    local otherPlayer = GetPlayerPed(player)
                    if ped ~= otherPlayer then
                        SetEntityVisible(otherPlayer, bool)
                    end
                end
                InvalidateIdleCam()
                Wait(1)
            end
        end)
    end
end






---------------------------------------------------------------------------
-----------------------LOJAS DE ROUPAS-------------------------------------
---------------------------------------------------------------------------


defaultPrices = {
    ["masks"] = 50,
    ["torsos"] = 20,
    ["legs"] = 200,
    ["bags"] = 150,
    ["shoes"] = 200,
    ["accessories"] = 90,
    ["undershirts"] = 100,
    ["bodyArmors"] = 300,
    ["decals"] = 50,
    ["tops"] = 300,
    ["hats"] = 120,
    ["glasses"] = 180,
    ["ears"] = 40,
    ["watches"] = 40,
    ["bracelets"] = 35,
}



customClothes = {
    ["test"] = {
        ['tops'] = {
            male = {
                defaultPrice = 500,
                type = "insert",
                [0] = true,
                [1] = true,
                [2] = 1000,
                [3] = true,
            }
        },

        ['glasses'] = {
            male = {
                defaultPrice = 500,
                type = "insert",
                [1] = { price = 250,
                    textures = {
                        [0] = { blocked = true }
                    }
                },
            }
        },

        ['legs'] = {
            male = {
                type = "remove",
                [0] = 5000,
                [1] = true,
                [2] = true,
                [3] = true,
            }
        },
    },


}


function format(n)
	local left,num,right = string.match(n,'^([^%d]*%d)(%d*)(.-)$')
	return left..(num:reverse():gsub('(%d%d%d)','%1.'):reverse())..right
end


function isCloth(index, value)
    return type(index) == "number" and type(value) == "table" -- verificar se está acessando o indice de uma roupa
end

isComponentBlocked = function(id, component)
    --if component == "bodyArmors" then return true end
    return customClothes[id] and customClothes[id][component] and customClothes[id][component].blocked
end

isClothBlocked = function(id, component, index, gender)
    if customClothes[id] and customClothes[id][component] and customClothes[id][component][gender] then
        local c = customClothes[id][component][gender]
        return (c.type == "insert" and (not c[index] or (type(c[index]) == "table" and c[index].blocked))) or (c.type == "remove" and c[index] and (type(c[index]) == "boolean" or (type(c[index]) == "table" and c[index].blocked)))
    end
    return false
end

getBlockedComponentTextures = function(cloth, id, component, index, gender)
    for i = 0, cloth.textures do
        if not cloth[i] then
            cloth[i] = { blocked = false }
        else
            cloth[i].blocked = false
        end
        if customClothes[id] and customClothes[id][component] and customClothes[id][component][gender] and customClothes[id][component][gender][index] then
            local c = customClothes[id][component][gender][index]
            if type(c) == "table" and c.textures and c.textures[i] then
                cloth[i].blocked =  c.textures[i].blocked
            end
        end
    end
    return cloth
end

getClothPrice = function(id, component, index, gender)
    if id == "nation_creator" then return 0 end
    if customClothes[id] and customClothes[id][component] and customClothes[id][component][gender] then
        local c = customClothes[id][component][gender]
        if c[index] then
            local price = c[index]
            if type(price) == "table" then
                price = price.price or c.defaultPrice or defaultPrices[component]
            elseif type(price) == "boolean" then
                price = c.defaultPrice
            end
            return price
        else 
            return c.defaultPrice or defaultPrices[component]
        end
    end
    return defaultPrices[component]
end



getClothes = function(id)
    local clothes = getAllClothes()
    local gender = getGender()
    for component, v in pairs(clothes) do
        v.blocked = isComponentBlocked(id, component)
        for index, j in pairs(v) do
            if isCloth(index, j) then 
                j.price = getClothPrice(id, component, index, gender)
                j.blocked = isClothBlocked(id, component, index, gender)
                j = getBlockedComponentTextures(j, id, component, index, gender)
            end
        end
    end
    return clothes
end

getCartTotal = function(cart, initialClothes, storeId)
    local total = 0
    local gender = getGender()
    for component, index in pairs(cart) do
        if initialClothes[component] then
            local i = initialClothes[component][1]
            if index >= 0 and index ~= i then
                total = total + getClothPrice(storeId, component, index, gender)
            end
        end
    end
    return math.floor(total)
end


getPopupText = function(total) -- TEXTO QUE VAI APARECER NO POPUP NA HORA DE COMPRAR
    return "você deseja pagar o valor de $ <b>"..format(total or 0).."</b> ?"
end

skinshops = {
    [1] = {
        clothes = getClothes, permission = nil, coords = vec3(72.26,-1399.22,29.37), blip = false -- LOJA DE ROUPAS 01
    },
    [2] = {
        clothes = getClothes, permission = nil, coords = vec3(-708.5,-160.68,37.41), blip = false -- LOJA DE ROUPAS 02
    },
    [3] = {
        clothes = getClothes, permission = nil, coords = vec3(-158.84,-296.62,39.73), blip = false -- LOJA DE ROUPAS 03
    },
    [4] = {
        clothes = getClothes, permission = nil, coords = vec3(-829.09,-1073.76,11.32), blip = false -- LOJA DE ROUPAS 04
    },
    [5] = {
        clothes = getClothes, permission = nil, coords = vec3(-828.67,-9999.25,11.32), blip = false -- LOJA DE ROUPAS 05
    },
    [6] = {
        clothes = getClothes, permission = nil, coords = vec3(-1188.44,-765.33,17.32), blip = false -- LOJA DE ROUPAS 06
    },
    [7] = {
        clothes = getClothes, permission = nil, coords = vec3(-1456.99,-241.51,49.81), blip = false -- LOJA DE ROUPAS 07
    },
    [8] = {
        clothes = getClothes, permission = nil, coords = vec3(11.54,6514.24,31.88), blip = false -- LOJA DE ROUPAS 08
    },
    [9] = {
        clothes = getClothes, permission = nil, coords = vec3(1696.26,4829.31,42.06), blip = false -- LOJA DE ROUPAS 09
    },
    [10] = {
        clothes = getClothes, permission = nil, coords = vec3(123.31,-228.61,54.56), blip = false -- LOJA DE ROUPAS 10
    },
    [11] = {
        clothes = getClothes, permission = nil, coords = vec3(614.47,2768.21,42.09), blip = false -- LOJA DE ROUPAS 11
    },
    [12] = {
        clothes = getClothes, permission = nil, coords = vec3(1190.76,2713.44,38.22), blip = false -- LOJA DE ROUPAS 12
    },
    [13] = {
        clothes = getClothes, permission = nil, coords = vec3(-3173.31,1039.13,20.86), blip = false -- LOJA DE ROUPAS 13
    },
    [14] = {
        clothes = getClothes, permission = nil, coords = vec3(-1108.1,2708.52,19.11), blip = false -- LOJA DE ROUPAS 14
    },
    [15] = {
        clothes = getClothes, permission = nil, coords = vec3(428.76,-800.0,29.49), blip = false -- LOJA DE ROUPAS 15
    },
    [16] = {
        clothes = getClothes, permission = nil, coords = vec3(-1098.56,-831.4,14.27), blip = false -- DP
    },
    [17] = {
        clothes = getClothes, permission = nil, coords = vec3(-1019.45,-421.39,39.61), blip = false -- HOSPITAL
    },
    [18] = {
        clothes = getClothes, permission = nil, coords = vec3(-1137.12,-2072.16,21.28), blip = false -- MEC SUL
    },
    [20] = {
        clothes = getClothes, permission = nil, coords = vec3(353.94,6638.58,28.78), blip = false -- JURIDICO
    },
    [21] = {
        clothes = getClothes, permission = nil, coords = vec3(360.72,3552.77,35.27), blip = false -- ESCOLINHA
    },
    [22] = {
        clothes = getClothes, permission = nil, coords = vec3(202.01,-1645.47,29.81), blip = false -- SOCORRISTA
    },
    [23] = { 
        clothes = getClothes, permission = nil, coords = vec3(-577.89,-922.74,32.52), blip = false -- JORNAL
    },
    [24] = { 
        clothes = getClothes, permission = nil, coords = vec3(757.06,-772.68,26.34), blip = false -- BOLICHE
    },
    [27] = { 
        clothes = getClothes, permission = nil, coords = vec3(2755.2,3507.13,55.25), blip = false -- MEC NORTE
    },
    [28] = { 
        clothes = getClothes, permission = nil, coords = vec3(-151.96,-122.46,57.47), blip = false -- MEC SUL
    },
    [29] = { 
        clothes = getClothes, permission = nil, coords = vec3(725.4,-1020.02,5.26), blip = false -- Desmanche01
    },
    [30] = { 
        clothes = getClothes, permission = nil, coords = vec3(136.7,1246.65,254.63), blip = false -- Muni02
    },
    [31] = { 
        clothes = getClothes, permission = nil, coords = vec3(-2883.96,1367.53,76.26), blip = false -- Droga05
    },
    -- [33] = { 
    --     clothes = getClothes, permission = nil, coords = vec3(129.1,3701.62,40.57), blip = false -- Desmanch02
    -- },
    -- [33] = { 
    --     clothes = getClothes, permission = nil, coords = vec3(1484.99,-816.8,116.23), blip = false -- Arma01
    -- },
    [34] = { 
        clothes = getClothes, permission = nil, coords = vec3(1811.33,3677.87,34.9), blip = false -- HOSPITAL NORTE
    },
    [35] = { 
        clothes = getClothes, permission = nil, coords = vec3(-2788.1,-77.1,18.6), blip = false -- HOSPITAL
    },
    [36] = { 
        clothes = getClothes, permission = nil, coords = vec3(-1887.25,2070.12,145.57), blip = false
    },
    [37] = { 
        clothes = getClothes, permission = nil, coords = vec3(-1659.73,641.7,173.08), blip = false
    },
    [38] = { 
        clothes = getClothes, permission = nil, coords = vec3(2752.07,3498.97,55.71), blip = false
    },
    [39] = { 
        clothes = getClothes, permission = nil, coords = vec3(373.4,3552.49,35.27), blip = false
    },
    [40] = { 
        clothes = getClothes, permission = nil, coords = vec3(85.81,-356.63,98.0), blip = false
    },
    [42] = { 
        clothes = getClothes, permission = nil, coords = vec3(-577.76,-1059.3,26.61), blip = false
    },

    [43] = { 
        clothes = getClothes, permission = nil, coords = vec3(-2011.33,740.22,164.12), blip = false
    },
    -- [44] = { 
    --     clothes = getClothes, permission = nil, coords = vec3(1343.37,-1439.36,71.56), blip = false
    -- },
    [47] = { 
        clothes = getClothes, permission = nil, coords = vec3(2505.53,2496.47,42.07), blip = false
    },
    [48] = { 
        clothes = getClothes, permission = nil, coords = vec3(-42.02,2662.19,76.63), blip = false
    },
    [50] = { 
        clothes = getClothes, permission = nil, coords = vec3(-545.49,-2394.69,18.16), blip = false
    },
    [51] = { 
        clothes = getClothes, permission = nil, coords = vec3(-774.02,796.71,214.53), blip = false
    },
    [52] = { 
        clothes = getClothes, permission = nil, coords = vec3(1255.42,-314.55,81.7), blip = false -- ARMA05 SOLICITADO POR BEKA
    },
    [53] = { 
        clothes = getClothes, permission = nil, coords = vec3(-298.78,1602.98,347.27), blip = false -- Arma03 SOLICITADO POR BEKA
    },
    [54] = { 
        clothes = getClothes, permission = nil, coords = vec3(1343.33,-1439.44,71.56), blip = false -- Arma02 SOLICITADO POR BEKA
    },

    [57] = { 
        clothes = getClothes, permission = nil, coords = vec3( -602.03,-920.05,23.81), blip = false -- Jornal
    },
    [58] = { 
        clothes = getClothes, permission = nil, coords = vec3(2553.51,2414.47,53.85), blip = false -- MUNI06 SOLICITADO POR BEKA
    },
    -- [59] = { 
    --     clothes = getClothes, permission = nil, coords = vec3(860.26,-2383.87,30.35), blip = false -- DROGA06 SOLICITADO POR BEKA
    -- },
    -- [61] = { 
    --     clothes = getClothes, permission = nil, coords = vec3(171.49,1714.84,227.39), blip = false --  DROGA02 SOLICITADO POR BEKA
    -- },
    [62] = { 
        clothes = getClothes, permission = nil, coords = vec3(-269.85,-731.61,125.46), blip = false -- FRANK SOLICITADO POR BEKA
    },

    [66] = { 
        clothes = getClothes, permission = nil, coords = vec3(1018.57,79.55,73.28), blip = false -- lavagem04
    },
    [70] = { 
        clothes = getClothes, permission = nil, coords = vec3(-1640.58,947.75,177.58), blip = false -- MUNI03
    },
    [71] = { 
        clothes = getClothes, permission = nil, coords = vec3(-130.81,868.62,232.7), blip = false -- BLIP DOAÇÃO ID 248
    },
    [72] = { 
        clothes = getClothes, permission = nil, coords = vec3(356.42,832.79,201.37), blip = false -- BLIP CRESTVIEW
    },
    [73] = { 
        clothes = getClothes, permission = nil, coords = vec3(-1252.4,4453.69,34.64), blip = false -- BLIP HYDRUSMOUNTAIN
    },
    -- [74] = { 
    --     clothes = getClothes, permission = nil, coords = vec3(-1507.33,103.09,60.79), blip = false -- BLIP HYDRUSMOUNTAIN
    -- },
    [75] = { 
        clothes = getClothes, permission = nil, coords = vec3(-1773.96,-760.48,10.28), blip = false -- BLIP CLUBINHO
    },
    [76] = { 
        clothes = getClothes, permission = nil, coords = vec3(-3670.4,3861.68,19.95), blip = false -- BLIP CUPULA
    },
    [77] = { 
        clothes = getClothes, permission = nil, coords = vec3(1123.05,-4518.09,11.31), blip = false -- BLIP BBB
    },
    [78] = { 
        clothes = getClothes, permission = nil, coords = vec3(506.84,892.04,218.68), blip = false -- LAVAGEM 06
    },
    [79] = { 
        clothes = getClothes, permission = nil, coords = vec3(-1867.84,2052.9,140.95), blip = false -- LAVAGEM 06
    },
    [80] = { 
        clothes = getClothes, permission = nil, coords = vec3(-3218.25,784.46,14.1), blip = false -- LAVAGEM 06
    },
    [81] = { 
        clothes = getClothes, permission = nil, coords = vec3(-2788.32,1420.32,106.09), blip = false -- LAVAGEM04
    },

    [85] = { 
        clothes = getClothes, permission = nil, coords = vec3(103.17,-1323.2,-84.25), blip = false -- Vanilla
    },
    [86] = { 
        clothes = getClothes, permission = nil, coords = vec3(-178.36,3238.71,58.67), blip = false -- Lavagem06
    },
    [88] = { 
        clothes = getClothes, permission = nil, coords = vec3(750.46,7222.14,28.89), blip = false
    },
    [89] = { 
        clothes = getClothes, permission = nil, coords = vec3(2540.96,-785.73,85.85), blip = false -- Droga01
    },
    [90] = { 
        clothes = getClothes, permission = nil, coords = vec3(145.31,727.28,215.68), blip = false -- Lakeview
    },
    [91] = { 
        clothes = getClothes, permission = nil, coords = vec3(-1417.74,-618.98,30.72), blip = false -- Lakeview
    },
    [93] = { 
        clothes = getClothes, permission = nil, coords = vec3(-1976.8,-231.24,35.0), blip = false -- Droga01
    },
    [97] = { 
        clothes = getClothes, permission = nil, coords = vec3(1074.91,-694.23,58.54), blip = false -- SOLICITADO POR SARA
    },
    [98] = { 
        clothes = getClothes, permission = nil, coords = vec3(142.11,-3051.15,7.04), blip = false -- Desmanche03
    },
    [99] = { 
        clothes = getClothes, permission = nil, coords = vec3(-1102.64,-830.16,14.27), blip = false -- DP TATICAS
    },
    [100] = { 
        clothes = getClothes, permission = nil, coords = vec3(-283.02,-2775.23,10.18), blip = false -- Lavagem06
    },
    [101] = { 
        clothes = getClothes, permission = nil, coords = vec3(-1716.32,-138.83,85.7), blip = false -- Arma03
    },
    [102] = { 
        clothes = getClothes, permission = nil, coords = vec3(765.53,402.2,139.68), blip = false -- Arma06
    },
    [107] = { 
        clothes = getClothes, permission = nil, coords = vec3(-524.05,514.53,108.07), blip = true -- MANSÃO SOUL 7
    },
    [108] = { 
        clothes = getClothes, permission = nil, coords = vec3(1675.2,6575.16,52.05), blip = true -- DROGA05
    },
    [109] = { 
        clothes = getClothes, permission = nil, coords = vec3(-66.83,827.54,231.33), blip = true -- contrabando09
    },
    [110] = { 
        clothes = getClothes, permission = nil, coords = vec3(-1141.54,374.22,74.96), blip = true -- mansaosoul5
    },
    [112] = { 
        clothes = getClothes, permission = nil, coords = vec3(760.08,-1293.65,26.29), blip = true -- Desmanche02
    },
    [113] = { 
        clothes = getClothes, permission = nil, coords = vec3(832.42,-2933.68,1.79), blip = true -- Dip
    },
    [114] = { 
        clothes = getClothes, permission = nil, coords = vec3(-1232.45,-266.66,37.76), blip = true -- SOLICITADO POR SARA
    },
    [115] = { 
        clothes = getClothes, permission = nil, coords = vec3(1401.34,1168.4,114.73), blip = true -- Lavagem03
    },
    [116] = { 
        clothes = getClothes, permission = nil, coords = vec3(450.8,-991.89,30.68), blip = true -- DP PRAÇA
    },
    [117] = { 
        clothes = getClothes, permission = nil, coords = vec3(-1454.66,-549.33,72.84), blip = true -- SOLICITADO POR JAPA
    },
    [118] = { 
        clothes = getClothes, permission = nil, coords = vec3(-788.46,338.67,243.38), blip = true -- Roof to Eclipse
    },
    [119] = { 
        clothes = getClothes, permission = nil, coords = vec3(757.68,3424.0,67.45), blip = true -- LAVAGEM02
    },
    [120] = { 
        clothes = getClothes, permission = nil, coords = vec3(1485.09,-817.05,116.23), blip = true -- Contrabando07
    },
    [121] = { 
        clothes = getClothes, permission = nil, coords = vec3(3444.97,4941.92,36.01), blip = true -- Nath
    },
    [122] = { 
        clothes = getClothes, permission = nil, coords = vec3(-101.57,-2561.02,6.07), blip = true -- Muni01
    },
    [123] = { 
        clothes = getClothes, permission = nil, coords = vec3(1052.0,4369.57,41.96), blip = true --Clubinho
    },
    [126] = { 
        clothes = getClothes, permission = nil, coords = vec3(-3302.51,7261.77,5.46), heading = 331.66, blip = true
    },
    [127] = {
        clothes = getClothes, permission = nil, coords = vec3(-3238.24,7438.45,5.46), heading = 164.41, blip = true
    },
    [128] = {
        clothes = getClothes, permission = nil, coords = vec3(172.84,1713.21,227.39), heading = 164.41, blip = true
    },  
    [129] = {
        clothes = getClothes, permission = nil, coords = vec3(-983.98,-2936.7,13.93), heading = 289.14, blip = true -- Clubinho
    },
    [130] = {
        clothes = getClothes, permission = nil, coords = vec3(2003.27,3354.74,46.59), heading = 42.52, blip = true -- Mansaodanara
    },
    [132] = {
        clothes = getClothes, permission = nil, coords = vec3(-389.16,293.21,85.5), heading = 320.32, blip = true -- Hookies
    },
    [133] = {
        clothes = getClothes, permission = nil, coords = vec3(555.29,-2772.67,6.08), heading = 320.32, blip = true -- Lavagem03
    },
    [134] = {
        clothes = getClothes, permission = nil, coords = vec3(1073.2,1763.62,152.32), heading = 164.41, blip = true -- Yamaguchi
    },
    [135] = {
        clothes = getClothes, permission = nil, coords = vec3(-3126.52,1741.8,34.63), heading = 164.41, blip = true -- Lavagem05
    },
    [136] = {
        clothes = getClothes, permission = nil, coords = vec3(-7923.36,-1583.96,3.74), heading = 178.59, blip = true -- EVENTO
    },
    [137] = {
        clothes = getClothes, permission = nil, coords = vec3(-2674.15,1304.41,152.0), heading = 164.41, blip = true -- Lavagem03
    },
    [138] = {
        clothes = getClothes, permission = nil, coords = vec3(-1818.81,434.27,132.3), heading = 164.41, blip = true -- Droga09
    },
    [139] = {
        clothes = getClothes, permission = nil, coords = vec3(1206.64,-3284.58,5.53), heading = 164.41, blip = true -- solicitado por voodo
    },
    [141] = {
        clothes = getClothes, permission = nil, coords = vec3(-1062.69, -3532.21, 14.36), heading = 334.49, blip = true
    },
    [142] = {
        clothes = getClothes, permission = nil, coords = vec3(-1095.56, -3513.37, 14.36), heading = 328.82, blip = true
    },
    [143] = {
        clothes = getClothes, permission = nil, coords = vec3(109.02,-1303.52,29.22), heading = 303.31, blip = true -- Vanilla
    },
    [144] = {
        clothes = getClothes, permission = nil, coords = vec3(-1559.52,-116.82,54.51), heading = 181.42, blip = true -- Solicitado por Japa
    },
    
    ["admin"] = {
        clothes = getClothes
    },
    ["nation_creator"] = {
        clothes = getClothes
    },}

RegisterNetEvent("skinshop:openShop")
AddEventHandler("skinshop:openShop", function()
    toggleMenu("admin")
end)  

nearestSkinshops = {}
mainThread = function()
    local getNearestSkinshops = function()
        while true do
            if not inMenu then
                local myCoords = GetEntityCoords(PlayerPedId())
                for k,v in pairs(skinshops) do
                    if v and v.coords then
                        local distance = #(myCoords - v.coords)
                        if nearestSkinshops[k] then
                            if distance > 10 then
                                nearestSkinshops[k] = nil
                            end
                        else
                            if distance <= 10 then
                                nearestSkinshops[k] = v
                            end
                        end
                    end
                end
            end
            Wait(500)
        end
    end

   -- addBlips()
    CreateThread(getNearestSkinshops)

    while true do
        local idle = 500
        local ped = PlayerPedId()
        local myCoords = GetEntityCoords(ped)
        if not inMenu then
            for skinShopId, v in pairs(nearestSkinshops) do
                if v and v.coords and GetEntityHealth(ped) > 101 then 
                    idle = 0 
                    local coords = v.coords
                    DrawMarker(23,coords.x, coords.y, coords.z -0.95,2,0,0,0.0,0,0,0.9,0.9,0.6,86,196,242,100,0,0,0,1)
                    local distance = #(myCoords - v.coords)
                    if IsDisabledControlJustPressed(0,38) and distance < 1.5 then
                        if v.permission then
                            if func.checkPermission(v.permission) then
                                toggleMenu(skinShopId)
                            end
                        else
                            toggleMenu(skinShopId)
                        end
                    end
                end
            end
        end
        Wait(idle)
    end
end



function addBlips()
    for _, v in pairs(skinshops) do
        local coords = v.coords
        if coords and v.blip ~= false then
            local blip = AddBlipForCoord(coords)
            SetBlipSprite(blip, v.id or 73)
            SetBlipColour(blip, v.color or 13)
            SetBlipScale(blip, 0.4)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(v.name or "Loja de Roupas")
            EndTextCommandSetBlipName(blip)
        end
    end
end

function DrawText3D(x,y,z, text)
    local onScreen,_x,_y=World3dToScreen2d(x,y,z)
    SetTextScale(0.45, 0.45)
    SetTextFont(6)
    SetTextProportional(true)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x,_y)
end


RegisterCommand('skinshop',function()
    if func.checkPermission({"Admin","Eventos","Clothes","Artista","SocialMedia"}) then
        toggleMenu("admin")
    end
end)


RegisterNetEvent("nation_skinshop:toggleMenu")
AddEventHandler("nation_skinshop:toggleMenu", function(menu)
    toggleMenu(menu)
end)






--------- CREATIVE V3 ------------
mySkinData = {}

local skinData = {
	["pants"] = "legs",
	["arms"] = "torsos",
	["tshirt"] = "undershirts",
	["torso"] = "tops",
	["vest"] = "bodyArmors",
	["backpack"] = "bags",
	["shoes"] = "shoes",
	["mask"] = "masks",
	["hat"] = "hats",
	["glass"] = "glasses",
	["ear"] = "ears",
	["watch"] = "watches",
	["bracelet"] = "bracelets",
	["accessory"] = "accessories",
	["decals"] = "decals"
}

function fclient.getCloths()
    local myCloths = getMyClothes()
    local cloths = {}
    for cloth, comp in pairs(skinData) do
        local item = myCloths[comp][1]
        local texture = myCloths[comp][2]
        cloths[cloth] = { item = item, texture = texture }
    end
    mySkinData = cloths
    return cloths
end

-- Citizen.CreateThread(function() 
--     while true do
--         func.updateClothes()
--         print("Save Clothes")
--         Citizen.Wait(60000)
--     end
-- end) 



RegisterNetEvent("saveWardrobe")
AddEventHandler("saveWardrobe",function()
	func.updateClothes()
end)

local waitingForSave = false
timedClothesSave = function()
    if waitingForSave then return end
    waitingForSave = true
    SetTimeout(2000,function()
        func.saveCurrentClothes(fclient.getCloths())
        waitingForSave = false
    end)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETMASCARA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("trocarmascara")
AddEventHandler("trocarmascara",function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 100 then
		if modelo == nil then
			vRP.playAnim(true,{"missfbi4","takeoff_mask"},false)
			Wait(1100)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,1,0,0,2)
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") or GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.playAnim(true,{"misscommon@van_put_on_masks","put_on_mask_ps"},false)
			Wait(1500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,1,parseInt(modelo),parseInt(cor),2)
		end
	end

    timedClothesSave()
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETBLUSA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("trocarblusa")
AddEventHandler("trocarblusa",function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 100 then
		if not modelo then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,8,15,0,2)
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,8,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,8,parseInt(modelo),parseInt(cor),2)
		end
	end

    timedClothesSave()
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETCOLETE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("trocarcolete")
AddEventHandler("trocarcolete",function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 100 then
		if not modelo then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,9,0,0,2)
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,9,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,9,parseInt(modelo),parseInt(cor),2)
		end
	end

    timedClothesSave()
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETJAQUETA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("trocarjaqueta")
AddEventHandler("trocarjaqueta",function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 100 then
		if not modelo then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,11,15,0,2)
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,11,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,11,parseInt(modelo),parseInt(cor),2)
		end
	end

    timedClothesSave()
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETMOCHILA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("trocarmochila")
AddEventHandler("trocarmochila",function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 100 then
		if not modelo then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,5,0,0,2)
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,5,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,5,parseInt(modelo),parseInt(cor),2)
		end
	end

    timedClothesSave()
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETMAOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("trocarmaos")
AddEventHandler("trocarmaos",function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 100 then
		if not modelo then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,3,15,0,2)
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,3,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.playAnim(true,{"clothingtie","try_tie_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,3,parseInt(modelo),parseInt(cor),2)
		end
	end

    timedClothesSave()
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETCALCA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("trocarcalca")
AddEventHandler("trocarcalca",function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 100 then
		if not modelo then
			if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
				vRP.playAnim(true,{"clothingtrousers","try_trousers_neutral_c"},false)
				Wait(2500)
				ClearPedTasks(ped)
				SetPedComponentVariation(ped,4,18,0,2)
			elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
				vRP.playAnim(true,{"clothingtrousers","try_trousers_neutral_c"},false)
				Wait(2500)
				ClearPedTasks(ped)
				SetPedComponentVariation(ped,4,15,0,2)
			end
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.playAnim(true,{"clothingtrousers","try_trousers_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,4,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.playAnim(true,{"clothingtrousers","try_trousers_neutral_c"},false)
			Wait(2500)
			ClearPedTasks(ped)
			SetPedComponentVariation(ped,4,parseInt(modelo),parseInt(cor),2)
		end
	end

    timedClothesSave()
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETACESSORIOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("trocaracessorios")
AddEventHandler("trocaracessorios",function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 100 then
		if not modelo then
			SetPedComponentVariation(ped,7,0,0,2)
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			SetPedComponentVariation(ped,7,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			SetPedComponentVariation(ped,7,parseInt(modelo),parseInt(cor),2)
		end
	end

    timedClothesSave()
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETSAPATOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("trocarsapatos")
AddEventHandler("trocarsapatos",function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 100 and not IsPedInAnyVehicle(ped) then
		if not modelo then
			if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
				vRP.playAnim(false,{"clothingshoes","try_shoes_positive_d"},false)
				Wait(2200)
				SetPedComponentVariation(ped,6,34,0,2)
				Wait(500)
				ClearPedTasks(ped)
			elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
				vRP.playAnim(false,{"clothingshoes","try_shoes_positive_d"},false)
				Wait(2200)
				SetPedComponentVariation(ped,6,35,0,2)
				Wait(500)
				ClearPedTasks(ped)
			end
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.playAnim(false,{"clothingshoes","try_shoes_positive_d"},false)
			Wait(2200)
			SetPedComponentVariation(ped,6,parseInt(modelo),parseInt(cor),2)
			Wait(500)
			ClearPedTasks(ped)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.playAnim(false,{"clothingshoes","try_shoes_positive_d"},false)
			Wait(2200)
			SetPedComponentVariation(ped,6,parseInt(modelo),parseInt(cor),2)
			Wait(500)
			ClearPedTasks(ped)
		end
	end
    timedClothesSave()
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SETCHAPEU
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("trocarchapeu")
AddEventHandler("trocarchapeu",function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 100 then
		if not modelo then
			vRP.playAnim(true,{"veh@common@fp_helmet@","take_off_helmet_stand"},false)
			Wait(700)
			ClearPedProp(ped,0)
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") and parseInt(modelo) ~= 39 then
			vRP.playAnim(true,{"veh@common@fp_helmet@","put_on_helmet"},false)
			Wait(1700)
			SetPedPropIndex(ped,0,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") and parseInt(modelo) ~= 38 then
			vRP.playAnim(true,{"veh@common@fp_helmet@","put_on_helmet"},false)
			Wait(1700)
			SetPedPropIndex(ped,0,parseInt(modelo),parseInt(cor),2)
		end
	end
    timedClothesSave()
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SETOCULOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("trocaroculos")
AddEventHandler("trocaroculos",function(modelo,cor)
	local ped = PlayerPedId()
	if GetEntityHealth(ped) > 100 then
		if not modelo then
			vRP.playAnim(true,{"mini@ears_defenders","takeoff_earsdefenders_idle"},false)
			Wait(500)
			ClearPedTasks(ped)
			ClearPedProp(ped,1)
			return
		end
		if GetEntityModel(ped) == GetHashKey("mp_m_freemode_01") then
			vRP.playAnim(true,{"misscommon@van_put_on_masks","put_on_mask_ps"},false)
			Wait(800)
			ClearPedTasks(ped)
			SetPedPropIndex(ped,1,parseInt(modelo),parseInt(cor),2)
		elseif GetEntityModel(ped) == GetHashKey("mp_f_freemode_01") then
			vRP.playAnim(true,{"misscommon@van_put_on_masks","put_on_mask_ps"},false)
			Wait(800)
			ClearPedTasks(ped)
			SetPedPropIndex(ped,1,parseInt(modelo),parseInt(cor),2)
		end
	end
    timedClothesSave()
end) 