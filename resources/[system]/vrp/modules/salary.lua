---@diagnostic disable: undefined-global

local SalarySeconds = 1800 
local SalaryLoopDelay = 5000
local DebugSalary = false
DataSalary = {}

local function getSalaryAmount(Group, level)
    local permissionConfig = Groups[Group]
    if not permissionConfig or not permissionConfig["Salary"] then
        return false
    end

    return permissionConfig["Salary"][level]
end

local function receiveSalary(Passport, salaryData)
    local userSource = vRP.Source(Passport)
    local userIdentity = vRP.Identity(Passport)
    if not userSource and not userIdentity then
        return
    end

    vRP.GiveBank(Passport, salaryData.total)

    local identityName = "Passaporte"

    if userIdentity then
        identityName = (userIdentity.name or "Indefinido") .. " " .. (userIdentity.name2 or "Indefinido")
    end

    if userSource then
        TriggerClientEvent("Notify", userSource, "aviso", "Salário recebido:<br>" .. salaryData.groupsText .. "<br><br>Total depositado: <b>$" .. salaryData.total .. "</b>", 15000)
    end

    if userIdentity then
        local fields = {
            {
                name = "**IDENTIFICAÇÃO DO PLAYER:**",
                value = "```" .. identityName .. " [" .. Passport .. "]``` \n"
            },
            {
                name = "**GRUPOS E SALÁRIOS:**",
                value = "```" .. salaryData.discordGroupsText .. "``` \n"
            },
            {
                name = "**TOTAL RECEBIDO**",
                value = "```$" .. salaryData.total .. "```\n"
            },
            {
                name = "**BANCO**",
                value = "```$" .. vRP.GetBank(userSource) .. "```\n"
            },
        }

        exports["webhook"]:Send( "ADDSALARY", "ADDSALARY", fields)
    end

    if DebugSalary then
        print("Recebeu salario Player: " .. identityName .. " [" .. Passport .. "]")
        print(salaryData.discordGroupsText)
        print("Total: $" .. salaryData.total)
    end
end

local function ensureSalaryQueue(Passport)
    if not DataSalary[Passport] then
        DataSalary[Passport] = {
            nextPayment = os.time() + SalarySeconds,
            groups = {}
        }
    end

    return DataSalary[Passport]
end

local function clearSalaryQueueIfEmpty(Passport)
    local playerSalary = DataSalary[Passport]
    if not playerSalary then
        return
    end

    if not next(playerSalary.groups) then
        DataSalary[Passport] = nil
    end
end

local function collectPlayerSalary(Passport, playerSalary)
    local salaryData = { total = 0, groupsText = "", discordGroupsText = "" }

    for Group in pairs(playerSalary.groups) do

        local level = vRP.GetHierarchy(Passport, Group)
        if not level then
            playerSalary.groups[Group] = nil
            goto continue
        end

        local salaryAmount = getSalaryAmount(Group, level)
        if salaryAmount and salaryAmount > 0 and vRP.HasService(Passport, Group) and not vRP.HasAction(Passport) then
            salaryData.total = salaryData.total + salaryAmount

            local hierarchy = vRP.Hierarchy(Group) or ""
            if hierarchy and hierarchy[level] then
                hierarchy = hierarchy[level]
            else
                hierarchy = "Nível " .. level
            end

            local separator = salaryData.groupsText ~= "" and "<br>" or ""
            local discordSeparator = salaryData.discordGroupsText ~= "" and "\n" or ""

            salaryData.groupsText = salaryData.groupsText .. separator .. Group .. " [" .. hierarchy .. "]: <b>$" .. salaryAmount .. "</b>"
            salaryData.discordGroupsText = salaryData.discordGroupsText .. discordSeparator .. Group .. " [" .. hierarchy .. "]: $" .. salaryAmount
        end

        ::continue::
    end

    clearSalaryQueueIfEmpty(Passport)

    return salaryData
end

--- @param Passport string
--- @param Permission string
AddEventHandler("Salary:Add", function(Passport,Permission)
    local playerSalary = ensureSalaryQueue(Passport)
    playerSalary.groups[Permission] = true
end)
------------------------------------------------------------------------------------------------------
-- SALARY REMOVE - Remove user from the salary list
------------------------------------------------------------------------------------------------------
--- @param Passport string
--- @param Permission string
AddEventHandler("Salary:Remove", function(Passport,Permission)
    local playerSalary = DataSalary[Passport]
    if not playerSalary then
        return
    end

    if Permission then
        playerSalary.groups[Permission] = nil
    else
        playerSalary.groups = {}
    end

    clearSalaryQueueIfEmpty(Passport)
end)
------------------------------------------------------------------------------------------------------
-- THREADSTART - Start the salary thread
------------------------------------------------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(SalaryLoopDelay)

        local currentTime = os.time()

        for Passport, playerSalary in pairs(DataSalary) do
            if currentTime >= playerSalary.nextPayment then
                local salaryData = collectPlayerSalary(Passport, playerSalary)

                if DataSalary[Passport] then
                    DataSalary[Passport].nextPayment = currentTime + SalarySeconds
                end

                if salaryData.total > 0 then
                    local success, errorMessage = pcall(receiveSalary, Passport, salaryData)

                    if not success then
                        print("^1[Salary] Falha ao processar salario do passaporte " .. Passport .. ": " .. tostring(errorMessage) .. "^0")
                    end
                elseif DebugSalary then
                    print("^3[Salary] Nenhum salario elegivel para o passaporte " .. Passport .. " neste ciclo.^0")
                end
            end

            Wait(10)
        end
    end
end)

RegisterCommand("debugsalary", function(source)
    if source == 0 then
        DebugSalary = not DebugSalary
        print(DebugSalary and "Debug salary ativado" or "Debug salary desativado")
    end
end)