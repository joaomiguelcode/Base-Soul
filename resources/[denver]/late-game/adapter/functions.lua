local SERVER = IsDuplicityVersion()
Adapter = {}

if SERVER then
  local Tunnel = module("vrp", "lib/Tunnel")
  local Proxy = module("vrp", "lib/Proxy")
  vRP = Proxy.getInterface("vRP")
  vRPclient = Tunnel.getInterface("vRP")

  src = {}
  Tunnel.bindInterface(GetCurrentResourceName(), src)
  vCLIENT = Tunnel.getInterface(GetCurrentResourceName())

  function Adapter:getUserId(source)
    return vRP.Passport(source)
  end

  function Adapter:hasPermission(user_id, permission)
    -- print(user_id, permission, vRP.HasPermission(user_id, permission))
    return vRP.HasPermission(user_id, permission)
  end

  function Adapter:getUserSource(user_id)
    return vRP.Source(user_id)
  end

  function Adapter:getUserIdentity(user_id)
    return {
      name = vRP.Identity(user_id).name,
      surname = vRP.Identity(user_id).name2,
    }
  end

  function Adapter:revivePlayer(source, keepWeapons)
    local user_id = Adapter:getUserId(source)
    vRP._Revive(source, 200)
    vRP._UpgradeThirst(user_id, 100)
    vRP._UpgradeHunger(user_id, 100)
    TriggerClientEvent('hud:Active', source, true)
    if not keepWeapons then
      RemoveAllPedWeapons(GetPlayerPed(source), true)
    end
  end

  function Adapter:giveWeapon(source, weapon, ammo)
    -- local ped = GetPlayerPed(source)
    -- if ped and DoesEntityExist(ped) then
    --   local weaponHash = type(weapon) == "string" and GetHashKey(weapon) or weapon
    --   GiveWeaponToPed(ped, weaponHash, ammo or 0, false, true)
    --   SetCurrentPedWeapon(ped, weaponHash, true)
    -- end
  end

  function Adapter:clearInventory(source)
    local user_id = Adapter:getUserId(source)
    if user_id and vRP.ClearInventory then
      vRP.ClearInventory(user_id, "")
    end
  end

  function Adapter:backupInventory(source)
    local user_id = Adapter:getUserId(source)
    if not user_id then return nil end

    local Datatable = vRP.Datatable and vRP.Datatable(user_id)
    if not Datatable or not Datatable.Inventory then return nil end

    local backup = {}
    for slot, data in pairs(Datatable.Inventory) do
      if type(data) == "table" and data.item then
        backup[slot] = {
          item = data.item,
          amount = data.amount,
          metadatas = data.metadatas
        }
      end
    end
    return backup
  end

  function Adapter:restoreInventory(source, backup)
    if not backup then return false end
    local user_id = Adapter:getUserId(source)
    if not user_id then return false end

    local Datatable = vRP.Datatable and vRP.Datatable(user_id)
    if not Datatable then return false end

    Datatable.Inventory = {}
    for slot, data in pairs(backup) do
      Datatable.Inventory[slot] = {
        item = data.item,
        amount = data.amount,
        metadatas = data.metadatas
      }
    end

    if source and GetPlayerPed(source) ~= 0 then
      TriggerClientEvent("inventory:Update", source, "Backpack")
    end
    return true
  end

  -- ========================================
  -- SISTEMA DE NOTIFICAÇÕES (SERVER-SIDE)
  -- ========================================

  function Adapter:notify(source, langKey, ...)
    if not Langs[langKey] then
      print(string.format("[Adapter] ERRO: Chave de lang não encontrada: %s", langKey))
      return
    end

    local lang = Langs[langKey]
    local message = string.format(lang.message, ...)
    SendNotification(source, lang.type, message)
  end

  function Adapter:notifyCustom(source, notifType, message)
    SendNotification(source, notifType, message)
  end
else
  -- ========================================
  -- SISTEMA DE NOTIFICAÇÕES (CLIENT-SIDE)
  -- ========================================

  function Adapter:notify(langKey, ...)
    if not Langs[langKey] then
      print(string.format("[Adapter] ERRO: Chave de lang não encontrada: %s", langKey))
      return
    end

    local lang = Langs[langKey]
    local message = string.format(lang.message, ...)
    SendNotificationClient(lang.type, message)
  end

  function Adapter:notifyCustom(notifType, message)
    SendNotificationClient(notifType, message)
  end
end
