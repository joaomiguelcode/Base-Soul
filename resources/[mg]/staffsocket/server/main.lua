local Proxy = module("vrp", "lib/Proxy")
local vRP = Proxy.getInterface("vRP")

local function sendJson(res, status, data)
  res.writeHead(status, { ['Content-Type'] = 'application/json' })
  res.send(json.encode(data))
end

local function isAuthorized(req)
  local auth = req.headers['authorization'] or req.headers['Authorization'] or ''
  return auth == ('Bearer ' .. Config.secret)
end


local actions = {}

actions['ping'] = function(data, res)
  sendJson(res, 200, { ok = true, message = 'pong' })
end

actions['get_player_groups'] = function(data, res)
  local passports = {}
  if type(data.passports) == 'table' then
    for _, v in ipairs(data.passports) do
      local n = tonumber(v)
      if n then table.insert(passports, n) end
    end
  elseif data.passport then
    local n = tonumber(data.passport)
    if n then table.insert(passports, n) end
  end

  if #passports == 0 then
    sendJson(res, 400, { ok = false, error = 'passports required' })
    return
  end

  local allGroups = vRP.Groups()
  local playerGroups = {}

  if allGroups then
    for groupName, _ in pairs(allGroups) do
      local members = vRP.DataGroups(groupName)
      if members then
        for _, passport in ipairs(passports) do
          local passportStr = tostring(passport)
          if members[passportStr] ~= nil then
            table.insert(playerGroups, {
              passport = passport,
              name     = groupName,
              level    = tostring(members[passportStr]),
            })
          end
        end
      end
    end
  end

  sendJson(res, 200, { ok = true, groups = playerGroups })
end

actions['add_group'] = function(data, res)
  local passport = tonumber(data.passport)
  local group    = data.group
  local level    = data.level

  if not passport or not group or not level then
    sendJson(res, 400, { ok = false, error = 'passport, group and level required' })
    return
  end

  vRP.SetPermission(passport, group, level)
  sendJson(res, 200, { ok = true })
end

actions['remove_group'] = function(data, res)
  local passport = tonumber(data.passport)
  local group    = data.group

  if not passport or not group then
    sendJson(res, 400, { ok = false, error = 'passport and group required' })
    return
  end

  vRP.RemovePermission(passport, group)
  sendJson(res, 200, { ok = true })
end

actions['remove_anticheat'] = function(data, res)
  local passport = tonumber(data.passport)
  if not passport then
    sendJson(res, 400, { ok = false, error = 'passport required' })
    return
  end

  sendJson(res, 200, { ok = true, message = 'not_implemented' })
end


SetHttpHandler(function(req, res)
  if not isAuthorized(req) then
    sendJson(res, 401, { ok = false, error = 'Unauthorized' })
    return
  end

  if req.method ~= 'POST' then
    sendJson(res, 405, { ok = false, error = 'Method not allowed' })
    return
  end

  req.setDataHandler(function(body)
    local ok, data = pcall(json.decode, body)

    if not ok or type(data) ~= 'table' then
      sendJson(res, 400, { ok = false, error = 'Invalid JSON body' })
      return
    end

    local action = data.action

    if not action or not actions[action] then
      sendJson(res, 404, { ok = false, error = 'Unknown action: ' .. tostring(action) })
      return
    end

    local handlerOk, handlerErr = pcall(actions[action], data, res)
    if not handlerOk then
      print(('[staffsocket] Erro no handler "%s": %s'):format(action, handlerErr))
      sendJson(res, 500, { ok = false, error = 'Internal server error' })
    end
  end)
end)

print('[staffsocket] HTTP handler registrado.')
