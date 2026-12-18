Notifications = {}

function Notifications.send(user_id, notifType, message, data)
  if not CFG['preferences'].notifications or not CFG['preferences'].notifications.enabled then return end

  local source = Adapter:getUserSource(user_id)

  if source then
    TriggerClientEvent('Notify', source, notifType, message, 7000)
    DebugPrint(string.format("[NOTIFICATION] Enviada para user_id %d (online): %s", user_id, message), "info")
  else
    local maxStored = CFG['preferences'].notifications.maxStoredNotifications or 50

    local count = exports.oxmysql:query_async(
      "SELECT COUNT(*) as total FROM ds_homes_notifications WHERE user_id = ? AND read_at IS NULL",
      { user_id }
    )

    if count and count[1] and count[1].total >= maxStored then
      exports.oxmysql:query_async(
        "DELETE FROM ds_homes_notifications WHERE user_id = ? AND read_at IS NOT NULL ORDER BY created_at ASC LIMIT 10",
        { user_id }
      )
    end

    exports.oxmysql:query_async(
      "INSERT INTO ds_homes_notifications (user_id, type, message, data, created_at) VALUES (?, ?, ?, ?, ?)",
      { user_id, notifType, message, data and json.encode(data) or nil, os.time() }
    )

    DebugPrint(string.format("[NOTIFICATION] Armazenada para user_id %d (offline): %s", user_id, message), "info")
  end
end

function Notifications.sendToOwner(ownerId, notifType, message, data)
  Notifications.send(ownerId, notifType, message, data)
end

function Notifications.sendToResidents(ownerId, homeName, notifType, message, excludeUserId)
  if not CFG['preferences'].notifications or not CFG['preferences'].notifications.enabled then return end

  local homeData = exports.oxmysql:query_async(
    "SELECT residents FROM ds_homes WHERE user_id = ? AND name = ?",
    { ownerId, homeName }
  )

  if not homeData or not homeData[1] then
    homeData = exports.oxmysql:query_async(
      "SELECT user_id, residents FROM ds_homes WHERE name = ?",
      { homeName }
    )
  end

  if homeData and homeData[1] then
    local actualOwnerId = homeData[1].user_id or ownerId

    if actualOwnerId ~= excludeUserId then
      Notifications.send(actualOwnerId, notifType, message)
    end

    if homeData[1].residents and homeData[1].residents ~= "" then
      local residents = json.decode(homeData[1].residents) or {}
      for _, resident in ipairs(residents) do
        local residentId = resident.id or resident
        if residentId ~= excludeUserId then
          Notifications.send(residentId, notifType, message)
        end
      end
    end
  end
end

function Notifications.getUnread(user_id)
  local notifications = exports.oxmysql:query_async(
    "SELECT id, type, message, data, created_at FROM ds_homes_notifications WHERE user_id = ? AND read_at IS NULL ORDER BY created_at DESC LIMIT 50",
    { user_id }
  )

  if notifications then
    for _, notif in ipairs(notifications) do
      if notif.data then
        notif.data = json.decode(notif.data)
      end
    end
  end

  return notifications or {}
end

function Notifications.markRead(user_id, notificationId)
  exports.oxmysql:query_async(
    "UPDATE ds_homes_notifications SET read_at = ? WHERE id = ? AND user_id = ?",
    { os.time(), notificationId, user_id }
  )
end

function Notifications.clearAll(user_id)
  exports.oxmysql:query_async(
    "UPDATE ds_homes_notifications SET read_at = ? WHERE user_id = ? AND read_at IS NULL",
    { os.time(), user_id }
  )
end

function Notifications.deliverStored(user_id)
  local stored = Notifications.getUnread(user_id)
  if #stored > 0 then
    local source = Adapter:getUserSource(user_id)
    if source then
      for _, notif in ipairs(stored) do
        TriggerClientEvent('Notify', source, notif.type, notif.message, 7000)
        Notifications.markRead(user_id, notif.id)
      end
      DebugPrint(string.format("[NOTIFICATION] %d notificações armazenadas entregues para user_id %d", #stored, user_id), "info")
    end
  end
end

lib.callback.register('homes:getNotifications', function(source)
  local user_id = Adapter:getUserId(source)
  if not user_id then return {} end
  return Notifications.getUnread(user_id)
end)

lib.callback.register('homes:markNotificationRead', function(source, notificationId)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false } end
  Notifications.markRead(user_id, notificationId)
  return { success = true }
end)

lib.callback.register('homes:clearNotifications', function(source)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false } end
  Notifications.clearAll(user_id)
  return { success = true }
end)
