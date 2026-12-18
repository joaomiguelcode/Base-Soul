local function addToSalesBalance(user_id, amount)
  local existing = exports.oxmysql:query_async(
    "SELECT balance FROM ds_homes_sales_balance WHERE user_id = ?", { user_id }
  )
  if existing and existing[1] then
    exports.oxmysql:query_async(
      "UPDATE ds_homes_sales_balance SET balance = balance + ? WHERE user_id = ?",
      { amount, user_id }
    )
  else
    exports.oxmysql:query_async(
      "INSERT INTO ds_homes_sales_balance (user_id, balance) VALUES (?, ?)",
      { user_id, amount }
    )
  end
  Cache.invalidateSalesBalance(user_id)
end

lib.callback.register('homes:listForRent', function(source, data)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false, message = _L('user_not_found') } end

  if not CFG['preferences'].rental or not CFG['preferences'].rental.enabled then
    return { success = false, message = _L('rental_disabled') }
  end

  local propertyName = data.propertyName
  local rentPrice = tonumber(data.rentPrice)
  local durationDays = tonumber(data.durationDays)

  if not propertyName or not rentPrice or not durationDays then
    return { success = false, message = _L('invalid_data') }
  end

  local rentalCfg = CFG['preferences'].rental
  if rentPrice < rentalCfg.minRentPrice or rentPrice > rentalCfg.maxRentPrice then
    return { success = false, message = _L('rental_invalid_price', rentalCfg.minRentPrice, rentalCfg.maxRentPrice) }
  end

  if durationDays < rentalCfg.minDurationDays or durationDays > rentalCfg.maxDurationDays then
    return { success = false, message = _L('rental_invalid_duration', rentalCfg.minDurationDays, rentalCfg.maxDurationDays) }
  end

  local property = exports.oxmysql:query_async(
    "SELECT id, is_rented, is_financed FROM ds_homes WHERE user_id = ? AND name = ?",
    { user_id, propertyName }
  )

  if not property or not property[1] then
    return { success = false, message = _L('property_not_yours') }
  end

  if property[1].is_rented then
    return { success = false, message = _L('rental_already_rented') }
  end

  if property[1].is_financed then
    return { success = false, message = _L('rental_cannot_rent_financed') }
  end

  local existingRental = exports.oxmysql:query_async(
    "SELECT id FROM ds_homes_rentals WHERE home_id = ? AND status = 'available'",
    { property[1].id }
  )

  if existingRental and existingRental[1] then
    return { success = false, message = _L('rental_already_listed') }
  end

  exports.oxmysql:query_async(
    "INSERT INTO ds_homes_rentals (home_id, owner_id, rent_price, rent_duration_days, status, created_at) VALUES (?, ?, ?, ?, 'available', ?)",
    { property[1].id, user_id, rentPrice, durationDays, os.time() }
  )

  Logs.financial("listar_aluguel", user_id, propertyName, {
    { name = "Aluguel", value = string.format("$%s", rentPrice), inline = true },
    { name = "Duração", value = string.format("%d dias", durationDays), inline = true },
  })

  return { success = true, message = _L('rental_listed') }
end)

lib.callback.register('homes:cancelRentalListing', function(source, rentalId)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false, message = _L('user_not_found') } end

  local rental = exports.oxmysql:query_async(
    "SELECT id, owner_id, status FROM ds_homes_rentals WHERE id = ?",
    { rentalId }
  )

  if not rental or not rental[1] then
    return { success = false, message = _L('rental_not_found') }
  end

  if rental[1].owner_id ~= user_id then
    return { success = false, message = _L('rental_not_yours') }
  end

  if rental[1].status ~= 'available' then
    return { success = false, message = _L('rental_cannot_cancel_active') }
  end

  exports.oxmysql:query_async("DELETE FROM ds_homes_rentals WHERE id = ?", { rentalId })

  return { success = true, message = _L('rental_cancelled') }
end)

lib.callback.register('homes:rentProperty', function(source, rentalId)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false, message = _L('user_not_found') } end

  local rental = exports.oxmysql:query_async(
    "SELECT r.*, h.name as home_name, h.user_id as home_owner_id FROM ds_homes_rentals r JOIN ds_homes h ON r.home_id = h.id WHERE r.id = ? AND r.status = 'available'",
    { rentalId }
  )

  if not rental or not rental[1] then
    return { success = false, message = _L('rental_not_found') }
  end

  local rentalData = rental[1]

  if rentalData.owner_id == user_id then
    return { success = false, message = _L('rental_cannot_rent_own') }
  end

  if not Payment.process(user_id, rentalData.rent_price, Payment.getMethod(nil)) then
    return { success = false, message = _L('not_enough_money') }
  end

  local taxPercentage = CFG['preferences'].rental.ownerTaxPercentage or 0.05
  local ownerAmount = math.floor(rentalData.rent_price * (1 - taxPercentage))
  addToSalesBalance(rentalData.owner_id, ownerAmount)

  local nextDue = os.time() + (rentalData.rent_duration_days * 24 * 60 * 60)

  exports.oxmysql:query_async(
    "UPDATE ds_homes_rentals SET tenant_id = ?, status = 'active', next_payment_due = ? WHERE id = ?",
    { user_id, nextDue, rentalId }
  )

  exports.oxmysql:query_async(
    "UPDATE ds_homes SET is_rented = TRUE, rental_id = ? WHERE id = ?",
    { rentalId, rentalData.home_id }
  )

  local homeData = exports.oxmysql:query_async("SELECT residents FROM ds_homes WHERE id = ?", { rentalData.home_id })
  local residents = {}
  if homeData and homeData[1] and homeData[1].residents and homeData[1].residents ~= "" then
    residents = json.decode(homeData[1].residents) or {}
  end

  table.insert(residents, { id = user_id, canFurnish = false, canAccessChest = true })

  exports.oxmysql:query_async(
    "UPDATE ds_homes SET residents = ? WHERE id = ?",
    { json.encode(residents), rentalData.home_id }
  )

  Cache.invalidateUserHome(rentalData.owner_id)
  Cache.invalidateUserHome(user_id)

  Notifications.sendToOwner(rentalData.owner_id, 'sucesso', _L('rental_tenant_moved_in', rentalData.home_name))

  Logs.financial("alugar", user_id, rentalData.home_name, {
    { name = "Dono", value = tostring(rentalData.owner_id), inline = true },
    { name = "Aluguel", value = string.format("$%s", rentalData.rent_price), inline = true },
  })

  return { success = true, message = _L('rental_success', rentalData.home_name) }
end)

lib.callback.register('homes:payRent', function(source, rentalId)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false, message = _L('user_not_found') } end

  local rental = exports.oxmysql:query_async(
    "SELECT r.*, h.name as home_name FROM ds_homes_rentals r JOIN ds_homes h ON r.home_id = h.id WHERE r.id = ? AND r.tenant_id = ? AND r.status = 'active'",
    { rentalId, user_id }
  )

  if not rental or not rental[1] then
    return { success = false, message = _L('rental_not_found') }
  end

  local rentalData = rental[1]

  if not Payment.process(user_id, rentalData.rent_price, Payment.getMethod(nil)) then
    return { success = false, message = _L('not_enough_money') }
  end

  local taxPercentage = CFG['preferences'].rental.ownerTaxPercentage or 0.05
  local ownerAmount = math.floor(rentalData.rent_price * (1 - taxPercentage))
  addToSalesBalance(rentalData.owner_id, ownerAmount)

  local nextDue = os.time() + (rentalData.rent_duration_days * 24 * 60 * 60)

  exports.oxmysql:query_async(
    "UPDATE ds_homes_rentals SET next_payment_due = ? WHERE id = ?",
    { nextDue, rentalId }
  )

  Notifications.sendToOwner(rentalData.owner_id, 'sucesso',
    string.format("Aluguel de $%d recebido pela propriedade '%s' (saldo)", ownerAmount, rentalData.home_name))

  Logs.financial("pagar_aluguel", user_id, rentalData.home_name, {
    { name = "Valor", value = string.format("$%s", rentalData.rent_price), inline = true },
    { name = "Dono", value = tostring(rentalData.owner_id), inline = true },
  })

  return { success = true, message = _L('rental_paid', rentalData.home_name) }
end)

lib.callback.register('homes:endRental', function(source, propertyName)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false, message = _L('user_not_found') } end

  local property = exports.oxmysql:query_async(
    "SELECT id, rental_id FROM ds_homes WHERE user_id = ? AND name = ?",
    { user_id, propertyName }
  )

  if not property or not property[1] or not property[1].rental_id then
    return { success = false, message = _L('rental_not_found') }
  end

  local rental = exports.oxmysql:query_async(
    "SELECT id, tenant_id, rent_price, next_payment_due, rent_duration_days FROM ds_homes_rentals WHERE id = ? AND status = 'active'",
    { property[1].rental_id }
  )

  if not rental or not rental[1] then
    return { success = false, message = _L('rental_not_found') }
  end

  local tenantId = rental[1].tenant_id

  if tenantId and rental[1].next_payment_due and rental[1].next_payment_due > os.time() then
    local remainingSeconds = rental[1].next_payment_due - os.time()
    local totalSeconds = (rental[1].rent_duration_days or 7) * 24 * 60 * 60
    local refundPercentage = math.min(remainingSeconds / totalSeconds, 1.0)
    local refund = math.floor(rental[1].rent_price * refundPercentage)
    if refund > 0 then
      local paid = Adapter:tryFullPayment(user_id, refund)
      if not paid then
        local ownerBalance = exports.oxmysql:query_async(
          "SELECT balance FROM ds_homes_sales_balance WHERE user_id = ?", { user_id }
        )
        local currentBalance = (ownerBalance and ownerBalance[1] and ownerBalance[1].balance) or 0
        if currentBalance >= refund then
          exports.oxmysql:query_async(
            "UPDATE ds_homes_sales_balance SET balance = balance - ? WHERE user_id = ?",
            { refund, user_id }
          )
          Cache.invalidateSalesBalance(user_id)
          paid = true
        end
      end

      if not paid then
        return { success = false, message = "Você não tem dinheiro suficiente para pagar a multa de $" .. refund .. " ao inquilino." }
      end

      addToSalesBalance(tenantId, refund)
      Notifications.send(tenantId, 'aviso',
        string.format("Contrato de aluguel encerrado pelo proprietário. Reembolso de $%d adicionado ao seu saldo.", refund))
      Notifications.sendToOwner(user_id, 'negado',
        string.format("Você pagou $%d de multa por encerrar o contrato de '%s'.", refund, propertyName))
    end
  end

  exports.oxmysql:query_async(
    "UPDATE ds_homes_rentals SET status = 'ended', ended_at = ? WHERE id = ?",
    { os.time(), rental[1].id }
  )

  exports.oxmysql:query_async(
    "UPDATE ds_homes SET is_rented = FALSE, rental_id = NULL WHERE id = ?",
    { property[1].id }
  )

  if tenantId then
    local homeData = exports.oxmysql:query_async("SELECT residents FROM ds_homes WHERE id = ?", { property[1].id })
    if homeData and homeData[1] and homeData[1].residents and homeData[1].residents ~= "" then
      local residents = json.decode(homeData[1].residents) or {}
      local newResidents = {}
      for _, resident in ipairs(residents) do
        local resId = resident.id or resident
        if resId ~= tenantId then
          table.insert(newResidents, resident)
        end
      end
      exports.oxmysql:query_async(
        "UPDATE ds_homes SET residents = ? WHERE id = ?",
        { json.encode(newResidents), property[1].id }
      )
    end

    Cache.invalidateUserHome(tenantId)
    Notifications.send(tenantId, 'aviso', _L('rental_ended_tenant', propertyName))
  end

  Cache.invalidateUserHome(user_id)

  Logs.financial("encerrar_aluguel", user_id, propertyName)

  return { success = true, message = _L('rental_ended') }
end)

lib.callback.register('homes:getAvailableRentals', function(source, page, limit)
  page = page or 1
  limit = limit or 20
  local offset = (page - 1) * limit

  local rentals = exports.oxmysql:query_async([[
    SELECT r.id, r.rent_price, r.rent_duration_days, r.created_at, r.owner_id,
           h.name as home_name, h.building_name, h.interior
    FROM ds_homes_rentals r
    JOIN ds_homes h ON r.home_id = h.id
    WHERE r.status = 'available'
    ORDER BY r.created_at DESC
    LIMIT ? OFFSET ?
  ]], { limit, offset })

  local total = exports.oxmysql:query_async(
    "SELECT COUNT(*) as total FROM ds_homes_rentals WHERE status = 'available'"
  )

  local items = {}
  if rentals then
    for _, rental in ipairs(rentals) do
      local buildingName = rental.building_name or rental.home_name
      local homeConfig = nil
      for _, cfg in ipairs(CFG['homes']) do
        if cfg.name == buildingName then
          homeConfig = cfg
          break
        end
      end

      local identity = Adapter:getUserIdentity(rental.owner_id)
      local ownerName = identity and (identity.name .. " " .. identity.surname) or _L('unknown')

      table.insert(items, {
        id = rental.id,
        homeName = rental.home_name,
        buildingName = rental.building_name,
        ownerId = rental.owner_id,
        ownerName = ownerName,
        rentPrice = rental.rent_price,
        durationDays = rental.rent_duration_days,
        image = homeConfig and homeConfig.image or nil,
        interior = rental.interior,
        createdAt = rental.created_at
      })
    end
  end

  return {
    items = items,
    total = total and total[1] and total[1].total or 0,
    page = page,
    pages = math.ceil((total and total[1] and total[1].total or 0) / limit)
  }
end)

lib.callback.register('homes:getMyRentals', function(source)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { asOwner = {}, asTenant = {} } end

  local asOwner = exports.oxmysql:query_async([[
    SELECT r.*, h.name as home_name
    FROM ds_homes_rentals r
    JOIN ds_homes h ON r.home_id = h.id
    WHERE r.owner_id = ? AND r.status IN ('available', 'active')
  ]], { user_id })

  local asTenant = exports.oxmysql:query_async([[
    SELECT r.*, h.name as home_name
    FROM ds_homes_rentals r
    JOIN ds_homes h ON r.home_id = h.id
    WHERE r.tenant_id = ? AND r.status = 'active'
  ]], { user_id })

  local ownerItems = {}
  if asOwner then
    for _, rental in ipairs(asOwner) do
      local tenantName = nil
      if rental.tenant_id then
        local tenantIdentity = Adapter:getUserIdentity(rental.tenant_id)
        tenantName = tenantIdentity and (tenantIdentity.name .. " " .. tenantIdentity.surname) or _L('unknown')
      end
      table.insert(ownerItems, {
        rentalId = rental.id,
        homeName = rental.home_name,
        rentPrice = rental.rent_price,
        durationDays = rental.rent_duration_days,
        nextPaymentDue = rental.next_payment_due,
        status = rental.status,
        role = "owner",
        tenantId = rental.tenant_id,
        tenantName = tenantName,
        missedPayments = rental.missed_payments or 0
      })
    end
  end

  local tenantItems = {}
  if asTenant then
    for _, rental in ipairs(asTenant) do
      local ownerIdentity = Adapter:getUserIdentity(rental.owner_id)
      local ownerName = ownerIdentity and (ownerIdentity.name .. " " .. ownerIdentity.surname) or _L('unknown')
      table.insert(tenantItems, {
        rentalId = rental.id,
        homeName = rental.home_name,
        rentPrice = rental.rent_price,
        durationDays = rental.rent_duration_days,
        nextPaymentDue = rental.next_payment_due,
        status = rental.status,
        role = "tenant",
        ownerId = rental.owner_id,
        ownerName = ownerName,
        missedPayments = rental.missed_payments or 0
      })
    end
  end

  return {
    asOwner = ownerItems,
    asTenant = tenantItems
  }
end)

local function evictTenant(rental, property)
  local tenantId = rental.tenant_id

  exports.oxmysql:query_async(
    "UPDATE ds_homes_rentals SET status = 'evicted', ended_at = ? WHERE id = ?",
    { os.time(), rental.id }
  )

  exports.oxmysql:query_async(
    "UPDATE ds_homes SET is_rented = FALSE, rental_id = NULL WHERE id = ?",
    { property.id }
  )

  if tenantId then
    local homeData = exports.oxmysql:query_async("SELECT residents FROM ds_homes WHERE id = ?", { property.id })
    if homeData and homeData[1] and homeData[1].residents and homeData[1].residents ~= "" then
      local residents = json.decode(homeData[1].residents) or {}
      local newResidents = {}
      for _, resident in ipairs(residents) do
        local resId = resident.id or resident
        if resId ~= tenantId then
          table.insert(newResidents, resident)
        end
      end
      exports.oxmysql:query_async(
        "UPDATE ds_homes SET residents = ? WHERE id = ?",
        { json.encode(newResidents), property.id }
      )
    end

    Cache.invalidateUserHome(tenantId)
    Notifications.send(tenantId, 'negado', _L('rental_evicted', property.name))
  end

  Cache.invalidateUserHome(rental.owner_id)
  Notifications.sendToOwner(rental.owner_id, 'aviso', _L('rental_tenant_evicted', property.name))
end

CreateThread(function()
  while true do
    Wait(1800000)

    if not CFG['preferences'].rental or not CFG['preferences'].rental.enabled then
      goto continue_rental
    end

    local rentalCfg = CFG['preferences'].rental
    local gracePeriodSeconds = (rentalCfg.gracePeriodHours or 24) * 3600
    local maxMissed = rentalCfg.maxMissedPayments or 2

    local overdueRentals = exports.oxmysql:query_async([[
      SELECT r.*, h.id as prop_id, h.name as home_name, h.user_id as home_owner_id
      FROM ds_homes_rentals r
      JOIN ds_homes h ON r.home_id = h.id
      WHERE r.status = 'active' AND r.next_payment_due < ?
    ]], { os.time() - gracePeriodSeconds })

    if overdueRentals then
      for _, rental in ipairs(overdueRentals) do
        local missedCount = math.floor((os.time() - rental.next_payment_due) / (rental.rent_duration_days * 24 * 3600)) + 1

        if missedCount >= maxMissed then
          evictTenant(rental, { id = rental.home_id, name = rental.home_name })
          DebugPrint(string.format("[RENTAL] Inquilino %d despejado de '%s' por %d pagamentos atrasados", rental.tenant_id, rental.home_name, missedCount), "warning")
        else
          Notifications.send(rental.tenant_id, 'aviso', _L('rental_payment_overdue', rental.home_name))
          Notifications.sendToOwner(rental.owner_id, 'aviso', _L('rental_payment_overdue_owner', rental.home_name))
        end
      end
    end

    ::continue_rental::
  end
end)
