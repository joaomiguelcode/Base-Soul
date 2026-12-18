lib.callback.register('homes:getShopFurniture', function(source, page, limit, category, search)
  local user_id = Adapter:getUserId(source)

  if not user_id then return { items = {}, total = 0, pages = 0 } end

  page = page or 1
  limit = limit or 50
  local offset = (page - 1) * limit

  if not CFG['furniture'] then
    return { items = {}, total = 0, pages = 0 }
  end

  local allFurnitureIds = {}
  for _, item in ipairs(CFG['furniture']) do
    if not item.unlimited_stock then
      table.insert(allFurnitureIds, item.id)
    end
  end

  local stockMap = {}
  if #allFurnitureIds > 0 then
    local placeholders = table.concat(
      (function()
        local t = {}
        for i = 1, #allFurnitureIds do
          t[i] = "?"
        end
        return t
      end)(),
      ","
    )

    local stockData = exports.oxmysql:query_async(
      "SELECT furniture_id, current_stock FROM ds_homes_furniture_stock WHERE furniture_id IN (" .. placeholders .. ")",
      allFurnitureIds
    )

    if stockData then
      for _, stock in ipairs(stockData) do
        stockMap[stock.furniture_id] = stock.current_stock
      end
    end

    for _, id in ipairs(allFurnitureIds) do
      if not stockMap[id] then
        local item = nil
        for _, furniture in ipairs(CFG['furniture']) do
          if furniture.id == id then
            item = furniture
            break
          end
        end
        if item then
          local defaultStock = item.stock or 0
          exports.oxmysql:query_async(
            "INSERT INTO ds_homes_furniture_stock (furniture_id, current_stock) VALUES (?, ?)",
            { id, defaultStock }
          )
          stockMap[id] = defaultStock
        end
      end
    end
  end

  local filteredItems = {}
  for _, item in ipairs(CFG['furniture']) do
    local matchesCategory = not category or category == "" or item.category == category
    local matchesSearch = not search or search == "" or
      string.find(string.lower(item.name), string.lower(search)) or
      (item.description and string.find(string.lower(item.description), string.lower(search)))

    if matchesCategory and matchesSearch then
      table.insert(filteredItems, item)
    end
  end

  local total = #filteredItems
  local pages = math.ceil(total / limit)

  local paginatedItems = {}
  local startIdx = offset + 1
  local endIdx = math.min(offset + limit, total)

  for i = startIdx, endIdx do
    local item = filteredItems[i]
    local currentStock = item.stock or 0
    local unlimitedStock = item.unlimited_stock or false

    if not unlimitedStock and stockMap[item.id] then
      currentStock = stockMap[item.id]
    end

    table.insert(paginatedItems, {
      id = item.id,
      name = item.name,
      image = item.image,
      price = item.price,
      category = item.category,
      stock = currentStock,
      unlimited_stock = unlimitedStock
    })
  end

  DebugPrint(string.format("User_id %d acessou loja de móveis - Página %d/%d (%d itens)", user_id, page, pages, #paginatedItems), "info")

  return {
    items = paginatedItems,
    total = total,
    page = page,
    pages = pages,
    limit = limit
  }
end)
