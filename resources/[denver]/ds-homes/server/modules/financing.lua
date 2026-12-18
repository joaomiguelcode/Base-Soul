lib.callback.register('homes:getFinancingSimulation', function(source, propertyName, installments)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false, message = _L('user_not_found') } end

  if not CFG['preferences'].financing or not CFG['preferences'].financing.enabled then
    return { success = false, message = _L('financing_disabled') }
  end

  installments = tonumber(installments)

  if not propertyName then
    return { success = false, message = _L('home_not_found') }
  end

  local financingCfg = CFG['preferences'].financing

  if not installments or installments < financingCfg.minInstallments or installments > financingCfg.maxInstallments then
    return { success = false, message = _L('financing_invalid_installments', financingCfg.minInstallments, financingCfg.maxInstallments) }
  end

  local homeConfig = nil
  for _, cfg in ipairs(CFG['homes']) do
    if cfg.name == propertyName then
      homeConfig = cfg
      break
    end
  end

  if not homeConfig then
    return { success = false, message = _L('home_not_found') }
  end

  local totalPrice = homeConfig.price
  local downPayment = math.floor(totalPrice * financingCfg.downPaymentPercentage)
  local financedAmount = totalPrice - downPayment
  local interestRate = financingCfg.interestRate
  local totalWithInterest = math.floor(financedAmount * (1 + interestRate))
  local installmentValue = math.floor(totalWithInterest / installments)
  local totalCost = downPayment + (installmentValue * installments)

  return {
    success = true,
    simulation = {
      totalPrice = totalPrice,
      downPayment = downPayment,
      financedAmount = financedAmount,
      interestRate = interestRate * 100,
      installments = installments,
      installmentValue = installmentValue,
      totalCost = totalCost,
      intervalDays = financingCfg.installmentIntervalDays,
    }
  }
end)

lib.callback.register('homes:purchaseWithFinancing', function(source, data)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false, message = _L('user_not_found') } end

  if not CFG['preferences'].financing or not CFG['preferences'].financing.enabled then
    return { success = false, message = _L('financing_disabled') }
  end

  local propertyName = data.propertyName
  local installments = tonumber(data.installments)
  local financingCfg = CFG['preferences'].financing

  if not propertyName then
    return { success = false, message = _L('home_not_found') }
  end

  if not installments or installments < financingCfg.minInstallments or installments > financingCfg.maxInstallments then
    return { success = false, message = _L('financing_invalid_installments', financingCfg.minInstallments, financingCfg.maxInstallments) }
  end

  local homeConfig = nil
  for _, cfg in ipairs(CFG['homes']) do
    if cfg.name == propertyName then
      homeConfig = cfg
      break
    end
  end

  if not homeConfig then
    return { success = false, message = _L('home_not_found') }
  end

  local userProperties = exports.oxmysql:query_async("SELECT name FROM ds_homes WHERE user_id = ?", { user_id })
  local maxProperties = getMaxProperties()
  if userProperties and #userProperties >= maxProperties then
    return { success = false, message = _L('max_properties_reached', maxProperties) }
  end

  local intercomNumber = nil
  local finalPropertyName = homeConfig.name

  if homeConfig.type == 'apartment' then
    local apartmentsInBuilding = exports.oxmysql:query_async(
      "SELECT name FROM ds_homes WHERE name LIKE ? ORDER BY name ASC",
      { homeConfig.name .. ' - Apt %' }
    )

    local apartmentCount = apartmentsInBuilding and #apartmentsInBuilding or 0
    local maxApartments = homeConfig.maxApartments or 50

    if apartmentCount >= maxApartments then
      return { success = false, message = _L('all_apartments_occupied') }
    end

    local usedNumbers = {}
    if apartmentsInBuilding then
      for _, apt in ipairs(apartmentsInBuilding) do
        local num = apt.name:match("Apt (%d+)")
        if num then
          usedNumbers[tonumber(num)] = true
        end
      end
    end

    for i = 101, 100 + maxApartments do
      if not usedNumbers[i] then
        intercomNumber = i
        break
      end
    end

    if not intercomNumber then
      return { success = false, message = _L('error_generating_apartment_number') }
    end

    finalPropertyName = string.format("%s - Apt %d", homeConfig.name, intercomNumber)
  else
    local homeOccupied = exports.oxmysql:query_async("SELECT user_id FROM ds_homes WHERE name = ?", { homeConfig.name })
    if homeOccupied and homeOccupied[1] then
      return { success = false, message = _L('home_already_owned') }
    end
  end

  local totalPrice = homeConfig.price
  local downPayment = math.floor(totalPrice * financingCfg.downPaymentPercentage)
  local financedAmount = totalPrice - downPayment
  local interestRate = financingCfg.interestRate
  local totalWithInterest = math.floor(financedAmount * (1 + interestRate))
  local installmentValue = math.floor(totalWithInterest / installments)

  if not Payment.process(user_id, downPayment, "money") then
    return { success = false, message = _L('not_enough_money') }
  end

  local iptuDueDate = nil
  if homeConfig.needsIptu then
    iptuDueDate = os.time() + (15 * 24 * 60 * 60)
  end

  exports.oxmysql:query_async(
    "INSERT INTO ds_homes (user_id, name, building_name, apartment_number, furniture, chest, residents, iptu, is_financed) VALUES (?, ?, ?, ?, ?, ?, ?, ?, TRUE)",
    {
      user_id,
      finalPropertyName,
      homeConfig.name,
      intercomNumber,
      json.encode({}),
      json.encode({}),
      json.encode({}),
      iptuDueDate
    }
  )

  local homeRecord = exports.oxmysql:query_async(
    "SELECT id FROM ds_homes WHERE user_id = ? AND name = ?",
    { user_id, finalPropertyName }
  )

  local nextPaymentDue = os.time() + (financingCfg.installmentIntervalDays * 24 * 60 * 60)

  exports.oxmysql:query_async(
    "INSERT INTO ds_homes_financing (user_id, home_name, building_name, total_price, down_payment, financed_amount, interest_rate, total_installments, installment_value, next_payment_due, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'active', ?)",
    {
      user_id,
      finalPropertyName,
      homeConfig.name,
      totalPrice,
      downPayment,
      financedAmount,
      interestRate * 100,
      installments,
      installmentValue,
      nextPaymentDue,
      os.time()
    }
  )

  local financingRecord = exports.oxmysql:query_async(
    "SELECT id FROM ds_homes_financing WHERE user_id = ? AND home_name = ? AND status = 'active' ORDER BY id DESC LIMIT 1",
    { user_id, finalPropertyName }
  )

  if financingRecord and financingRecord[1] and homeRecord and homeRecord[1] then
    exports.oxmysql:query_async(
      "UPDATE ds_homes SET financing_id = ? WHERE id = ?",
      { financingRecord[1].id, homeRecord[1].id }
    )
  end

  Cache.invalidateUserHome(user_id)
  Cache.invalidateOccupiedHomes()

  DebugPrint(
    string.format("[FINANCING] User_id %d financiou '%s': entrada $%d, %d parcelas de $%d (juros %.0f%%)",
      user_id, finalPropertyName, downPayment, installments, installmentValue, interestRate * 100),
    "success"
  )

  Logs.financial("financiar", user_id, finalPropertyName, {
    { name = "Entrada", value = string.format("$%s", downPayment), inline = true },
    { name = "Parcelas", value = string.format("%dx $%s", installments, installmentValue), inline = true },
    { name = "Juros", value = string.format("%.0f%%", interestRate * 100), inline = true },
  })

  local allProperties = GetAllUserProperties(source)
  if allProperties and allProperties.success then
    TriggerClientEvent('homes:updatePropertyCache', source, allProperties.properties)
  end

  return {
    success = true,
    message = _L('financing_success', downPayment, installments, installmentValue)
  }
end)

lib.callback.register('homes:payInstallment', function(source, financingId)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false, message = _L('user_not_found') } end

  local financing = exports.oxmysql:query_async(
    "SELECT * FROM ds_homes_financing WHERE id = ? AND user_id = ? AND status = 'active'",
    { financingId, user_id }
  )

  if not financing or not financing[1] then
    return { success = false, message = _L('financing_not_found') }
  end

  local fin = financing[1]

  if fin.paid_installments >= fin.total_installments then
    return { success = false, message = _L('financing_completed') }
  end

  if not Payment.process(user_id, fin.installment_value, Payment.getMethod(nil)) then
    return { success = false, message = _L('not_enough_money') }
  end

  local newPaid = fin.paid_installments + 1
  local financingCfg = CFG['preferences'].financing

  if newPaid >= fin.total_installments then
    exports.oxmysql:query_async(
      "UPDATE ds_homes_financing SET paid_installments = ?, missed_payments = 0, status = 'completed', completed_at = ? WHERE id = ?",
      { newPaid, os.time(), fin.id }
    )

    exports.oxmysql:query_async(
      "UPDATE ds_homes SET is_financed = FALSE, financing_id = NULL WHERE user_id = ? AND name = ?",
      { user_id, fin.home_name }
    )

    Cache.invalidateUserHome(user_id)

    DebugPrint(
      string.format("[FINANCING] User_id %d quitou financiamento de '%s' (parcela %d/%d)", user_id, fin.home_name, newPaid, fin.total_installments),
      "success"
    )

    Logs.financial("pagar_parcela", user_id, fin.home_name, {
      { name = "Parcela", value = string.format("%d/%d (final)", newPaid, fin.total_installments), inline = true },
      { name = "Valor", value = string.format("$%s", fin.installment_value), inline = true },
    })

    return { success = true, message = _L('financing_completed') }
  end

  local nextDue = os.time() + (financingCfg.installmentIntervalDays * 24 * 60 * 60)

  exports.oxmysql:query_async(
    "UPDATE ds_homes_financing SET paid_installments = ?, next_payment_due = ?, missed_payments = 0 WHERE id = ?",
    { newPaid, nextDue, fin.id }
  )

  local nextDueDate = os.date("%d/%m/%Y", nextDue)

  DebugPrint(
    string.format("[FINANCING] User_id %d pagou parcela %d/%d de '%s'", user_id, newPaid, fin.total_installments, fin.home_name),
    "success"
  )

  Logs.financial("pagar_parcela", user_id, fin.home_name, {
    { name = "Parcela", value = string.format("%d/%d", newPaid, fin.total_installments), inline = true },
    { name = "Valor", value = string.format("$%s", fin.installment_value), inline = true },
  })

  return {
    success = true,
    message = _L('financing_installment_paid', newPaid, fin.total_installments, nextDueDate)
  }
end)

lib.callback.register('homes:payOffFinancing', function(source, financingId)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false, message = _L('user_not_found') } end

  local financing = exports.oxmysql:query_async(
    "SELECT * FROM ds_homes_financing WHERE id = ? AND user_id = ? AND status = 'active'",
    { financingId, user_id }
  )

  if not financing or not financing[1] then
    return { success = false, message = _L('financing_not_found') }
  end

  local fin = financing[1]
  local remainingInstallments = fin.total_installments - fin.paid_installments
  local remainingTotal = remainingInstallments * fin.installment_value

  local financingCfg = CFG['preferences'].financing
  local discount = math.floor(remainingTotal * (financingCfg.earlyPayoffDiscount or 0.02))
  local payoffAmount = remainingTotal - discount

  if not Payment.process(user_id, payoffAmount, Payment.getMethod(nil)) then
    return { success = false, message = _L('not_enough_money') }
  end

  exports.oxmysql:query_async(
    "UPDATE ds_homes_financing SET paid_installments = total_installments, missed_payments = 0, status = 'completed', completed_at = ? WHERE id = ?",
    { os.time(), fin.id }
  )

  exports.oxmysql:query_async(
    "UPDATE ds_homes SET is_financed = FALSE, financing_id = NULL WHERE user_id = ? AND name = ?",
    { user_id, fin.home_name }
  )

  Cache.invalidateUserHome(user_id)

  DebugPrint(
    string.format("[FINANCING] User_id %d quitou antecipadamente '%s': pagou $%d (desconto $%d)", user_id, fin.home_name, payoffAmount, discount),
    "success"
  )

  Logs.financial("quitar_financiamento", user_id, fin.home_name, {
    { name = "Valor Pago", value = string.format("$%s", payoffAmount), inline = true },
    { name = "Desconto", value = string.format("$%s", discount), inline = true },
  })

  return {
    success = true,
    message = _L('financing_payoff_success', discount)
  }
end)

lib.callback.register('homes:getFinancingDetails', function(source, propertyName)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false, message = _L('user_not_found') } end

  local financing = exports.oxmysql:query_async(
    "SELECT * FROM ds_homes_financing WHERE user_id = ? AND home_name = ? AND status = 'active'",
    { user_id, propertyName }
  )

  if not financing or not financing[1] then
    return { success = false, message = _L('financing_not_found') }
  end

  local fin = financing[1]
  local remainingInstallments = fin.total_installments - fin.paid_installments
  local remainingTotal = remainingInstallments * fin.installment_value
  local financingCfg = CFG['preferences'].financing
  local discount = math.floor(remainingTotal * (financingCfg.earlyPayoffDiscount or 0.02))
  local payoffAmount = remainingTotal - discount

  return {
    success = true,
    financing = {
      id = fin.id,
      homeName = fin.home_name,
      totalPrice = fin.total_price,
      downPayment = fin.down_payment,
      financedAmount = fin.financed_amount,
      interestRate = fin.interest_rate,
      totalInstallments = fin.total_installments,
      paidInstallments = fin.paid_installments,
      installmentValue = fin.installment_value,
      nextPaymentDue = fin.next_payment_due,
      missedPayments = fin.missed_payments,
      remainingInstallments = remainingInstallments,
      remainingTotal = remainingTotal,
      payoffAmount = payoffAmount,
      payoffDiscount = discount,
      createdAt = fin.created_at,
    }
  }
end)

local function seizeProperty(financing)
  exports.oxmysql:query_async(
    "UPDATE ds_homes_financing SET status = 'seized', completed_at = ? WHERE id = ?",
    { os.time(), financing.id }
  )

  local property = exports.oxmysql:query_async(
    "SELECT id FROM ds_homes WHERE user_id = ? AND name = ?",
    { financing.user_id, financing.home_name }
  )

  if property and property[1] then
    exports.oxmysql:query_async("DELETE FROM ds_homes WHERE id = ?", { property[1].id })
  end

  Cache.invalidateUserHome(financing.user_id)
  Cache.invalidateOccupiedHomes()

  Notifications.send(financing.user_id, 'negado', _L('financing_seized', financing.home_name))

  DebugPrint(
    string.format("[FINANCING] Propriedade '%s' de user_id %d apreendida por %d pagamentos perdidos",
      financing.home_name, financing.user_id, financing.missed_payments),
    "warning"
  )
end

CreateThread(function()
  while true do
    Wait(1800000)

    if not CFG['preferences'].financing or not CFG['preferences'].financing.enabled then
      goto continue_financing
    end

    local financingCfg = CFG['preferences'].financing
    local gracePeriodSeconds = (financingCfg.gracePeriodHours or 48) * 3600
    local maxMissed = financingCfg.maxMissedPayments or 3

    local overdueFinancing = exports.oxmysql:query_async([[
      SELECT * FROM ds_homes_financing
      WHERE status = 'active' AND next_payment_due < ?
    ]], { os.time() - gracePeriodSeconds })

    if overdueFinancing then
      for _, fin in ipairs(overdueFinancing) do
        local intervalSeconds = financingCfg.installmentIntervalDays * 24 * 3600
        local missedCount = math.floor((os.time() - fin.next_payment_due) / intervalSeconds) + 1

        exports.oxmysql:query_async(
          "UPDATE ds_homes_financing SET missed_payments = ? WHERE id = ?",
          { missedCount, fin.id }
        )

        if missedCount >= maxMissed then
          fin.missed_payments = missedCount
          seizeProperty(fin)
        else
          Notifications.send(fin.user_id, 'aviso', _L('financing_payment_warning', fin.home_name, 0))
        end
      end
    end

    local warningDays = 3
    local warningThreshold = os.time() + (warningDays * 24 * 3600)

    local upcomingPayments = exports.oxmysql:query_async([[
      SELECT * FROM ds_homes_financing
      WHERE status = 'active' AND next_payment_due > ? AND next_payment_due <= ?
    ]], { os.time(), warningThreshold })

    if upcomingPayments then
      for _, fin in ipairs(upcomingPayments) do
        local daysLeft = math.ceil((fin.next_payment_due - os.time()) / (24 * 3600))
        Notifications.send(fin.user_id, 'aviso', _L('financing_payment_warning', fin.home_name, daysLeft))
      end
    end

    ::continue_financing::
  end
end)
