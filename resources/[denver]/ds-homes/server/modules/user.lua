lib.callback.register('homes:getUserProfile', function(source)
    local user_id = Adapter:getUserId(source)

    if not user_id then
        return {
            id = 0,
            name = _L('unknown'),
            avatar = "",
            properties = {}
        }
    end

    local identity = Adapter:getUserIdentity(user_id)
    local userName = identity and (identity.name .. " " .. identity.surname) or _L('player_fallback')

    local userHomes = exports.oxmysql:query_async(
        "SELECT user_id, name, building_name, apartment_number, iptu, residents, has_garage, interior FROM ds_homes WHERE user_id = ?",
        {
            user_id
        })

    local properties = {}

    if userHomes then
        for _, home in ipairs(userHomes) do
            local homeConfig = nil
            local searchName = home.building_name or home.name

            for _, configHome in ipairs(CFG['homes']) do
                if configHome.name == searchName then
                    homeConfig = configHome
                    break
                end
            end

            if homeConfig then
                local currentInterior = home.interior or homeConfig.interior
                local interiorConfig = CFG['interiors'][currentInterior]

                local purchaseDate = _L('unknown_date')
                local iptuExpiration = nil
                local needsIptu = homeConfig.needsIptu or homeConfig.needsTax or false
                local iptuValue = 0
                if needsIptu then
                    local iptuPercentage = CFG['preferences'] and CFG['preferences'].iptuPercentage or 0.15
                    iptuValue = math.floor(homeConfig.price * iptuPercentage)
                end

                if needsIptu and home.iptu then
                    local purchaseTimestamp = home.iptu - (15 * 24 * 60 * 60)
                    purchaseDate = os.date("%d %b %Y", purchaseTimestamp)
                    iptuExpiration = home.iptu
                end

                table.insert(properties, {
                    id = #properties + 1,
                    slogan = homeConfig.slogan,
                    name = home.name,
                    price = homeConfig.price,
                    bedrooms = interiorConfig and interiorConfig.bedrooms or 0,
                    bathrooms = interiorConfig and interiorConfig.bathrooms or 0,
                    storage = interiorConfig and interiorConfig.storage or 0,
                    image = homeConfig.image,
                    purchaseDate = purchaseDate,
                    iptuValue = iptuValue,
                    iptuExpiration = iptuExpiration,
                    needsIptu = needsIptu,
                    isOwner = true,
                    ownerId = home.user_id,
                    type = homeConfig.type or 'house',
                    intercomNumber = home.apartment_number,
                    hasGarage = home.has_garage or false,
                    garageEnabled = CFG['preferences'].garageEnabled ~= false,
                    garagePrice = homeConfig.garagePrice or 50000,
                    currentInterior = currentInterior
                })
            end
        end
    end

    local allHomes = exports.oxmysql:query_async(
        "SELECT user_id, name, building_name, apartment_number, iptu, residents, has_garage, interior FROM ds_homes")

    if allHomes then
        for _, home in ipairs(allHomes) do
            if home.user_id ~= user_id and home.residents and home.residents ~= "" then
                local residents = normalizeResidents(json.decode(home.residents) or {})
                local _, foundResident = findResident(residents, user_id)

                if foundResident then
                    local homeConfig = nil
                    local searchName = home.building_name or home.name

                    for _, configHome in ipairs(CFG['homes']) do
                        if configHome.name == searchName then
                            homeConfig = configHome
                            break
                        end
                    end

                    if homeConfig then
                        local currentInterior = home.interior or homeConfig.interior
                        local interiorConfig = CFG['interiors'][currentInterior]

                        local purchaseDate = _L('resident_label')
                        local iptuExpiration = nil
                        local needsIptu = homeConfig.needsIptu or homeConfig.needsTax or false
                        local iptuValue = 0
                        if needsIptu then
                            local iptuPercentage = CFG['preferences'] and CFG['preferences'].iptuPercentage or 0.15
                            iptuValue = math.floor(homeConfig.price * iptuPercentage)
                        end

                        if needsIptu and home.iptu then
                            iptuExpiration = home.iptu
                        end

                        table.insert(properties, {
                            id = #properties + 1,
                            slogan = homeConfig.slogan,
                            name = home.name,
                            price = homeConfig.price,
                            bedrooms = interiorConfig and interiorConfig.bedrooms or 0,
                            bathrooms = interiorConfig and interiorConfig.bathrooms or 0,
                            storage = interiorConfig and interiorConfig.storage or 0,
                            image = homeConfig.image,
                            purchaseDate = purchaseDate,
                            iptuValue = iptuValue,
                            iptuExpiration = iptuExpiration,
                            needsIptu = needsIptu,
                            isOwner = false,
                            ownerId = home.user_id,
                            type = homeConfig.type or 'house',
                            intercomNumber = home.apartment_number,
                            hasGarage = home.has_garage or false,
                            garageEnabled = CFG['preferences'].garageEnabled ~= false,
                            garagePrice = homeConfig.garagePrice or 50000,
                            currentInterior = currentInterior
                        })
                    end
                end
            end
        end
    end

    local salesBalance = exports.oxmysql:query_async(
        "SELECT balance FROM ds_homes_sales_balance WHERE user_id = ?",
        {
            user_id
        })

    local balance = 0
    if salesBalance and salesBalance[1] then
        balance = salesBalance[1].balance or 0
    end

    DebugPrint(string.format("User_id %d acessou perfil com %d propriedade(s)", user_id, #properties), "info")

    return {
        id = user_id,
        name = userName,
        avatar = "https://r2.fivemanage.com/zuNP8M3OTJiHHAE1o628U/9d164e4e074d11ce4de0a508914537a8.jpg",
        properties = properties,
        salesBalance = balance
    }
end)
