AddEventHandler('playerDropped', function()
  local user_id = Adapter:getUserId(source)
  if user_id and playersInsideHomes[user_id] then
    local homeOwnerId = playersInsideHomes[user_id].ownerId
    local homeName = playersInsideHomes[user_id].homeName
    local chestKey = homeOwnerId .. ":" .. homeName
    if chestsInUse[chestKey] == user_id then
      chestsInUse[chestKey] = nil
    end
    playersInsideHomes[user_id] = nil
    DebugPrint(string.format("User_id %d desconectou, limpando casa rastreada", user_id), "info")
  end
end)
