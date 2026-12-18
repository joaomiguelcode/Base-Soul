registerCommand("unban", function(args)
    local banID = parseInt(args[1])
    local license = vRP.GetLicenseBanID(banID)
    if banID and license and banID > 0 then
        vRP._BanTokens(license, 0)
    end
end)