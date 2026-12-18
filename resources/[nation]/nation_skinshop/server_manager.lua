local RESOURCE = "nation_skinshop"
local FILE = "client_config.lua"

local function ParseSkinshopsSimple(content)
    local list = {}
    for id, x, y, z in content:gmatch("%[%s*(%d+)%s*%]%s*=%s*%{[^}]*coords%s*=%s*vec3%(%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*,%s*([%-%d%.]+)%s*%)") do
        list[#list + 1] = { id = tonumber(id), x = tonumber(x), y = tonumber(y), z = tonumber(z) }
    end
    table.sort(list, function(a, b) return (a.id or 0) < (b.id or 0) end)
    return list
end

local function AddSkinshop(content, id, x, y, z)
    local line = string.format("    [%d] = {\n        clothes = getClothes, permission = nil, coords = vec3(%.2f, %.2f, %.2f), blip = false\n    },\n", id, x, y, z)
    local blockStart = content:find("skinshops%s*=%s*%{")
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

local function RemoveSkinshop(content, id)
    local pattern = "%s*%[" .. id .. "%]%s*=%s*%{[^}]*%},?\n?"
    return content:gsub(pattern, "", 1)
end

exports("GetSkinshops", function()
    local content = LoadResourceFile(RESOURCE, FILE)
    if not content then return {} end
    return ParseSkinshopsSimple(content)
end)

exports("AddSkinshop", function(source, id, x, y, z)
    local content = LoadResourceFile(RESOURCE, FILE)
    if not content then return false, "Arquivo não encontrado" end
    local newContent = AddSkinshop(content, id, x, y, z)
    if not newContent then return false, "Erro ao gerar conteúdo" end
    local ok = SaveResourceFile(RESOURCE, FILE, newContent, -1)
    return ok > 0
end)

exports("RemoveSkinshop", function(source, id)
    local content = LoadResourceFile(RESOURCE, FILE)
    if not content then return false end
    local newContent = RemoveSkinshop(content, id)
    if not newContent then return false end
    local ok = SaveResourceFile(RESOURCE, FILE, newContent, -1)
    return ok > 0
end)
