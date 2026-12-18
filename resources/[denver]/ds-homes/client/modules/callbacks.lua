--- @type table<string, fun(data: any): any>
local routes = {
  ['homes:getPaymentConfig'] = function()
    return lib.callback.await('homes:getPaymentConfig', false)
  end,
  ['homes:getOutfits'] = function()
    return lib.callback.await('homes:getOutfits', false)
  end,
  ['homes:saveOutfit'] = function(data)
    data.pedData = GetPedAppearanceData()
    local result = lib.callback.await('homes:saveOutfit', false, data)
    if result and result.success then
      TriggerEvent("Notify", "sucesso", result.message, 3000)
    else
      TriggerEvent("Notify", "negado", result and result.message or "Erro", 3000)
    end
    return result
  end,
  ['homes:renameOutfit'] = function(data)
    local result = lib.callback.await('homes:renameOutfit', false, data)
    if result and result.success then
      TriggerEvent("Notify", "sucesso", result.message, 3000)
    end
    return result
  end,
  ['homes:deleteOutfit'] = function(data)
    local result = lib.callback.await('homes:deleteOutfit', false, data)
    if result and result.success then
      TriggerEvent("Notify", "sucesso", result.message, 3000)
    end
    return result
  end,
  ['homes:updateOutfit'] = function(data)
    data.pedData = GetPedAppearanceData()
    local result = lib.callback.await('homes:updateOutfit', false, data)
    if result and result.success then
      TriggerEvent("Notify", "sucesso", result.message, 3000)
    end
    return result
  end,
  ['homes:applyOutfit'] = function(data)
    local result = lib.callback.await('homes:applyOutfit', false, data)
    if result and result.success then
      TriggerEvent("Notify", "sucesso", result.message, 3000)
    end
    return result
  end,
  ['homes:upgradeWardrobeSlots'] = function(data)
    local result = lib.callback.await('homes:upgradeWardrobeSlots', false, data)
    if result and result.success then
      TriggerEvent("Notify", "sucesso", result.message, 3000)
    else
      TriggerEvent("Notify", "negado", result and result.message or "Erro", 3000)
    end
    return result
  end,
  ['homes:toggleFavorite'] = function(data)
    local result = lib.callback.await('homes:toggleFavorite', false, data)
    return result
  end,
  ['homes:getUserFavorites'] = function(data)
    local result = lib.callback.await('homes:getUserFavorites', false)
    return result
  end,
  ['homes:getPropertyDetails'] = function(data)
    local propertyDetails = lib.callback.await('homes:getPropertyDetails', false, data.propertyName)
    return propertyDetails
  end,
  ['homes:getProperties'] = function(data)
    local page = data.page or 1
    local limit = data.limit or 50
    local filters = data.filters or {}
    local availableHomes = lib.callback.await('homes:getAvailableHomes', false, page, limit, filters)
    return availableHomes
  end,
  ['homes:purchaseProperty'] = function(data)
    local result = lib.callback.await('homes:purchaseProperty', false, data)
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
      SetNuiFocus(false, false)
      SendNUIMessage({ action = 'close' })
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:visitProperty'] = function(data)
    local propertyName = data.property and data.property.name or data.name

    local homeData = nil
    for i, home in ipairs(CFG['homes']) do
      if home.name == propertyName then
        homeData = home
        break
      end
    end

    if not homeData then
      TriggerEvent("Notify", "negado", _L('home_not_found'), 5000)
      return { success = false }
    end

    local ped = PlayerPedId()
    local playerCoords = GetEntityCoords(ped)
    local distance = #(playerCoords - homeData.coords)

    if distance > 5.0 then
      SetNewWaypoint(homeData.coords.x, homeData.coords.y)
      TriggerEvent("Notify", "aviso",
        _L('residence_marked_gps'), 7000)
      DebugPrint(string.format("Jogador tentou visitar '%s' mas está %.2f metros longe", homeData.name, distance),
        "warning")
      SetNuiFocus(false, false)
      SendNUIMessage({ action = 'close' })
      return { success = false, message = _L('too_far_from_home') }
    end

    DebugPrint(string.format("Jogador visitando casa '%s'", homeData.name), "info")
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })

    local homeDataWithInterior = lib.callback.await('homes:getHomeDataWithInterior', false, propertyName, nil)
    enterHome(homeDataWithInterior or homeData)
    return { success = true }
  end,
  ['homes:getUserProfile'] = function(data)
    local userProfile = lib.callback.await('homes:getUserProfile', false)
    return userProfile
  end,
  ['homes:getShopFurniture'] = function(data)
    local page = data.page or 1
    local limit = data.limit or 50
    local category = data.category
    local search = data.search
    local shopFurniture = lib.callback.await('homes:getShopFurniture', false, page, limit, category, search)
    return shopFurniture
  end,
  ['homes:getFurnitureDetails'] = function(data)
    local furnitureId = tonumber(data.furnitureId)
    local furnitureDetails = lib.callback.await('homes:getFurnitureDetails', false, furnitureId)
    return furnitureDetails
  end,
  ['homes:purchaseFurniture'] = function(data)
    local result = lib.callback.await('homes:purchaseFurniture', false, data)
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:purchaseMarketplaceFurniture'] = function(data)
    local result = lib.callback.await('homes:purchaseMarketplaceFurniture', false, data)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_buying_furniture_marketplace'), 5000)
      return { success = false, message = _L('error_buying_furniture_marketplace') }
    end
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:sellToPlayer'] = function(data)
    local result = lib.callback.await('homes:sellToPlayer', false, data.propertyName, data.playerId, data.sellPrice)
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:sellToGovernment'] = function(data)
    local result = lib.callback.await('homes:sellToGovernment', false, data.propertyName)
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
      SetNuiFocus(false, false)
      SendNUIMessage({ action = 'close' })
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:getUserFurniture'] = function(data)
    local userFurniture = lib.callback.await('homes:getUserFurniture', false)
    return userFurniture
  end,
  ['homes:getPlacedFurniture'] = function(data)
    local placedFurniture = lib.callback.await('homes:getPlacedFurniture', false)
    return placedFurniture
  end,
  ['homes:getMarketplace'] = function(data)
    local marketplaceData = lib.callback.await('homes:getMarketplace', false)
    return marketplaceData
  end,
  ['homes:getMarketplaceListing'] = function(data)
    local listingId = tonumber(data.listingId)
    local listingData = lib.callback.await('homes:getMarketplaceListing', false, listingId)
    return listingData
  end,
  ['homes:createListing'] = function(data)
    local result = lib.callback.await('homes:createListing', false, data)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_creating_listing'), 5000)
      return { success = false, message = _L('error_creating_listing') }
    end
    if result.success then
      SendNUIMessage({ action = 'update', data = 'homes:getMarketplace' })
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:editListing'] = function(data)
    local result = lib.callback.await('homes:editListing', false, data)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_editing_listing'), 5000)
      return { success = false, message = _L('error_editing_listing') }
    end
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:deleteListing'] = function(data)
    local result = lib.callback.await('homes:deleteListing', false, data)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_deleting_listing'), 5000)
      return { success = false, message = _L('error_deleting_listing') }
    end
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:withdrawSalesBalance'] = function(data)
    local result = lib.callback.await('homes:withdrawSalesBalance', false)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_withdrawing_balance'), 5000)
      return { success = false, message = _L('error_withdrawing_balance') }
    end
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:payIptu'] = function(data)
    local result = lib.callback.await('homes:payIptu', false, data)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_paying_iptu'), 5000)
      return { success = false, message = _L('error_paying_iptu') }
    end
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:addResident'] = function(data)
    local result = lib.callback.await('homes:addResident', false, data)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_adding_resident'), 5000)
      return { success = false, message = _L('error_adding_resident') }
    end
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:removeResident'] = function(data)
    local result = lib.callback.await('homes:removeResident', false, data)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_removing_resident'), 5000)
      return { success = false, message = _L('error_removing_resident') }
    end
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:getResidents'] = function(data)
    local result = lib.callback.await('homes:getResidents', false, data)
    return result
  end,
  ['homes:updateResidentPermission'] = function(data)
    local result = lib.callback.await('homes:updateResidentPermission', false, data)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_updating_permission'), 5000)
      return { success = false, message = _L('error_updating_permission') }
    end
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 3000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:getPlayerInventory'] = function(data)
    local result = lib.callback.await('homes:getPlayerInventory', false)
    return result
  end,
  ['homes:getChestItems'] = function(data)
    local result = lib.callback.await('homes:getChestItems', false)
    return result
  end,
  ['homes:addItemToChest'] = function(data)
    local result = lib.callback.await('homes:addItemToChest', false, data)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_adding_item_to_chest'), 5000)
      return { success = false, message = _L('error_adding_item_to_chest') }
    end
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
      SendNUIMessage({ action = 'update', data = 'homes:getPlayerInventory' })
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:removeItemFromChest'] = function(data)
    local result = lib.callback.await('homes:removeItemFromChest', false, data)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_removing_item_from_chest'), 5000)
      return { success = false, message = _L('error_removing_item_from_chest') }
    end
    if result.success then
      --TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:upgradeChestStorage'] = function(data)
    local upgradeAmount = tonumber(data.upgradeAmount)
    if not upgradeAmount or upgradeAmount <= 0 then
      TriggerEvent("Notify", "negado", _L('invalid_quantity'), 5000)
      return { success = false, message = _L('invalid_quantity') }
    end

    local result = lib.callback.await('homes:upgradeChestStorage', false, { upgradeAmount = upgradeAmount, paymentMethod = data.paymentMethod })
    if not result then
      TriggerEvent("Notify", "negado", _L('error_upgrading_chest'), 5000)
      return { success = false, message = _L('error_upgrading_chest') }
    end
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:getChestUpgradeInfo'] = function(data)
    local result = lib.callback.await('homes:getChestUpgradeInfo', false)
    return result
  end,
  ['homes:purchaseGarage'] = function(data)
    local result = lib.callback.await('homes:purchaseGarage', false, data)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_purchasing_garage'), 5000)
      return { success = false, message = _L('error_purchasing_garage') }
    end
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:editGaragePosition'] = function(data)
    local result = lib.callback.await('homes:editGaragePosition', false, data.propertyId)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_editing_garage'), 5000)
      return { success = false, message = _L('error_editing_garage') }
    end
    if result.success then
      if result.coords then
        TriggerEvent('homes:startGaragePlacement', result.coords, data.propertyId)
      else
        TriggerEvent("Notify", "sucesso", result.message, 5000)
      end
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:getAvailableInteriors'] = function(data)
    local homeName = nil
    if currentHome and currentHome.homeData and currentHome.homeData.name then
      homeName = currentHome.homeData.name
    end
    local result = lib.callback.await('homes:getAvailableInteriors', false, homeName)
    return result
  end,
  ['homes:upgradeInterior'] = function(data)
    if currentHome and currentHome.homeData and currentHome.homeData.name then
      data.homeName = currentHome.homeData.name
    end
    local result = lib.callback.await('homes:upgradeInterior', false, data)
    if not result then
      TriggerEvent("Notify", "negado", _L('error_changing_interior'), 5000)
      return { success = false, message = _L('error_changing_interior') }
    end
    if result.success then
      SendNUIMessage({ action = 'update', data = 'homes:getUserFurniture' })
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:requestApartmentEntry'] = function(data)
    local intercomNumber = tonumber(data.intercomNumber)
    local buildingName = data.buildingName

    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })

    TriggerEvent("Notify", "aviso", _L('calling_intercom', intercomNumber), 5000)

    local result = lib.callback.await('homes:requestApartmentEntry', false, intercomNumber, buildingName)

    if not result then
      TriggerEvent("Notify", "negado", _L('error_requesting_entry'), 5000)
      return { success = false, message = _L('error_requesting_entry') }
    end

    if result.success then
      if result.allowEntry then
        local homeData = nil
        for i, home in ipairs(CFG['homes']) do
          if home.type == 'apartment' and home.name == result.buildingName then
            homeData = home
            break
          end
        end

        if homeData then
          TriggerEvent("Notify", "sucesso", result.message, 5000)
          Wait(500)

          local ownerId = nil
          local isResident = false

          if result.isOwner then
            ownerId = nil
            isResident = false
          elseif result.isResident then
            ownerId = result.ownerId
            isResident = true
          else
            ownerId = result.ownerId
            isResident = false
          end

          local homeDataWithInterior = lib.callback.await('homes:getHomeDataWithInterior', false, result.apartmentName,
            ownerId)
          enterHome(homeDataWithInterior or homeData, ownerId, isResident, result.apartmentName, result.canFurnish)
        else
          TriggerEvent("Notify", "negado", _L('error_building_not_found_config'), 5000)
        end
      else
        TriggerEvent("Notify", "negado", result.message, 5000)
      end
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end

    return result
  end,
  ['homes:listForRent'] = function(data)
    local result = lib.callback.await('homes:listForRent', false, data)
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:cancelRentalListing'] = function(data)
    local result = lib.callback.await('homes:cancelRentalListing', false, data.rentalId)
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:rentProperty'] = function(data)
    local result = lib.callback.await('homes:rentProperty', false, data.rentalId)
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:payRent'] = function(data)
    local result = lib.callback.await('homes:payRent', false, data.rentalId)
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:endRental'] = function(data)
    local result = lib.callback.await('homes:endRental', false, data.propertyName)
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:getAvailableRentals'] = function(data)
    return lib.callback.await('homes:getAvailableRentals', false, data.page, data.limit)
  end,
  ['homes:getMyRentals'] = function(data)
    return lib.callback.await('homes:getMyRentals', false)
  end,
  ['homes:purchaseWithFinancing'] = function(data)
    local result = lib.callback.await('homes:purchaseWithFinancing', false, data)
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
      SetNuiFocus(false, false)
      SendNUIMessage({ action = 'close' })
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:payInstallment'] = function(data)
    local result = lib.callback.await('homes:payInstallment', false, data.financingId)
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:payOffFinancing'] = function(data)
    local result = lib.callback.await('homes:payOffFinancing', false, data.financingId)
    if result.success then
      TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
      TriggerEvent("Notify", "negado", result.message, 5000)
    end
    return result
  end,
  ['homes:getFinancingDetails'] = function(data)
    return lib.callback.await('homes:getFinancingDetails', false, data.propertyName)
  end,
  ['homes:getFinancingSimulation'] = function(data)
    return lib.callback.await('homes:getFinancingSimulation', false, data.propertyName, data.installments)
  end,
  ['homes:getNotifications'] = function(data)
    return lib.callback.await('homes:getNotifications', false)
  end,
  ['homes:markNotificationRead'] = function(data)
    return lib.callback.await('homes:markNotificationRead', false, data.notificationId)
  end,
  ['homes:clearNotifications'] = function(data)
    return lib.callback.await('homes:clearNotifications', false)
  end,
  ['homes:getLocale'] = function()
    return GetLocaleData()
  end,
  ['close'] = function()
    TriggerServerEvent('homes:closeChest')
    if isUsingChest then
      isUsingChest = false
    end
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    ClearPedTasks(PlayerPedId())
    if currentPhoneProp and DoesEntityExist(currentPhoneProp) then
      DeleteEntity(currentPhoneProp)
      currentPhoneProp = nil
    end
    return true
  end,
}
for k, v in pairs(routes) do
  RegisterNUICallback(k, function(data, cb)
    cb(v(data))
  end)
end
