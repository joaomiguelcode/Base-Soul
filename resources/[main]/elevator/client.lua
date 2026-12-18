local elevators = {
    ["HPS"] = {
        {label = "Heliponto", coords = vector3(-2801.55,-54.88,54.81), heading = 240.95},
        {label = "Consultórios", coords = vector3(-2796.0,-62.51,31.37), heading = 240.95},
        {label = "Recepção", coords = vector3(-2779.56,-70.58,18.6), heading = 240.95},
    },
    ["HPN"] = {
        {label = "Consultórios", coords = vector3(1850.39,3683.42,38.59), heading = 31.19},
        {label = "Recepção", coords = vector3(1850.26,3683.61,34.9), heading = 25.52},
        {label = "Garagem", coords = vector3(1850.34,3683.74,23.78), heading = 25.52},
    },
    ["Juridico"] = {
        {label = "Andar 4", coords = vector3(-533.16,1156.0,363.28), heading = 39.69},
        {label = "Andar 3", coords = vector3(-532.68,1155.68,355.7), heading = 221.11},
        {label = "Andar 2", coords = vector3(-532.9,1155.55,347.36), heading = 223.94},
        {label = "Andar 1", coords = vector3(-532.86,1155.57,337.27), heading = 221.11},
        {label = "Andar T", coords = vector3(-535.34,1158.66,325.52), heading = 221.11},
    },

    ["DPS"] = {
        {label = "2º Andar", coords = vector3(-549.27, -2400.8, 21.62), heading = 320.32},
        {label = "1º Andar", coords = vector3(-549.01, -2400.15, 18.16), heading = 320.32},
        {label = "Térreo", coords = vector3(-546.85, -2401.67, 14.76), heading = 314.65},
    },

    ["IMOBILIÁRIA"] = {
        {label = "Recepção", coords = vector3(-1395.92,-480.67,72.03), heading = 192.76},
        {label = "Térreo", coords = vector3(-1379.6,-499.04,33.16), heading = 246.62},
    },

    ["MECHANIC02"] = {
        {label = "Recepção", coords = vector3(2732.46,3508.99,55.25), heading = 343.0},
        {label = "Térreo", coords = vector3(2727.46,3513.63,61.52), heading = 82.21},
    },

    ["Frank"] = {
        {label = "1º andar", coords = vector3(-287.94,-722.7,125.46), heading = 252.29},
        {label = "Térreo", coords = vector3(-304.94,-721.2,28.02), heading = 155.91},
    },

    ["BBB"] = {
        {label = "2º andar", coords = vector3(1087.97,-4509.24,11.27), heading = 252.29},
        {label = "1º andar", coords = vector3(1087.79,-4508.74,5.8), heading = 155.91},
    },

    ["Lounge"] = {
        {label = "Lounge", coords = vector3(-774.96, 313.13, 85.7), heading = 5.67},
        {label = "27° Andar", coords = vector3(-769.18, 336.77, 243.38), heading = 93.55},
    },

    ["Mansão"] = {
        {label = "Térreo", coords = vector3(2038.9, 5158.61, 53.01), heading = 229.61},
        {label = "Primeiro Andar", coords = vector3(2038.9, 5158.63, 58.32), heading = 223.94},
    },

    ["Evento02"] = {
        {label = "Cobertura", coords = vector3(964.98, 58.75, 112.56), heading = 229.61},
        {label = "Térreo", coords = vector3(935.9, 47.16, 81.1), heading = 328.82},
    },

    ["ElevadorMechanic"] = {
        {label = "Cobertura", coords = vector3(839.68, -879.4, 52.42), heading = 2.84},
        {label = "Recepção", coords = vector3(839.83, -908.08, 26.64), heading = 2.84},
    },

    ["Blip de Elevador"] = {
        {label = "Térreo", coords = vector3(3311.86, 5181.29, 18.0), heading = 345.83},
        {label = "Subterrâneo", coords = vector3(3310.52, 5150.54, 3.56), heading = 138.9},
    },

    ["Elevador Casa"] = {
        {label = "Térreo", coords = vector3(-1231.29,508.61,95.66), heading = 104.89},
        {label = "Subterrâneo", coords = vector3(-1202.8,495.0,98.79), heading = 286.3},
    },


}

local elevatorMenuOpen = false
local currentElevator = nil

function OpenElevatorMenu(elevatorId)
    if not elevators[elevatorId] then 
        print("Elevador não encontrado:", elevatorId)
        return 
    end
    
    elevatorMenuOpen = true
    currentElevator = elevatorId
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "open",
        floors = elevators[elevatorId],
        elevatorName = elevatorId
    })
end

function CloseElevatorMenu()
    elevatorMenuOpen = false
    currentElevator = nil
    SetNuiFocus(false, false)
    SendNUIMessage({action = "close"})
end

RegisterNUICallback('selectFloor', function(data, cb)
    if not currentElevator then 
        cb('error')
        return 
    end
    
    print("Callback selectFloor recebido - Elevador:", currentElevator, "Andar:", data.floor)
    local floorIndex = tonumber(data.floor)
    local floor = elevators[currentElevator][floorIndex]
    
    if floor then
        print("Teleportando para:", floor.label, "no elevador", currentElevator)
        local ped = PlayerPedId()
        DoScreenFadeOut(300)
        Citizen.Wait(300)
        SetEntityCoords(ped, floor.coords.x, floor.coords.y, floor.coords.z)
        SetEntityHeading(ped, floor.heading or 0.0)
        Citizen.Wait(300)
        DoScreenFadeIn(300)
    else
        print("Andar inválido:", data.floor, "para elevador", currentElevator)
    end
    
    CloseElevatorMenu()
    cb('ok')
end)

RegisterNUICallback('closeMenu', function(data, cb)
    CloseElevatorMenu()
    cb('ok')
end)

Citizen.CreateThread(function()
    while true do
        wait = 999
        local ped = PlayerPedId()
        local pedCoords = GetEntityCoords(ped)
        for elevatorId, floors in pairs(elevators) do
            for i, floor in ipairs(floors) do
                local dist = #(pedCoords - floor.coords)
                if dist < 1.5 and not elevatorMenuOpen then
                    wait = 4
                    DrawText3D(floor.coords.x, floor.coords.y, floor.coords.z + 0.5, "[E] Usar Elevador")
                    
                    if IsControlJustReleased(0, 38) then -- tecla E
                        OpenElevatorMenu(elevatorId)
                    end
                end
            end
        end
        Citizen.Wait(wait)
    end
end)

function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(7, 99, 236, 0.1)
        SetTextEntry("STRING")
        SetTextCentre(true)
        AddTextComponentString(text)
        DrawText(_x, _y)
        local factor = (string.len(text)) / 370
        DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 0, 0, 0, 75)
    end
end