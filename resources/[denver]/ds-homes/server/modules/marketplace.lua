lib.callback.register('homes:getMarketplace', function(source)
  local user_id = Adapter:getUserId(source)

  if not user_id then return { currentUserId = 0, listings = {} } end

  local listings = Cache.getMarketplace()
  if not listings then
    local marketplaceListings = exports.oxmysql:query_async(
      "SELECT * FROM ds_homes_marketplace ORDER BY created_at DESC",
      {})

    listings = {}

    if marketplaceListings then
      for _, listing in ipairs(marketplaceListings) do
        local furniture = nil
        if CFG['furniture'] then
          for _, item in ipairs(CFG['furniture']) do
            if item.prop == listing.furniture_prop then
              furniture = item
              break
            end
          end
        end

        if furniture then
          local identity = Adapter:getUserIdentity(listing.user_id)
          local sellerName = _L('unknown')
          if identity then
            sellerName = identity.name .. " " .. identity.surname
          end

          table.insert(listings, {
            id = listing.id,
            name = furniture.name,
            image = furniture.image,
            price = listing.price,
            seller = sellerName,
            sellerId = listing.user_id,
            sellerAvatar = "https://r2.fivemanage.com/zuNP8M3OTJiHHAE1o628U/9d164e4e074d11ce4de0a508914537a8.jpg",
            postedDate = os.date("%d/%m/%Y", listing.created_at),
            category = furniture.category,
            description = furniture.description
          })
        end
      end
    end

    Cache.setMarketplace(listings)
  end

  DebugPrint(string.format("User_id %d visualizando marketplace (%d anúncios)", user_id, #listings), "info")

  return {
    currentUserId = user_id,
    listings = listings
  }
end)

lib.callback.register('homes:getMarketplaceListing', function(source, listingId)
  local user_id = Adapter:getUserId(source)

  if not user_id then return nil end

  if not listingId then
    DebugPrint("getMarketplaceListing: listingId não fornecido", "error")
    return nil
  end

  local listing = exports.oxmysql:query_async(
    "SELECT * FROM ds_homes_marketplace WHERE id = ?",
    {
      listingId
    })

  if not listing or not listing[1] then
    DebugPrint(string.format("getMarketplaceListing: Anúncio #%d não encontrado", listingId), "warning")
    return nil
  end

  local listingData = listing[1]

  local furniture = nil
  if CFG['furniture'] then
    for _, item in ipairs(CFG['furniture']) do
      if item.prop == listingData.furniture_prop then
        furniture = item
        break
      end
    end
  end

  if not furniture then
    DebugPrint(string.format("getMarketplaceListing: Móvel '%s' não encontrado no config", listingData.furniture_prop),
      "error")
    return nil
  end

  local identity = Adapter:getUserIdentity(listingData.user_id)
  local sellerName = _L('unknown')
  if identity then
    sellerName = identity.name .. " " .. identity.surname
  end

  DebugPrint(string.format("User_id %d visualizando anúncio #%d", user_id, listingId), "info")

  return {
    id = listingData.id,
    name = furniture.name,
    image = furniture.image,
    price = listingData.price,
    priceValue = listingData.price,
    seller = sellerName,
    sellerId = listingData.user_id,
    sellerAvatar = "https://r2.fivemanage.com/zuNP8M3OTJiHHAE1o628U/9d164e4e074d11ce4de0a508914537a8.jpg",
    postedDate = os.date("%d/%m/%Y", listingData.created_at),
    category = furniture.category,
    description = furniture.description,
    condition = _L('listing_condition_used'),
    location = "Los Santos"
  }
end)

lib.callback.register('homes:createListing', function(source, data)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    DebugPrint("createListing: user_id não encontrado", "error")
    return { success = false, message = _L('user_not_found') }
  end

  DebugPrint(string.format("createListing: Recebido data = %s", json.encode(data or {})), "info")

  local furnitureProp = data.furnitureProp
  local price = tonumber(data.price)

  if not furnitureProp or not price or price <= 0 then
    DebugPrint(
      string.format("createListing: Dados inválidos - furnitureProp=%s, price=%s", tostring(furnitureProp),
        tostring(price)),
      "error")
    return { success = false, message = _L('invalid_data') }
  end

  local furniture = nil
  if CFG['furniture'] then
    for _, item in ipairs(CFG['furniture']) do
      if item.prop == furnitureProp then
        furniture = item
        break
      end
    end
  end

  if not furniture then
    return { success = false, message = _L('furniture_not_found') }
  end

  acquireFurnitureLock(user_id)

  local furnitureList = readFurnitureInventory(user_id)

  if #furnitureList == 0 then
    releaseFurnitureLock(user_id)
    return { success = false, message = _L('no_furniture_inventory') }
  end

  local hasFurniture = false
  for i, prop in ipairs(furnitureList) do
    if prop == furnitureProp then
      hasFurniture = true
      table.remove(furnitureList, i)
      break
    end
  end

  if not hasFurniture then
    releaseFurnitureLock(user_id)
    return { success = false, message = _L('furniture_not_in_inventory') }
  end

  saveFurnitureInventory(user_id, furnitureList)

  exports.oxmysql:query_async(
    "INSERT INTO ds_homes_marketplace (user_id, furniture_prop, price, created_at) VALUES (?, ?, ?, ?)",
    {
      user_id,
      furnitureProp,
      price,
      os.time()
    })

  Cache.invalidateMarketplace()

  releaseFurnitureLock(user_id)

  DebugPrint(
    string.format("User_id %d criou anúncio do móvel '%s' (%s) por $%d", user_id, furniture.name, furnitureProp, price),
    "success")

  Logs.marketplace("criar_anuncio", user_id, {
    { name = "Móvel", value = furniture.name, inline = true },
    { name = "Preço", value = string.format("$%s", price), inline = true },
  })

  return {
    success = true,
    message = _L('listing_published')
  }
end)

lib.callback.register('homes:editListing', function(source, data)
  local user_id = Adapter:getUserId(source)

  if not user_id then return { success = false, message = _L('user_not_found') } end

  local listingId = tonumber(data.listingId)
  local newPrice = tonumber(data.newPrice)

  if not listingId or not newPrice or newPrice <= 0 then
    return { success = false, message = _L('invalid_data') }
  end

  local listing = exports.oxmysql:query_async("SELECT user_id, furniture_prop FROM ds_homes_marketplace WHERE id = ?",
    {
      listingId
    })

  if not listing or not listing[1] then
    return { success = false, message = _L('listing_not_found') }
  end

  if listing[1].user_id ~= user_id then
    return { success = false, message = _L('listing_not_yours') }
  end

  exports.oxmysql:query_async("UPDATE ds_homes_marketplace SET price = ? WHERE id = ?", {
    newPrice,
    listingId
  })

  Cache.invalidateMarketplace()

  DebugPrint(string.format("User_id %d editou anúncio #%d para $%d", user_id, listingId, newPrice), "success")

  Logs.marketplace("editar_anuncio", user_id, {
    { name = "Anúncio", value = "#" .. listingId, inline = true },
    { name = "Novo Preço", value = string.format("$%s", newPrice), inline = true },
  })

  return {
    success = true,
    message = _L('price_updated')
  }
end)

lib.callback.register('homes:deleteListing', function(source, data)
  local user_id = Adapter:getUserId(source)

  if not user_id then return { success = false, message = _L('user_not_found') } end

  local listingId = tonumber(data.listingId)

  if not listingId then
    return { success = false, message = _L('invalid_data') }
  end

  local listing = exports.oxmysql:query_async("SELECT user_id, furniture_prop FROM ds_homes_marketplace WHERE id = ?",
    {
      listingId
    })

  if not listing or not listing[1] then
    return { success = false, message = _L('listing_not_found') }
  end

  if listing[1].user_id ~= user_id then
    return { success = false, message = _L('listing_not_yours') }
  end

  local furnitureProp = listing[1].furniture_prop

  acquireFurnitureLock(user_id)

  local furnitureList = readFurnitureInventory(user_id)

  table.insert(furnitureList, furnitureProp)

  saveFurnitureInventory(user_id, furnitureList)

  exports.oxmysql:query_async("DELETE FROM ds_homes_marketplace WHERE id = ?", {
    listingId
  })

  Cache.invalidateMarketplace()

  releaseFurnitureLock(user_id)

  DebugPrint(string.format("User_id %d cancelou anúncio #%d (%s)", user_id, listingId, furnitureProp), "warning")

  Logs.marketplace("deletar_anuncio", user_id, {
    { name = "Anúncio", value = "#" .. listingId, inline = true },
    { name = "Móvel", value = furnitureProp, inline = true },
  })

  return {
    success = true,
    message = _L('listing_cancelled')
  }
end)

lib.callback.register('homes:purchaseMarketplaceFurniture', function(source, data)
  local user_id = Adapter:getUserId(source)

  if not user_id then return { success = false, message = _L('user_not_found') } end

  local listingId = tonumber(data.listingId)

  if not listingId then
    return { success = false, message = _L('invalid_data') }
  end

  local listing = exports.oxmysql:query_async(
    "SELECT user_id, furniture_prop, price FROM ds_homes_marketplace WHERE id = ?", {
      listingId
    })

  if not listing or not listing[1] then
    return { success = false, message = _L('listing_not_found') }
  end

  if listing[1].user_id == user_id then
    return { success = false, message = _L('cannot_buy_own_listing') }
  end

  local price = listing[1].price
  local furnitureProp = listing[1].furniture_prop
  local sellerId = listing[1].user_id

  if not Payment.process(user_id, price, Payment.getMethod(data)) then
    return { success = false, message = _L('not_enough_money') }
  end

  local sellerBalance = exports.oxmysql:query_async(
    "SELECT balance FROM ds_homes_sales_balance WHERE user_id = ?", {
      sellerId
    })

  if sellerBalance and sellerBalance[1] then
    exports.oxmysql:query_async("UPDATE ds_homes_sales_balance SET balance = balance + ? WHERE user_id = ?",
      {
        price,
        sellerId
      })
  else
    exports.oxmysql:query_async("INSERT INTO ds_homes_sales_balance (user_id, balance) VALUES (?, ?)", {
      sellerId,
      price
    })
  end

  acquireFurnitureLock(user_id)

  local furnitureList = readFurnitureInventory(user_id)

  table.insert(furnitureList, furnitureProp)

  saveFurnitureInventory(user_id, furnitureList)

  exports.oxmysql:query_async("DELETE FROM ds_homes_marketplace WHERE id = ?", {
    listingId
  })

  Cache.invalidateSalesBalance(sellerId)
  Cache.invalidateMarketplace()

  releaseFurnitureLock(user_id)

  DebugPrint(
    string.format("User_id %d comprou móvel '%s' do marketplace (vendedor: %d) por $%d", user_id, furnitureProp, sellerId,
      price), "success")

  Logs.marketplace("comprar", user_id, {
    { name = "Móvel", value = furnitureProp, inline = true },
    { name = "Vendedor", value = tostring(sellerId), inline = true },
    { name = "Preço", value = string.format("$%s", price), inline = true },
  })

  return {
    success = true,
    message = _L('marketplace_purchase_success')
  }
end)

lib.callback.register('homes:withdrawSalesBalance', function(source)
  local user_id = Adapter:getUserId(source)

  if not user_id then return { success = false, message = _L('user_not_found') } end

  local balance = Cache.getSalesBalance(user_id)
  if not balance then
    local salesBalance = exports.oxmysql:query_async(
      "SELECT balance FROM ds_homes_sales_balance WHERE user_id = ?",
      {
        user_id
      })

    if not salesBalance or not salesBalance[1] then
      return { success = false, message = _L('no_sales_balance') }
    end

    balance = salesBalance[1].balance or 0
    Cache.setSalesBalance(user_id, balance)
  end

  if balance <= 0 then
    return { success = false, message = _L('no_available_balance') }
  end

  local giveResult = Adapter:giveBankMoney(user_id, balance)
  if giveResult == false then
    return { success = false, message = _L('error_giving_money') }
  end

  exports.oxmysql:query_async("UPDATE ds_homes_sales_balance SET balance = 0 WHERE user_id = ?", {
    user_id
  })

  Cache.setSalesBalance(user_id, 0)

  DebugPrint(string.format("User_id %d sacou $%d do saldo de vendas", user_id, balance), "success")

  Logs.marketplace("sacar_saldo", user_id, {
    { name = "Valor", value = string.format("$%s", balance), inline = true },
  })

  return {
    success = true,
    message = _L('withdrawal_success', balance),
    amount = balance
  }
end)
