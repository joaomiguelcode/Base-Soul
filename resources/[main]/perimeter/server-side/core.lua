-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Creative = {}
Tunnel.bindInterface("perimeter",Creative)
vKEYBOARD = Tunnel.getInterface("keyboard")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Perimeters = {}
local PerimeterTimers = {} -- Armazena os timers de remoção automática
-----------------------------------------------------------------------------------------------------------------------------------------
-- GENERATESTRING
-----------------------------------------------------------------------------------------------------------------------------------------
function GenerateString(Format)
    local Number = ""
    for i = 1, #Format do
        if string.sub(Format, i, i) == "D" then
            Number = Number..string.char(string.byte("0") + math.random(0,9))
        elseif "L" == string.sub(Format, i, i) then
            Number = Number..string.char(string.byte("A") + math.random(0,25))
        else
            Number = Number..string.sub(Format, i, i)
        end
    end
    return Number
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADINITPERIMETERS
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    local Consult = vRP.GetSrvData("Perimeters",true)
    local CurrentTime = os.time()
    local TwentyMinutes = 1200
    
    for k,v in pairs(Consult) do
        if not v.CreatedAt or (CurrentTime - v.CreatedAt) < TwentyMinutes then
            Perimeters[k] = {
                Passport = v.Passport,
                Name = v.Name,
                Distance = v.Distance,
                Coords = vec3(v.Coords.x,v.Coords.y,v.Coords.z),
                CreatedAt = v.CreatedAt or CurrentTime
            }
            
            if v.CreatedAt then
                local TimeLeft = TwentyMinutes - (CurrentTime - v.CreatedAt)
                if TimeLeft > 0 then
                    SetTimeout(TimeLeft * 1000, function()
                        if Perimeters[k] then
                            TriggerEvent("perimeter:AutoRemove", k)
                        end
                    end)
                    PerimeterTimers[k] = true
                end
            end
        else
        end
    end

    TriggerClientEvent("perimeter:List",-1,Perimeters)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PERIMETROS
-----------------------------------------------------------------------------------------------------------------------------------------
function Creative.Perimeters()
    return Perimeters
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PERIMETER:NEW
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("perimeter:New")
AddEventHandler("perimeter:New",function()
    local Source = source
    if Source and not exports.admin:checkAndRegisterEventUsage(Source, 'perimeter:New') then
		return
	end

    local Passport = vRP.Passport(Source)
    if not Passport or not vRP.HasGroup(Passport,"Police") then return end

    local Keyboard = vKEYBOARD.keySingle(Source,"Nome:")
    if Keyboard then
        local Name = Keyboard[1]
        local Distance = 250 -- Distância fixada em 250

        if not Name or string.len(Name) < 3 then
            TriggerClientEvent("Notify",Source,"dps","O nome do perímetro deve ter ao menos <b>3 caracteres</b>.",8000)
            return
        end

        local Selected
        repeat
            Selected = GenerateString("DDLLDDLL")
        until Selected and not Perimeters[Selected]

        Perimeters[Selected] = {
            Passport = Passport,
            Name = Name,
            Distance = Distance,
            Coords = GetEntityCoords(GetPlayerPed(Source)),
            CreatedAt = os.time()
        }

        vRP._SetSrvData("Perimeters",Perimeters,true)

        TriggerClientEvent("perimeter:Add",-1,Selected,Perimeters[Selected])
        TriggerClientEvent("dynamic:AddButton",Source,Name,"Remover o perímetro.","perimeter:Remove",Selected,"perimeter",true)

        TriggerClientEvent("Notify",-1,"dps","O Perímetro <b>"..Name.."</b> encontra-se fechado para circulação. Qualquer tentativa de aproximação será considerada <b>hostil</b>. Este será o <b>único aviso</b>.",15000)

        SendPerimeterCreatedWebhook(Passport, Selected, Name, Perimeters[Selected].Coords)
        SetTimeout(1200000, function()
            if Perimeters[Selected] then
                TriggerEvent("perimeter:AutoRemove", Selected)
            end
        end)
        PerimeterTimers[Selected] = true
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PERIMETER:REMOVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("perimeter:Remove")
AddEventHandler("perimeter:Remove",function(Selected)
    local Source = source
    if Source and not exports.admin:checkAndRegisterEventUsage(Source, 'perimeter:Remove') then
		return
	end
    
    local Passport = vRP.Passport(Source)
    if not Perimeters[Selected] or not Passport or not vRP.HasGroup(Passport,"Police") then return end

    TriggerClientEvent("Notify",-1,"dps","Informamos que o perímetro <b>"..Perimeters[Selected].Name.."</b> encontra-se liberado para circulação, agradecemos pela colaboração.",15000)

    local PerimeterName = Perimeters[Selected].Name
    Perimeters[Selected] = nil
    PerimeterTimers[Selected] = nil
    vRP._SetSrvData("Perimeters",Perimeters,true)

    TriggerClientEvent("perimeter:Remove",-1,Selected)
    TriggerClientEvent("dynamic:Close",Source)
    

    SendPerimeterRemovedWebhook(Passport, Selected, PerimeterName, false)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PERIMETER:AUTOREMOVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("perimeter:AutoRemove")
AddEventHandler("perimeter:AutoRemove",function(Selected)
    local source = source
    if source and not exports.admin:checkAndRegisterEventUsage(source, 'perimeter:AutoRemove') then
		return
	end

    if Perimeters[Selected] then
        local PerimeterName = Perimeters[Selected].Name
        local PerimeterPassport = Perimeters[Selected].Passport
        
        TriggerClientEvent("Notify",-1,"dps","O perímetro <b>"..PerimeterName.."</b> foi automaticamente aberto após 20 minutos. A área está liberada para circulação.",15000)
        
        Perimeters[Selected] = nil
        PerimeterTimers[Selected] = nil
        vRP._SetSrvData("Perimeters",Perimeters,true)
        
        TriggerClientEvent("perimeter:Remove",-1,Selected)

        SendPerimeterRemovedWebhook(PerimeterPassport, Selected, PerimeterName, true)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Connect",function(Passport,Source)
    TriggerClientEvent("perimeter:List",Source,Perimeters)
end)
