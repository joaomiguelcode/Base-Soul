local RESOURCE = "nation_barbershop"
local FILE = "client_config.lua"

local function ParseBarberShops(content)
    local list = {}
    for id, x, y, z in content:gmatch("%[%s*(%d+)%s*%]%s*=%s*%{[^}]*coords%s*=%s*vec3%(%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*%)") do
        list[#list + 1] = { id = tonumber(id) or 0, x = tonumber(x) or 0, y = tonumber(y) or 0, z = tonumber(z) or 0 }
    end
    table.sort(list, function(a, b) return (a.id or 0) < (b.id or 0) end)
    return list
end

local function AddBarberShop(content, id, x, y, z, perm)
    local permStr = perm and perm ~= "" and (", perm = '" .. perm:gsub("'", "\\'") .. "'") or ", perm = nil"
    local line = string.format("    [%d] = { coords = vec3(%.2f, %.2f, %.2f)%s },\n", id, x, y, z, permStr)
    local blockStart = content:find("barberShops%s*=%s*%{")
    if not blockStart then return nil end
    local openBrace = content:find("%{", blockStart)
    if not openBrace then return nil end
    local pos, depth = openBrace, 1
    while depth > 0 do
        local nextPos = content:find("[{}]", pos + 1)
        if not nextPos then break end
        if content:sub(nextPos, nextPos) == "{" then depth = depth + 1
        else depth = depth - 1
            if depth == 0 then
                return content:sub(1, nextPos - 1) .. line .. content:sub(nextPos)
            end
        end
        pos = nextPos
    end
    return nil
end

local function RemoveBarberShop(content, id)
    id = tonumber(id)
    if not id then return nil end
    local pattern = "[^\r\n]*%[%s*" .. id .. "%s*%][^\r\n]*\r?\n"
    local newContent = content:gsub(pattern, "", 1)
    if newContent == content then return nil end
    return newContent
end

exports("GetBarberShops", function()
    local content = LoadResourceFile(RESOURCE, FILE)
    if not content then return {} end
    return ParseBarberShops(content)
end)

exports("AddBarberShop", function(source, id, x, y, z, perm)
    local content = LoadResourceFile(RESOURCE, FILE)
    if not content then return false, "Arquivo não encontrado" end
    local newContent = AddBarberShop(content, id, x, y, z, perm)
    if not newContent then return false, "Erro ao gerar conteúdo" end
    local ok = SaveResourceFile(RESOURCE, FILE, newContent, -1)
    return ok > 0
end)

exports("RemoveBarberShop", function(source, id)
    local content = LoadResourceFile(RESOURCE, FILE)
    if not content then return false end
    local newContent = RemoveBarberShop(content, id)
    if not newContent then return false end
    local ok = SaveResourceFile(RESOURCE, FILE, newContent, -1)
    return ok > 0
end)
