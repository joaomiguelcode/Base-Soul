local currentLocale = {}

local lang = CFG['preferences'] and CFG['preferences'].locale or 'pt'
local file = LoadResourceFile(GetCurrentResourceName(), ('locales/%s.json'):format(lang))
if not file then
    print(('[ds-homes] ^1Locale "%s" not found, falling back to "pt"^0'):format(lang))
    file = LoadResourceFile(GetCurrentResourceName(), 'locales/pt.json')
end
if file then
    currentLocale = json.decode(file)
end

function _G._L(key, ...)
    local str = currentLocale[key] or key
    if ... then
        return string.format(str, ...)
    end
    return str
end

function _G.GetLocaleData()
    return currentLocale
end
