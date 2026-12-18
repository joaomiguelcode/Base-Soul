if IsDuplicityVersion() then

    vRP.getUserId = vRP.Passport
    vRP.getUserSource = vRP.Source
    vRP.getUserIdentity = vRP.Identity
    vRP.getUsers = vRP.Players
    vRP.getUsersByGroup = function (group) 
        local services, amount = vRP.NumPermission(group)
        return amount
    end
    vRP.getUsersByPermission = function (group)
        local services, amount = vRP.NumPermission(group)
        return amount
    end
    vRP.getSteam = vRP.Identities
    vRP.getInventory = vRP.Inventory

    vRP.getGroups = vRP.Groups
    vRP.getUserDataTable = vRP.Datatable
    vRP.hasPermission = vRP.HasPermission
    vRP.addUserGroup = vRP.SetPermission
    vRP.removeUserGroup = vRP.RemovePermission
    vRP.hasGroup = vRP.HasGroup

    vRP.kick = vRP.Kick

    vRP.giveInventoryItem = vRP.GiveItem
    vRP.tryGetInventoryItem = vRP.TakeItem
    vRP.getInventoryItemAmount = vRP.ItemAmount
    vRP.clearInventory = vRP.ClearInventory
    vRP.computeInvWeight = vRP.InventoryWeight
    vRP.getInventoryMaxWeight = vRP.GetWeight
    vRP.getInventoryWeight = vRP.InventoryWeight

    vRP.itemNameList = itemName
    vRP.getItemWeight = itemWeight

    vRP.giveMoney = vRP.GiveBank
    vRP.tryFullPayment = vRP.PaymentFull
    vRP.getBankMoney = vRP.GetBank
    vRP.tryWithdraw = vRP.WithdrawCash

    vRP.query = vRP.Query
    vRP.execute = vRP.Query
    vRP.prepare = vRP.Prepare

    vRP.teleport = vRP.Teleport
    
end
