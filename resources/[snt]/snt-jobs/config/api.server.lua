API = {

    -- ao clicar para iniciar um emprego
    onJobStart = function(src,characterId,jobId)
    
        --[[
            Parâmetros:
            * src: source do jogador
            * characterId: id do personagem em uso
            * jobId: id do emprego (conforme cadastrado em agencies.lua)
        --]]

        local cancelled = false

        return cancelled
        -- caso cancelled seja true, o emprego não será iniciado.

    end,

    -- quando um emprego é encerrado (F7)
    onJobEnded = function(src,characterId,jobId)

        --[[
            Parâmetros:
            * src: source do jogador
            * characterId: id do personagem em uso
            * jobId: id do emprego no qual o personagem estava (conforme cadastrado em agencies.lua)
        --]]

    end,


    -- quando uma ação de pagamento de um emprego for executada (é chamado antes de dar itens, dinheiro, etc) (caso o emprego possua algum taskCollect, é chamado após ele e caso ele seja true)
    onJobPayment = function(src,characterId,jobId)

         --[[
            Parâmetros:
            * src: source do jogador
            * characterId: id do personagem em uso
            * jobId: id do emprego no qual o personagem está trabalhando (conforme cadastrado em agencies.lua)
        --]]

        local cancelled = false
        
        CreateThread(function()
            Wait(100)
            
            local Passport = characterId
            if not Passport then return end
            
            local vipBonus = 0
            local vipGroup = nil
            
            if vRP.HasGroup(Passport, "Esmeralda") then
                vipBonus = 0.40 -- 40% de bônus
                vipGroup = "Esmeralda"
            elseif vRP.HasGroup(Passport, "Friends") then
                vipBonus = 0.40 -- 40% de bônus
                vipGroup = "Friends"
            elseif vRP.HasGroup(Passport, "Platina") then
                vipBonus = 0.30 -- 30% de bônus
                vipGroup = "Platina"
            elseif vRP.HasGroup(Passport, "Ouro") then
                vipBonus = 0.20 -- 20% de bônus
                vipGroup = "Ouro"
            elseif vRP.HasGroup(Passport, "Prata") then
                vipBonus = 0.10 -- 10% de bônus
                vipGroup = "Prata"
            elseif vRP.HasGroup(Passport, "Xtranho") then
                vipBonus = 0.60 -- 60% de bônus
                vipGroup = "Xtranho"
            elseif vRP.HasGroup(Passport, "Runners") then
                vipBonus = 0.50 -- 50% de bônus
                vipGroup = "Runners"
            elseif vRP.HasGroup(Passport, "Brasil") then
                vipBonus = 0.60 -- 60% de bônus
                vipGroup = "Brasil"
            elseif vRP.HasGroup(Passport, "Valorant") then
                vipBonus = 0.60 -- 60% de bônus
                vipGroup = "Valorant"
            elseif vRP.HasGroup(Passport, "Bobesponja") then
                vipBonus = 0.60 -- 60% de bônus
                vipGroup = "Bobesponja"
            elseif vRP.HasGroup(Passport, "Chihiro") then
                vipBonus = 0.60 -- 60% de bônus
                vipGroup = "Chihiro"
            elseif vRP.HasGroup(Passport, "Ohana") then
                vipBonus = 0.60 -- 60% de bônus
                vipGroup = "Ohana"
            elseif vRP.HasGroup(Passport, "Hellokitty") then
                vipBonus = 0.60 -- 60% de bônus
                vipGroup = "Hellokitty"
            elseif vRP.HasGroup(Passport, "Labubu") then
                vipBonus = 0.60 -- 60% de bônus
                vipGroup = "Labubu"
            elseif vRP.HasGroup(Passport, "Stranger") then
                vipBonus = 0.60 -- 60% de bônus
                vipGroup = "Stranger"
            end

            if vipBonus > 0 and vipGroup then
                local jobData = profissions[jobId]
                if jobData and jobData.collectItems then
                    for _, item in pairs(jobData.collectItems) do
                        if item.item == "dollars" then
                            local minAmount = item.amount[1] or item.amount
                            local maxAmount = item.amount[2] or item.amount

                            local averageAmount = math.floor((minAmount + maxAmount) / 2)
                            local bonusAmount = math.floor(averageAmount * vipBonus)
                            
                            if bonusAmount > 0 then
                                vRP.GiveBank(Passport, bonusAmount)
                                TriggerClientEvent("Notify", src, "sucess", "Você recebeu $"..bonusAmount.." de bônus VIP "..vipGroup.." no emprego!", 5000)
                            end
                            break
                        end
                    end
                end
            end
        end)

        return cancelled
        -- caso cancelled seja true, o pagamento será interrompido e não realizado.

    end


}