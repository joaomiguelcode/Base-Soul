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
Soul = {}
Tunnel.bindInterface("relationship",Soul)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PREPARES
-----------------------------------------------------------------------------------------------------------------------------------------
vRP._Prepare("deleteRealtionship", "DELETE FROM relationship WHERE Passport = @Passport")
vRP._Prepare("findRelationship", "SELECT * FROM relationship WHERE Passport = @Passport")
vRP._Prepare("updateRelationship", "UPDATE relationship SET status = @status WHERE Passport = @Passport")
vRP._Prepare("findOtherRelationship", "SELECT * FROM relationship WHERE OtherPassport = @OtherPassport")
vRP._Prepare("insertRelationship", "INSERT INTO relationship(Passport,status,OtherPassport) VALUES(@Passport,@status,@OtherPassport)")
-----------------------------------------------------------------------------------------------------------------------------------------
-- RELATIONSHIP:AFFAIR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("relationship:Affair")
AddEventHandler("relationship:Affair", function(source)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    local Identity = vRP.Identity(Passport)
    if not Identity then return end

    local ClosestPed = vRPC.ClosestPed(source,2)
    if not ClosestPed then return end

    local OtherPassport = vRP.Passport(ClosestPed)
    if not OtherPassport then return end

    local OtherIdentity = vRP.Identity(OtherPassport)
    if not OtherIdentity then return end
    
    -- local Consult = vRP.Query("findRelationship", { Passport = Passport })
    local Consult = exports.cacheaside:Get("relationship:findRelationship",Passport, {  
        query = {"SELECT * FROM relationship WHERE Passport = ?", { Passport }},
        default = {}    
    })
    -- local OtherConsult = vRP.Query("findOtherRelationship", { OtherPassport = OtherPassport })
    local OtherConsult = exports.cacheaside:Get("relationship:findOtherRelationship",OtherPassport, {  
        query = {"SELECT * FROM relationship WHERE OtherPassport = ?", { OtherPassport }},
        default = {}    
    })

    if Consult[1] == nil and OtherConsult[1] == nil then
        vRPC._playAnim(ClosestPed, false, { "rcmme_tracey1","nervous_loop" }, true)
        vRPC._playAnim(source, false, { "amb@medic@standing@kneel@idle_a","idle_a" }, true)
        if vRP.Request(ClosestPed,"Você aceita namorar com <b>"..Identity["name"].." "..Identity["name2"].."</b>?") then

            vRP._Query("insertRelationship", { Passport = Passport, status = 1, OtherPassport = OtherPassport })
            vRP._Query("insertRelationship", { Passport = OtherPassport, status = 1, OtherPassport = Passport })

            exports.cacheaside:Delete("relationship:findRelationship",Passport)
            exports.cacheaside:Delete("relationship:findRelationship",OtherPassport)
            exports.cacheaside:Delete("relationship:findOtherRelationship",OtherPassport)

            TriggerClientEvent("Notify",source,"sucesso","<b>"..OtherIdentity["name"].." "..OtherIdentity["name2"].."</b> Aceitou seu pedido de namoro! Parabéns aos pombinhos!")
            TriggerClientEvent("Notify",ClosestPed,"sucesso","Parabéns aos pombinhos! Agora você está namorando com <b>"..Identity["name"].." "..Identity["name2"].."</b>.")

            vRP._GiveItem(Passport,"aliancaprata",1,true)
            vRP._GiveItem(OtherPassport,"aliancaprata",1,true)
        else 
            TriggerClientEvent("Notify",source,"negado","Parece que a pessoa recusou a solicitação.")
        end
    else
        TriggerClientEvent("Notify",source,"negado","Parece que você ou a outra pessoa já está em um outro relacionamento.")
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RELATIONSHIP:ENGAGEMENT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("relationship:Engagement")
AddEventHandler("relationship:Engagement", function(source)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    local Identity = vRP.Identity(Passport)
    if not Identity then return end

    local ClosestPed = vRPC.ClosestPed(source,2)
    if not ClosestPed then return end

    local OtherPassport = vRP.Passport(ClosestPed)
    if not OtherPassport then return end

    local OtherIdentity = vRP.Identity(OtherPassport)
    if not OtherIdentity then return end
    -- local Consult = vRP.Query("findRelationship", { Passport = Passport })
    local Consult = exports.cacheaside:Get("relationship:findRelationship",Passport, {  
        query = {"SELECT * FROM relationship WHERE Passport = ?", { Passport }},
        default = {}    
    })
    -- local OtherConsult = vRP.Query("findOtherRelationship", { OtherPassport = OtherPassport })
    local OtherConsult = exports.cacheaside:Get("relationship:findOtherRelationship",OtherPassport, {  
        query = {"SELECT * FROM relationship WHERE OtherPassport = ?", { OtherPassport }},
        default = {}    
    })

    if Consult[1] == nil and OtherConsult[1] == nil then
        TriggerClientEvent("Notify",source,"negado","Você deve pedir está pessoa em namoro antes de pedir ela em casamento!")
    else
        if OtherPassport == Consult[1]["OtherPassport"] and Consult[1]["status"] == 1 then
            vRPC._playAnim(ClosestPed, false, { "rcmme_tracey1","nervous_loop" }, true)
            vRPC._playAnim(source, false, { "amb@medic@standing@kneel@idle_a","idle_a" }, true)
            if vRP.Request(ClosestPed,"<b>"..Identity["name"].." "..Identity["name2"].."</b> Está te pedindo em casamento, você deseja aceitar?") then
                vRP._Query("updateRelationship", { Passport = Passport, status = 2 })
                vRP._Query("updateRelationship", { Passport = OtherPassport, status = 2 })

                exports.cacheaside:Delete("relationship:findRelationship",Passport)
                exports.cacheaside:Delete("relationship:findRelationship",OtherPassport)
                exports.cacheaside:Delete("relationship:findOtherRelationship",OtherPassport)

                TriggerClientEvent("Notify",source,"sucesso","Parabéns aos pombinhos, agora vocês estão noivos!")
                TriggerClientEvent("Notify",ClosestPed,"sucesso","Parabéns aos pombinhos, agora vocês estão noivos!")

                vRP._GiveItem(Passport,"aliancaprata",1,true)
                vRP._GiveItem(OtherPassport,"aliancaprata",1,true)
            else
                TriggerClientEvent("Notify",source,"negado","Parece que a pessoa recusou a solicitação.")
            end
        else
            TriggerClientEvent("Notify",source,"negado","Você não está namorando com está pessoa.")
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RELATIONSHIP:MARRIED
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("relationship:Married", function(source)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    local Identity = vRP.Identity(Passport)
    if not Identity then return end

    local ClosestPed = vRPC.ClosestPed(source,2)
    if not ClosestPed then return end

    local OtherPassport = vRP.Passport(ClosestPed)
    if not OtherPassport then return end

    local OtherIdentity = vRP.Identity(OtherPassport)
    if not OtherIdentity then return end

    -- local Consult = vRP.Query("findRelationship", { Passport = Passport })
    local Consult = exports.cacheaside:Get("relationship:findRelationship",Passport, {  
        query = {"SELECT * FROM relationship WHERE Passport = ?", { Passport }},
        default = {}    
    })

    if Consult[1] == nil then
        TriggerClientEvent("Notify",source,"negado","Você deve pedir está pessoa em noivado antes de pedir ela em casamento!")
    else
        if OtherPassport == Consult[1]["OtherPassport"] and Consult[1]["status"] == 2 then
            vRPC._playAnim(ClosestPed, false, { "rcmme_tracey1","nervous_loop" }, true)
            vRPC._playAnim(source, false, { "amb@medic@standing@kneel@idle_a","idle_a" }, true)
            if vRP.Request(ClosestPed,"<b>"..Identity["name"].." "..Identity["name2"].."</b> Está te pedindo em casamento, você deseja aceitar?") then
                
                vRP._Query("updateRelationship", { Passport = Passport, status = 3 })
                vRP._Query("updateRelationship", { Passport = OtherPassport, status = 3 })

                exports.cacheaside:Delete("relationship:findRelationship",Passport)
                exports.cacheaside:Delete("relationship:findRelationship",OtherPassport)

                TriggerClientEvent("Notify",source,"sucesso","Parabéns aos pombinhos, agora vocês casados para todo o sempre!")
                TriggerClientEvent("Notify",ClosestPed,"sucesso","Parabéns aos pombinhos, agora vocês estão casados para todo o sempre!")

                vRP._GiveItem(Passport,"aliancaouro",1,true)
                vRP._GiveItem(OtherPassport,"aliancaouro",1,true)
            else
                TriggerClientEvent("Notify",source,"negado","Parece que a pessoa recusou a solicitação.")
            end
        else
            TriggerClientEvent("Notify",source,"negado","Você não está noivando com está pessoa.")
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TERMINAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("terminar", function(source)
    local Passport = vRP.Passport(source)

    if Passport then
        -- local Consult = vRP.Query("findRelationship", { Passport = Passport })
        local Consult = exports.cacheaside:Get("relationship:findRelationship",Passport, {  
            query = {"SELECT * FROM relationship WHERE Passport = ?", { Passport }},
            default = {}
        })

        if Consult[1] ~= nil then
            if Consult[1]["status"] == 1 or Consult[1]["status"] == 2 then
                
                vRP._Query("deleteRealtionship", { Passport = Passport })
                vRP._Query("deleteRealtionship", { Passport = Consult[1]["OtherPassport"] })
                
                exports.cacheaside:Delete("relationship:findRelationship",Passport)
                exports.cacheaside:Delete("relationship:findRelationship",Consult[1]["OtherPassport"])
                
                TriggerClientEvent("Notify",source,"importante","Você terminou o seu relacionamento, boa sorte da próxima!")
                
                local OtherSource = vRP.Source(Consult[1]["OtherPassport"])
                if OtherSource then
                    TriggerClientEvent("Notify",OtherSource,"importante","Você terminou o seu relacionamento, boa sorte da próxima!")
                end
            else
                TriggerClientEvent("Notify",source,"negado","Você só pode usar este comando para terminar um namoro.")
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DIVORCIAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("divorciar", function(source, args, rawCommand)
    args = args or {}
    local Passport = vRP.Passport(source)

    if not Passport then return end

    if not vRP.HasGroup(Passport,"Juridico",2) then
        TriggerClientEvent("Notify",source,"negado","Você deve solicitar para um membro do jurídico o seu divórcio.")
        return
    end

    local FirstPassport = nil
    local usePassport = (args[1] == "passport" or args[1] == "p") and args[2]

    if usePassport then
        local TargetPassport = tonumber(args[2])
        if not TargetPassport then
            TriggerClientEvent("Notify",source,"negado","Use: /divorciar passport [passport] - Informe o passport válido do jogador.")
            return
        end
        FirstPassport = TargetPassport
    else
        local TargetId = tonumber(args[1])
        if not TargetId then
            TriggerClientEvent("Notify",source,"negado","Use: /divorciar [id] ou /divorciar passport [passport] - Informe o ID ou passport do jogador.")
            return
        end
        FirstPassport = vRP.Passport(TargetId)
        if not FirstPassport then
            TriggerClientEvent("Notify",source,"negado","Jogador não encontrado ou offline. Use /divorciar passport [passport] para divorciar jogadores offline.")
            return
        end
    end

    local Consult = exports.cacheaside:Get("relationship:findRelationship",FirstPassport, {  
        query = {"SELECT * FROM relationship WHERE Passport = ?", { FirstPassport }},
        default = {}    
    })

    if Consult[1] == nil then
        TriggerClientEvent("Notify",source,"negado","Este jogador não possui um relacionamento registrado.")
        return
    end

    if Consult[1]["status"] ~= 3 then
        TriggerClientEvent("Notify",source,"negado","Este jogador não está casado. Use /terminar para namoro ou noivado.")
        return
    end

    vRP._Query("deleteRealtionship", { Passport = FirstPassport })
    vRP._Query("deleteRealtionship", { Passport = Consult[1]["OtherPassport"] })

    exports.cacheaside:Delete("relationship:findRelationship",FirstPassport)
    exports.cacheaside:Delete("relationship:findRelationship",Consult[1]["OtherPassport"])

    TriggerClientEvent("Notify",source,"sucesso","Casamento finalizado com sucesso!")

    local FirstSource = vRP.Source(FirstPassport)
    if FirstSource then
        TriggerClientEvent("Notify",FirstSource,"sucesso","Você terminou o seu casamento! Sugerimos procurar uma nova alma gêmea :(")
    end

    local SecondSource = vRP.Source(Consult[1]["OtherPassport"])
    if SecondSource then
        TriggerClientEvent("Notify",SecondSource,"sucesso","Você terminou o seu casamento! Sugerimos procurar uma nova alma gêmea :(")
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- EXPORTS
-----------------------------------------------------------------------------------------------------------------------------------------
exports("status", function(Passport)
    local Status = ""

    if Passport then
        -- local Consult = vRP.Query("findRelationship", { Passport = Passport })
        local Consult = exports.cacheaside:Get("relationship:findRelationship",Passport, {  
            query = {"SELECT * FROM relationship WHERE Passport = ?", { Passport }},
            default = {}    
        })

        if Consult[1] == nil then
            Status = "Solteiro(a)"
        else
            local OtherIdentity = vRP.Identity(Consult[1]["OtherPassport"])

            if not OtherIdentity or type(OtherIdentity) ~= "table" then
                Status = "Solteiro(a)"
            elseif Consult[1]["status"] == 1 then
                Status = "Namorando com "..OtherIdentity["name"].." "..OtherIdentity["name2"]
            elseif Consult[1]["status"] == 2 then
                Status = "Noivando(a) com "..OtherIdentity["name"].." "..OtherIdentity["name2"]
            elseif Consult[1]["status"] == 3 then
                Status = "Casado(a) com "..OtherIdentity["name"].." "..OtherIdentity["name2"]
            end
        end
    end

    return Status
end)

exports("giveItem", function(Passport) 
    if Passport then
        -- local Consult = vRP.Query("findRelationship", { Passport = Passport })
        local Consult = exports.cacheaside:Get("relationship:findRelationship",Passport, {  
            query = {"SELECT * FROM relationship WHERE Passport = ?", { Passport }},
            default = {}    
        })

        if Consult[1] ~= nil then
            if Consult[1]["status"] == 1 or Consult[1]["status"] == 2 then
                vRP._GiveItem(Passport,"aliancaprata",1,true)
            elseif Consult[1]["status"] == 3 then
                vRP._GiveItem(Passport,"aliancaouro",1,true)
            end
        end
    end
end)


exports("checkRelation", function(Passport)
    if Passport then
        -- local Consult = vRP.Query("findRelationship", { Passport = Passport })

        local Consult = exports.cacheaside:Get("relationship:findRelationship",Passport, {  
            query = {"SELECT * FROM relationship WHERE Passport = ?", { Passport }},
            default = {}    
        })

        if Consult[1] ~= nil then
            if Consult[1]["status"] == 3 then
                return true, Consult[1]["OtherPassport"]
            end

            return false
        end

        return false
    end

    return false
end)