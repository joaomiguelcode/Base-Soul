Payment = {}

function Payment.process(user_id, amount, method, forceMethod)
  if method == "coins" then
    local coinsCfg = CFG['preferences'].coins
    if not forceMethod and (not coinsCfg or not coinsCfg.enabled) then
      return false
    end
    return Adapter:tryPaymentCoins(user_id, amount)
  end

  return Adapter:tryFullPayment(user_id, amount)
end

function Payment.getMethod(data)
  if data and data.paymentMethod == "coins" then
    local coinsCfg = CFG['preferences'].coins
    if coinsCfg and coinsCfg.enabled then
      return "coins"
    end
  end
  return "money"
end

function Payment.getCoinsConfig()
  local cfg = CFG['preferences'].coins
  if not cfg or not cfg.enabled then
    return { enabled = false }
  end
  return {
    enabled = true,
    label = cfg.label or "Coins",
  }
end

lib.callback.register('homes:getPaymentConfig', function(source)
  return Payment.getCoinsConfig()
end)
