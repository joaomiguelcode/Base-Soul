local Action = {}
local AutoPriority = {
    ["Soul"] = 90,
    ["Diamante"] = 80,
    ["Praiano"] = 80,
    ["Kwpass"] = 80,
    ["Gvypass"] = 80,
    ["Mario"] = 80,
    ["Pascoa"] = 80,
    ["Pernalonga"] = 80,
    ["Lolabugs"] = 80,
    ["Lola"] = 80,
    ["Fnaf"] = 80,
    ["Folia"] = 80,
    ["Panico"] = 80,
    ["SagradoProfano"] = 80,
    ["Bloquinho"] = 80,
    ["Spkids"] = 80,
    ["Solzinho"] = 70,
    ["Police32"] = 80,
    ["Police16"] = 60,
    ["Esmeralda"] = 50,
    ["Rubi"] = 40,
    ["Ouro"] = 30,
    ["Prata"] = 20,
    ["DoadorHp"] = 50,
    ["DoadorMec"] = 50
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- GROUPS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Groups()
    return Groups
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DATAGROUPS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.DataGroups(Permission)
    return vRP.GetSrvData("Permissions:"..Permission)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GetUserType(Passport,Type)
    for k,v in pairs(Groups) do
        local Datatable = vRP.GetSrvData("Permissions:"..k)
        if Groups[k]["Type"] and Groups[k]["Type"] == Type and Datatable[tostring(Passport)] then
            return k
        end
    end
    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- HIERARCHY
-----------------------------------------------------------------------------------------------------------------------------------------

---@param Permission string
---@return table | boolean
function vRP.Hierarchy(Permission)
    if Groups[Permission] and Groups[Permission]["Hierarchy"] then
        return Groups[Permission]["Hierarchy"]
    end
    return false
end

---@param Passport string
---@param Permission string
---@return number | boolean
function vRP.GetHierarchy(Passport, Permission)
    local Datatable = vRP.GetSrvData("Permissions:"..Permission)
    if Datatable and Datatable[tostring(Passport)] then
        return Datatable[tostring(Passport)]
    end
    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- NUMPERMISSION
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.NumPermission(Permission, Level, includeAction)
    local Amount = 0
    local Services = {}

    for i, v in pairs(vRP.Players()) do
        local Passport = vRP.Passport(v)

        local shouldInclude = vRP.HasService(Passport, Permission)
        if not includeAction then
            shouldInclude = shouldInclude and not vRP.HasAction(Passport)
        end
        
        if shouldInclude then
            if not Level or vRP.HasLevel(Passport, Permission, Level) then
                Amount = Amount + 1
                Services[Passport] = v
            end
        end
    end

    return Services, Amount
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVICETOGGLE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.ServiceToggle(Source,Passport,Permission,Silenced)
    if (Characters[Source] and Groups[Permission]) and Groups[Permission]["Service"] then
        if Groups[Permission]["Service"][tostring(Passport)] == Source then

            vRP.ServiceLeave(Source,tostring(Passport),Permission,Silenced)
            exports["vrp"]:Embed(Permission.."-Ponto", "**Passaporte:** "..Passport.."\n**Horário:** "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),9317187)
        else
            if vRP.HasGroup(tostring(Passport),Permission) and not Groups[Permission]["Service"][tostring(Passport)] then
                exports["vrp"]:Embed(Permission.."-Ponto", "**Passaporte:** "..Passport.."\n**Horário:** "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),3042892)
                vRP.ServiceEnter(Source,tostring(Passport),Permission,Silenced)
            end
        end
    end
end


local servicesIntegration = {
    mdt = {},
	hospital = {},
}
CreateThread(function()
	if GetResourceState("heyy_mdt") == "started" then
		servicesIntegration.mdt = exports.heyy_mdt:GetHierarchy()
	end
	if GetResourceState("heyy_hospital") == "started" then
		servicesIntegration.hospital = exports.heyy_hospital:GetHierarchy()
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVICEENTER
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.ServiceEnter(Source,Passport,Permission,Silenced)
    if Characters[Source] then
        if ClientState[Permission] then
            Player(Source)["state"][Permission] = true
            TriggerClientEvent("service:Label",Source,Permission,"Sair de Serviço")
        end

        if Groups[Permission]["JoinService"] then
            Player(Source)["state"][Permission] = true
        end

        if GroupBlips[Permission] then
            TriggerEvent("blipsystem:Enter",Source,Permission,true)
        end

        if Groups[Permission] ~= nil then
            if Groups[Permission]["Salary"] then
                TriggerEvent("Salary:Add", tostring(Passport),Permission)
            end
            if Groups[Permission]["Service"] then
                Groups[Permission]["Service"][tostring(Passport)] = Source
            end
        end

        if not Silenced then
            TriggerClientEvent("Notify",Source,"sucess","Entrou em serviço.",false,5000)
        end

        -- if Permission == "Admin" then
        --     vRP.AddFiveGuardGroup(Source, "Admin-1")
        -- end

        if servicesIntegration.mdt[Permission] then
            TriggerEvent("heyy_mdt:setOnDuty", Passport, true)
        end
        if servicesIntegration.hospital[Permission] then
            TriggerEvent("heyy_hospital:setOnDuty", Passport, true)
        end
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVICELEAVE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.ServiceLeave(Source,Passport,Permission,Silenced)
    if Characters[Source] then
        if ClientState[Permission] then
            Player(Source)["state"][Permission] = false
            TriggerClientEvent("service:Label",Source,Permission,"Sair de Serviço")
        end
        if GroupBlips[Permission] then
            TriggerEvent("blipsystem:Exit",Source)
            TriggerClientEvent("radio:outServers",Source)
        end

        if vRP.HasAction(Passport) then
            vRP.SetAction(Passport,false)
        end

        if Groups[Permission] and Groups[Permission]["Salary"] then
            TriggerEvent("Salary:Remove",tostring(Passport),Permission)
        end
        if Groups[Permission]["Service"] and Groups[Permission]["Service"][tostring(Passport)] then
            Groups[Permission]["Service"][tostring(Passport)] = nil
        end
        if not Silenced then
            TriggerClientEvent("Notify",Source,"sucess","Saiu de serviço.",false,5000)
        end

        if Permission == "Admin" then
            vRP.RemoveFiveGuardGroup(Source)
        end

        if servicesIntegration.mdt[Permission] then
            TriggerEvent("heyy_mdt:setOnDuty", Passport, false)
        end
        if servicesIntegration.hospital[Permission] then
            TriggerEvent("heyy_hospital:setOnDuty", Passport, false)
        end
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETPERMISSION
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.SetPermission(Passport,Permission,Level,Mode) 
    local Datatable = vRP.GetSrvData("Permissions:"..Permission)
    if Groups[Permission] then
        if Mode then
            if "Demote" == Mode then
                Datatable[tostring(Passport)] = Datatable[tostring(Passport)] + 1
                
                if Datatable[tostring(Passport)] > #Groups[Permission]["Hierarchy"] then
                    Datatable[tostring(Passport)] = #Groups[Permission]["Hierarchy"]
                end
            else
                Datatable[tostring(Passport)] = Datatable[tostring(Passport)] - 1
                
                if Datatable[tostring(Passport)] > #Groups[Permission]["Hierarchy"] then
                    Datatable[tostring(Passport)] = #Groups[Permission]["Hierarchy"]
                end
            end
        else
            if Level then
                Level = parseInt(Level)
                if #Groups[Permission]["Hierarchy"] < Level then 
                    Level = #Groups[Permission]["Hierarchy"]
                    Datatable[tostring(Passport)] = Level
                else
                    Datatable[tostring(Passport)] = Level
                end
            end
            if not Level then
                Datatable[tostring(Passport)] = #Groups[Permission]["Hierarchy"]
            end
        end
        vRP.ServiceEnter(vRP.Source(Passport),tostring(Passport),Permission,true)
        vRP.Query("entitydata/SetData",{ dkey = "Permissions:"..Permission,dvalue = json.encode(Datatable) })
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVEPERMISSION
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.RemovePermission(Passport,Permission)
    local Datatable = vRP.GetSrvData("Permissions:"..Permission)
    if Groups[Permission] then
        if Groups[Permission]["Service"] and Groups[Permission]["Service"][tostring(Passport)] then
            Groups[Permission]["Service"][tostring(Passport)] = nil
        end
        if Datatable[tostring(Passport)] then
            Datatable[tostring(Passport)] = nil
            vRP.ServiceLeave(vRP.Source(tostring(Passport)),tostring(Passport),Permission,true)
            vRP.Query("entitydata/SetData",{ dkey = "Permissions:"..Permission,dvalue = json.encode(Datatable) })
        end
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- HASPERMISSION
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.HasPermission(Passport,Permission,Level) 
    local Datatable = vRP.GetSrvData("Permissions:"..Permission)
    if Datatable[tostring(Passport)] then
        if not Level or not (Datatable[tostring(Passport)] > Level) then
            return true
        end
    end
    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- HASGROUP
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.HasGroup(Passport,Permission,Level)
    if Groups[Permission] then
        for k, v in pairs(Groups[Permission].Parent) do
            if Groups[k] then
                local Datatable = vRP.GetSrvData("Permissions:"..k)
                if Datatable[tostring(Passport)] then
                    if not Level or not (Datatable[tostring(Passport)] > Level) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

function vRP.HasLevel(Passport,Permission,Level)
    if Groups[Permission] then
        local Datatable = vRP.GetSrvData("Permissions:"..Permission)
        if Datatable[tostring(Passport)] then
            if Level and (Datatable[tostring(Passport)] == Level) then
                return true
            end
        end
    end
    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- HASSERVICE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.HasService(Passport,Permission)
    if Groups[Permission] then
        for k, v in pairs(Groups[Permission].Parent) do
            if Groups[k] and Groups[k]["Service"][tostring(Passport)] then
                return true
            end
        end
    end
    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SetAction POLICE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.SetAction(Passport,Status)
    Action[Passport] = (Status and true or nil)
    local source = vRP.Source(Passport)
    if source then
        Player(source)["state"]["Action"] = (Status and true or nil)
    end
end

function vRP.HasAction(Passport)
    if Action[Passport] then
        return true
    end
    return false
end

function vRP.NumAction()
    local Amount = 0
    local Services = {}

    for Passport,_ in pairs(Action) do
        if Action[Passport] then
            Amount = Amount + 1
            Services[Passport] = vRP.Source(Passport)
        end
    end

    return Services,Amount
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKGROUP
-----------------------------------------------------------------------------------------------------------------------------------------
local GroupsPermissions = { 
    ["Eventos"] = { ["permCar"] = true,['permLimparinv'] = true,["permPresente"] = true,["permItem"] = true,["permTp"] = true,["permGod"] = true,["permNation"] = true,["permKitPvp"] = true,["permOutros"] = true,["permAnims"] = true },
    ["Peds"] = { ["permItem"] = true, ["permSkin"] = true },
    ["Clevel"] = { ["permItem"] = true,["permTp"] = true,["permGod"] = true,["permNation"] = true,["permKitPvp"] = true,["permOutros"] = true,["permAnims"] = true, ["Cor"] = true, ["Attachs"] = true },

    ["RespHp"] = {['Obstetra'] = true, ['Cirurgia'] = true, ['Bombeiro'] = true, ["permGroup"] = true },

    ["Tiktok01"] = { ["Cam"] = true, ["Som"] = true, ["Mochila"] = true, ["Roupa"] = true, ["Verificado"] = true },
    ["Tiktok02"] = { ["Cam"] = true, ["Som"] = true, ["Mochila"] = true, ["Roupa"] = true, ["Verificado"] = true },

    ["Jornal"] = { ["Cam"] = true },
    ["AZZA"] = { ["Cam"] = true },
    ["Cam"] = { ["Cam"] = true },
	["Tiktok"] = { ["Cam"] = true, ["Som"] = true, ["Mochila"] = true, ["Roupa"] = true },
	["Fotografo"] = { ["Mochila"] = true, ["Roupa"] = true },
	["Police16"] = { ["Mochila"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Cor"] = true, ["Roupa"] = true, },
    ["Police32"] = { ["Mochila"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Cor"] = true, ["Roupa"] = true, },
    ["DoadorMec"] = { ["Mochila"] = true },
    ["DoadorHp"] = { ["Mochila"] = true },
	["Vipkids"] = { ["Mochila"] = true },
	["Influencerv"] = { ["Cam"] = true, ["Roupa"] = true, ["Mochila"] = true },
    ["Streamer"] = { ["Cam"] = true, ["Roupa"] = true, ["Mochila"] = true },
	["Streamer1"] = { ["Cam"] = true, ["Roupa"] = true, ["Mochila"] = true },
	["Streamer2"] = { ["Cam"] = true, ["Roupa"] = true, ["Mochila"] = true },
	["Streamer3"] = { ["Cam"] = true, ["Roupa"] = true, ["Mochila"] = true },
	["Modelo"] = { ["Cam"] = true, ["Roupa"] = true },
    ["Creator"] = { ["Cam"] = true, ["Roupa"] = true, ["Mochila"] = true },
	["Influencer"] = { ["Cam"] = true, ["Roupa"] = true, ["Mochila"] = true },
	["Influencerp"] = { ["Attachs2"] =  true, ["Cor"] = true, ["Cam"] = true, ["Roupa"] = true, ["Mochila"] = true },
	["Boost"] = { ["Attachs"] = true, ["Roupa"] = true, ["Som"] = true },
	["Booster"] = { ["Attachs"] = true, ["Roupa"] = true, ["Som"] = true },
	["Attachs"] = { ["Attachs"] = true },
	["Attachs2"] = { ["Attachs2"] = true },
    ["Baby"] = { ["Mochila"] = true },
    ["BabyAdvanced"] = { ["Mochila"] = true },
	["Bronze"] = { ["Cor"] = true, ["Roupa"] = true },
	["Prata"] = { ["Cor"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Verificado"] = true },
	["Ouro"] = { ["Cor"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true },
	["Platina"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true },
	["Diamante"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true },
    ["Praiano"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true, ["Som"] = true },
    ["Kwpass"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true, ["Som"] = true },
    ["Gvypass"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true, ["Som"] = true },
    ["Mario"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true, ["Som"] = true },
    ["Lolabugs"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true, ["Som"] = true },
    ["Pernalonga"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true, ["Som"] = true },
    ["Pascoa"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true, ["Som"] = true },
    ["Lola"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true, ["Som"] = true },
    ["Fnaf"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true, ["Som"] = true },
    ["Folia"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true, ["Som"] = true },
    ["Panico"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true, ["Som"] = true },
    ["SagradoProfano"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true, ["Som"] = true },
    ["Bloquinho"] = { ["Mochila"] = true, ["Verificado"] = true },
    ["Spkids"] = { ["Mochila"] = true, ["Verificado"] = true },
	["Solzinho"] = { ["Mochila"] = true, ["Verificado"] = true },
	["Rubi"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true },
	["Esmeralda"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true },
	["Soul"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true },
	["Advanced"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Verificado"] = true },
    ["Xtranho"] = { ["Mochila"] = true },
    ["Runners"] = { ["Mochila"] = true },
    ["Brasil"] = { ["Mochila"] = true },
    ["Valorant"] = { ["Mochila"] = true },
    ["Bobesponja"] = { ["Mochila"] = true },
    ["Chihiro"] = { ["Mochila"] = true },
    ["Ohana"] = { ["Mochila"] = true },
    ["Hellokitty"] = { ["Mochila"] = true },
    ["Labubu"] = { ["Mochila"] = true },
    ["Grinch"] = { ["Mochila"] = true, ["Attachs"] = true },
    ["Natal"] = { ["Mochila"] = true, ["Attachs"] = true, ["Cor"] = true },
    ["Stranger"] = { ["Mochila"] = true, ["Attachs"] = true, ["Attachs2"] = true },
    ["Friends"] = { ["Mochila"] = true, ["Attachs"] = true },
    ["Babystranger"] = { ["Mochila"] = true },
    ["Babygrinch"] = { ["Mochila"] = true },
    ["Babynatal"] = { ["Mochila"] = true },
    ["StreamerT1"] = { ["Cor"] = true, ["Som"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Cam"] = true, ["Verificado"] = true },
    ["StreamerP1"] = { ["Som"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Cam"] = true, ["Verificado"] = true },
    ["StreamerT2"] = { ["Cor"] = true, ["Som"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Cam"] = true, ["Verificado"] = true },
    ["StreamerT3"] = { ["Cor"] = true, ["Som"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Cam"] = true, ["Verificado"] = true },
    ["StreamerT4"] = { ["Cor"] = true, ["Som"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Cam"] = true, ["Verificado"] = true },
    ["StreamerT1Ped"] = { ["Cor"] = true, ["Som"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Cam"] = true, ["Verificado"] = true },
    ["StreamerT2Ped"] = { ["Cor"] = true, ["Som"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Cam"] = true, ["Verificado"] = true },
    ["StreamerT3Ped"] = { ["Cor"] = true, ["Som"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Cam"] = true, ["Verificado"] = true },
    ["StreamerT4Ped"] = { ["Cor"] = true, ["Som"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Cam"] = true, ["Verificado"] = true },

    ["Influencert1"] = { ["Cam"] = true },
    ["InfluencerKidst1"] = { ["Cam"] = true }, 

    ["Influencert2"] = { ["Som"] = true, ["Cam"] = true, ["Roupa"] = true },
    ["InfluencerKidst2"] = { ["Som"] = true, ["Cam"] = true, ["Roupa"] = true },

    ["Influencert3"] = { ["Som"] = true, ["Roupa"] = true, ["Cam"] = true, ["Verificado"] = true },
    ["InfluencerKidst3"] = { ["Som"] = true, ["Roupa"] = true, ["Cam"] = true, ["Verificado"] = true },

    ["Influencert4"] = { ["Cor"] = true, ["Som"] = true, ["Roupa"] = true, ["Attachs2"] = true, ["Mochila"] = true, ["Cam"] = true, ["Verificado"] = true },
    ["InfluencerKidst4"] = { ["Cor"] = true, ["Som"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Cam"] = true, ["Verificado"] = true },

    ["Influencert5"] = { ["Cor"] = true, ["Som"] = true, ["Roupa"] = true, ["Attachs2"] = true, ["Mochila"] = true, ["Cam"] = true, ["Verificado"] = true },
    ["InfluencerKidst5"] = { ["Cor"] = true, ["Som"] = true, ["Roupa"] = true, ["Mochila"] = true, ["Cam"] = true, ["Verificado"] = true },


    -- VIPS FACS
    ["Droga06"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Contrabando03"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Contrabando04"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Lavagem03"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Contrabando07"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Droga01"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Droga05"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Muni01"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Muni04"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Arma01"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Arma02"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Arma05"] = { ["Cor"] = true, ["Attachs2"] = true, ["Attachs"] = true },
    ["Droga07"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Arma06"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Muni03"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Muni02"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Muni06"] = { ["Cor"] = true, ["Attachs"] = true, ["Mochila"] = true },
    ["Lavagem05"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Lavagem06"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Desmanche01"] = { ["Cor"] = true, ["Attachs"] = true },
    ["Desmanche05"] = { ["Cor"] = true, ["Attachs"] = true },
    ["TagSoul"] = { ["Attachs"] = true, ["Mochila"] = true, ["Som"] = true },

}

function vRP.CheckGroup(Passport,Type)
	if Passport then
		for Group,Table in pairs(GroupsPermissions) do
			if vRP.HasGroup(Passport,Group) and GroupsPermissions[Group][Type] then
				return true
			end 
		end
	end

    return false
end 
-----------------------------------------------------------------------------------------------------------------------------------------
-- GROUPNAME
-----------------------------------------------------------------------------------------------------------------------------------------
function tvRP.GroupName(Group)
    if Group then
        if Groups[Group]["Name"] then
            return Groups[Group]["Name"]
        end
    end

    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GROUPBYNAME
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GroupByName(Group)
    if Group then
        for Name,Table in pairs(Groups) do
            if Group == Table["Name"] then
                return Name
            end
        end
    end

    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GROUPTYPE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GroupType(Group)
    if Group then
        if not Groups[Group] then
            return false
        end
        
        if Groups[Group]["Level"] then
            return Groups[Group]["Level"]
        end
    end

    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GROUPTYPE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.CheckType(Passport,Type)
    if Passport and Type then
        for Name,Table in pairs(Groups) do
            if Groups[Name]["Level"] then
                if Groups[Name]["Level"] == Type then
                    if vRP.HasGroup(Passport,Name) then
                        return true
                    end
                end
            end
        end
    end

    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
-- AddEventHandler("Connect",function(Passport, Source)
--     for Group,Table in pairs(Groups) do
--         if vRP.HasPermission(tostring(Passport), Group) then
--             if Groups[Group]["JoinService"] then
--                 vRP.ServiceEnter(Source,tostring(Passport),Group,true)
--             elseif Groups[Group]["JoinService"] == nil then
--                 vRP.ServiceEnter(Source,tostring(Passport),Group,true)
--             end
--         end
--     end
-- end)

local PoliceSecondaryGroups = { "Altocomando", "UICR", "GOT", "COE", "GRR", "ROCAM", "GRA", "APH", "DIP" }
local AutoPriority = {
    ["Soul"] = 90,
    ["Diamante"] = 80,
    ["Praiano"] = 80,
    ["Kwpass"] = 80,
    ["Gvypass"] = 80,
    ["Mario"] = 80,
    ["Lolabugs"] = 80,
    ["Pascoa"] = 80,
    ["Pernalonga"] = 80,
    ["Lola"] = 80,
    ["Fnaf"] = 80,
    ["Folia"] = 80,
    ["Panico"] = 80,
    ["SagradoProfano"] = 80,
    ["Bloquinho"] = 80,
    ["Spkids"] = 80,
    ["Solzinho"] = 70,
    ["Police32"] = 80,
    ["Police16"] = 60,
    ["Esmeralda"] = 50,
    ["Rubi"] = 40,
    ["Ouro"] = 30,
    ["Prata"] = 20,
    ["DoadorHp"] = 50,
    ["DoadorMec"] = 50
}

AddEventHandler("Connect", function(Passport, Source)
    ---------------------------------------------------------------------
    -- PRIORIDADE AUTOMÁTICA NO LOGIN (com base nos cargos existentes)
    ---------------------------------------------------------------------

    local newPriority = 0

    -- verifica TODAS permissões do jogador
    for PermName,_ in pairs(Groups) do
        if vRP.HasPermission(tostring(Passport), PermName) then
            if AutoPriority[PermName] then
                newPriority = math.max(newPriority, AutoPriority[PermName])
            end
        end
    end

    -- atualiza no banco
    if newPriority > 0 then
        exports.oxmysql:execute(
                "UPDATE accounts SET priority = ? WHERE id = ?",
                { newPriority, Passport }
            )
    end
    ---------------------------------------------------------------------
    -- EVENTO ORIGINAL (NÃO MEXA)
    ---------------------------------------------------------------------
    for Group,Table in pairs(Groups) do
        if vRP.HasPermission(tostring(Passport), Group) then
            if Groups[Group]["JoinService"] then
                vRP.ServiceEnter(Source,tostring(Passport),Group,true)
            elseif Groups[Group]["JoinService"] == nil then
                vRP.ServiceEnter(Source,tostring(Passport),Group,true)
            end

            if Groups[Group]["RequestService"] then
                if vRP.Request(Source,'Deseja voltar em serviço de '..Group.." ?") then
                    vRP.ServiceEnter(Source,tostring(Passport),Group,true)
                    TriggerClientEvent("chat:setServiceState", Source, Group, true)
                    TriggerClientEvent("Notify", Source, "sucess", "Você voltou em serviço.", false, 5000)
                    if Group == "Police" then
                        for _, secGroup in ipairs(PoliceSecondaryGroups) do
                            if vRP.HasPermission(tostring(Passport), secGroup) then
                                vRP.ServiceEnter(Source,tostring(Passport),secGroup,true)
                                TriggerClientEvent("chat:setServiceState", Source, secGroup, true)
                            end
                        end
                    end
                end
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect", function(Passport,Source)
    for k, v in pairs(Groups) do
        if Groups[k]["Service"] and Groups[k]["Service"][tostring(Passport)] ~= nil then
            if GroupBlips[k] then
                TriggerEvent("markers:Exit",Source)
            end
            Groups[k]["Service"][tostring(Passport)] = false
            if vRP.HasAction(Passport) then
                vRP.SetAction(Passport,false)
            end
        end
        
        if Groups[k] and Groups[k]["Salary"] then
            TriggerEvent("Salary:Remove",tostring(Passport),k)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RESOURCESTART
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("onResourceStart",function(Resource)
    if "vrp" == Resource then
        Wait(3000)
    end
end)