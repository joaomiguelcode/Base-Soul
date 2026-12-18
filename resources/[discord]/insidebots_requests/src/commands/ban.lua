registerCommand("ban", function(args)
    local targetID = parseInt(args[1])
    if targetID <= 0 then
        return
    end

    local Identity = vRP.Identity(targetID)
    if not Identity then
        return
    end

    local targetSource = vRP.Source(targetID)
    local accountLicense = Identity["license"]
    if targetSource then
        local liveLicense = vRP.Identities(targetSource)
        if liveLicense then
            accountLicense = liveLicense
        end
    end

    local days = 0
    local motivoStartIdx = 3
    if args[2] then
        local num = tonumber(args[2])
        if num and num > 0 then
            days = math.floor(num)
        elseif num == nil then
            motivoStartIdx = 2
        end
    end

    local motivoParts = {}
    for i = motivoStartIdx, #args do
        motivoParts[#motivoParts + 1] = args[i]
    end
    local motivo = table.concat(motivoParts, " ")
    if motivo == "" then
        motivo = nil
    end


    vRP._BanTokens(accountLicense, 1, motivo, days, targetSource)
end)
