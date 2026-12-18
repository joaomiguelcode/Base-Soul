local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

Adapter = {}

function Adapter:Error(message, source, publicMessage)
  if source and source > 0 then
    local text = publicMessage or message
    if text and text ~= '' then
      TriggerClientEvent('Notify', source, 'negado', text, 8000)
    end
  end
end

function Adapter:Notify(source, css, message, timeMs)
  if not source or source <= 0 or not message or message == '' then return end
  TriggerClientEvent('Notify', source, css or 'importante', message, timeMs or 8000)
end

function Adapter:GetUserId(source)
  return vRP.Passport(source)
end

function Adapter:IsAdmin(passport)
  return vRP.HasGroup(passport, "Juridico", 2)
end
