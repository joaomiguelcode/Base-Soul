local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

local totemLocks = {}

lib.callback.register('ifood:canUseTotem', function(source, data)
    local restaurantId = data and data.restaurantId
    if not restaurantId then
        return { success = false, message = "Restaurante inválido." }
    end

    if totemLocks[restaurantId] then
        local lockedBy = totemLocks[restaurantId]
        if lockedBy ~= source then
            return { success = false, message = "O totem está sendo usado por outra pessoa." }
        end
    end

    totemLocks[restaurantId] = source

    if iFoodTotem.HasStaffOnDutyForRestaurant(restaurantId) then
        if not iFoodTotem.IsAuthorized(source, restaurantId) then
            totemLocks[restaurantId] = nil
            return { success = false, blocked = true, message = "Há funcionários em serviço. Procure um atendente." }
        end
    end

    return { success = true }
end)

RegisterNetEvent('ifood:releaseTotem', function(restaurantId)
    if restaurantId and totemLocks[restaurantId] then
        totemLocks[restaurantId] = nil
    end
end)

AddEventHandler('playerDropped', function()
    local source = source
    for restaurantId, lockedBy in pairs(totemLocks) do
        if lockedBy == source then
            totemLocks[restaurantId] = nil
        end
    end
end)

lib.callback.register('ifood:getTotemStock', function(source, data)
    local restaurantId = data and data.restaurantId
    if not restaurantId then
        return { success = false, message = "Restaurante inválido." }
    end

    if iFoodTotem.HasStaffOnDutyForRestaurant(restaurantId) then
        if not iFoodTotem.IsAuthorized(source, restaurantId) then
            return { success = false, blocked = true, message = "Há funcionários em serviço. Procure um atendente." }
        end
    end

    local payload = iFoodTotem.GetStockPayload(restaurantId, source)
    if not payload then
        return { success = false, message = "Restaurante não encontrado." }
    end

    return { success = true, data = payload }
end)

lib.callback.register('ifood:getTotemStockStaff', function(source, data)
    local restaurantId = data and data.restaurantId
    if not restaurantId then
        return { success = false, message = "Restaurante inválido." }
    end

    if not iFoodTotem.IsAuthorized(source, restaurantId) then
        return { success = false, message = "Sem permissão." }
    end

    local payload = iFoodTotem.GetStockPayload(restaurantId, source)
    if not payload then
        return { success = false, message = "Restaurante não encontrado." }
    end

    return { success = true, data = payload }
end)

lib.callback.register('ifood:canManageTotem', function(source, data)
    local restaurantId = data and data.restaurantId
    if not restaurantId then
        return { success = false }
    end

    local allowed = iFoodTotem.IsAuthorized(source, restaurantId)
    return { success = allowed }
end)

lib.callback.register('ifood:purchaseTotemItem', function(source, data)
    local result = iFoodTotem.Purchase(source, data)
    if result.success then
        TriggerClientEvent('Notify', source, 'success', 'Compra realizada com sucesso!', 5000)
        if result.quantity then
            result.quantity = result.quantity
        end
    else
        TriggerClientEvent('Notify', source, 'negado', result.message or 'Não foi possível concluir a compra.', 5000)
    end
    return result
end)

lib.callback.register('ifood:totemDeposit', function(source, data)
    local restaurantId = data and data.restaurantId
    if not restaurantId then
        return { success = false, message = "Restaurante inválido." }
    end

    if not iFoodTotem.IsAuthorized(source, restaurantId) then
        return { success = false, message = "Sem permissão para este restaurante." }
    end

    local result = iFoodTotem.Deposit(source, data)
    if result.success then
        TriggerClientEvent('Notify', source, 'success', 'Estoque atualizado com sucesso!', 5000)
    else
        TriggerClientEvent('Notify', source, 'negado', result.message or 'Não foi possível atualizar o estoque.', 5000)
    end

    return result
end)

lib.callback.register('ifood:totemWithdraw', function(source, data)
    local restaurantId = data and data.restaurantId
    if not restaurantId then
        return { success = false, message = "Restaurante inválido." }
    end

    if not iFoodTotem.IsAuthorized(source, restaurantId) then
        return { success = false, message = "Sem permissão para este restaurante." }
    end

    local result = iFoodTotem.Withdraw(source, data)
    if result.success then
        TriggerClientEvent('Notify', source, 'success', 'Itens coletados do totem.', 5000)
    else
        TriggerClientEvent('Notify', source, 'negado', result.message or 'Não foi possível coletar os itens.', 5000)
    end

    return result
end)

lib.callback.register('ifood:getTotemBank', function(source, data)
    local restaurantId = data and data.restaurantId
    
    if not restaurantId then
        return { success = false, message = "Restaurante inválido." }
    end

    if not iFoodTotem.IsAuthorized(source, restaurantId) then
        return { success = false, message = "Sem permissão." }
    end

    return iFoodTotem.GetBankData(restaurantId, source)
end)

lib.callback.register('ifood:totemBankAction', function(source, data)
    local restaurantId = data and data.restaurantId
    if not restaurantId then
        return { success = false, message = "Restaurante inválido." }
    end

    if not iFoodTotem.IsAuthorized(source, restaurantId) then
        return { success = false, message = "Sem permissão." }
    end

    local result = iFoodTotem.BankAction(source, data)
    if result.success then
        TriggerClientEvent('Notify', source, 'success', result.message or 'Operação realizada com sucesso!', 5000)
    else
        TriggerClientEvent('Notify', source, 'negado', result.message or 'Não foi possível realizar a operação.', 5000)
    end

    return result
end)
