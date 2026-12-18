lib.callback.register('homes:toggleFavorite', function(source, data)
  local user_id = Adapter:getUserId(source)
  if not user_id then
    return { success = false }
  end

  local homeName = data.homeName
  if not homeName or homeName == "" then
    return { success = false }
  end

  local existing = exports.oxmysql:query_async(
    "SELECT user_id FROM ds_homes_favorites WHERE user_id = ? AND home_name = ?",
    { user_id, homeName }
  )

  if existing and existing[1] then
    exports.oxmysql:query_async(
      "DELETE FROM ds_homes_favorites WHERE user_id = ? AND home_name = ?",
      { user_id, homeName }
    )
    return { success = true, isFavorite = false }
  else
    exports.oxmysql:query_async(
      "INSERT INTO ds_homes_favorites (user_id, home_name) VALUES (?, ?)",
      { user_id, homeName }
    )
    return { success = true, isFavorite = true }
  end
end)

lib.callback.register('homes:getUserFavorites', function(source)
  local user_id = Adapter:getUserId(source)
  if not user_id then
    return { favorites = {} }
  end

  local result = exports.oxmysql:query_async(
    "SELECT home_name FROM ds_homes_favorites WHERE user_id = ?",
    { user_id }
  )

  local favorites = {}
  if result then
    for _, row in ipairs(result) do
      table.insert(favorites, row.home_name)
    end
  end

  return { favorites = favorites }
end)
