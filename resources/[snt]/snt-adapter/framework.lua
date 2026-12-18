if IsDuplicityVersion() then

    ------------------------------------------------------------------------------------------------------------------------
    -- # FUNÇÕES FRAMEWORK SERVER
    ------------------------------------------------------------------------------------------------------------------------
    
    load(LoadResourceFile('vrp','lib/utils.lua'))()
    load(LoadResourceFile('vrp','config/Vehicle.lua'))()

    Tunnel = module('vrp','lib/Tunnel')
    Proxy = module('vrp','lib/Proxy')
    Tools = module('vrp','lib/Tools')

    vRP = Proxy.getInterface('vRP')
    vRPclient = Tunnel.getInterface('vRP')

    DB = {

        query = function(command,params)
            if params and type(params) == 'table' then
                command = command:format(table.unpack(params))
            end
            return exports['oxmysql']:query_async(command) or {}
        end,
    
        execute = function(command,params)
            if params and type(params) == 'table' then
                command = command:format(table.unpack(params))
            end
            return exports['oxmysql']:execute(command)
        end

    }

    CHARACTERS = {

        -- Função para pegar um identificador único de um personagem pela sua source
        getIdentifier = function(src)
            return vRP.Passport(src)
        end,
    
        -- Função para pegar a source de um personagem pelo seu identificador único
        getSource = function(characterId)
            return vRP.Source(characterId)
        end,

        -- Função para checar se um personagem está morto, pela sua source
        isDead = function(src)
            return (GetEntityHealth(GetPlayerPed(src)) <= 101)
        end,
        
        -- Função para pegar a identidade de um personagem
        getIdentity = function(characterId)

            local identity = vRP.Identity(characterId)

            if identity then
    
                return {
                    ['passport'] = characterId,
                    ['name'] = sanitizeName(identity.name..' '..identity.name2),
                    ['identity'] = identity.phone,
                    ['phone'] = identity.phone,
                    ['age'] = identity.age,
                }
    
            end

            return nil

        end,

        -- Função para checar se um personagem possuí determinada permissão
        hasPermission = function(characterId,permission)
            if not permission then
                return true
            end
            if type(permission) == 'table' then
                for _,perm in pairs(permission) do
                    if vRP.HasGroup(characterId,perm) then
                        return true
                    end
                end
                return false
            elseif type(permission) == 'string' then
                return vRP.HasGroup(characterId,permission)
            end
            return false
        end,

        -- Função para pegar uma tabela (formato: [ID] = src) com os personagens online que possuem determinada permissão
        getByPermission = function(permission)
            return vRP.NumPermission(permission)
        end,
        
    }

    ECONOMY = {

        -- Função para um personagem realizar um pagamento
        removeCurrency = function(characterId,amount,c_type)

            if not characterId or amount == nil then 
                return false 
            end

            amount = parseInt(amount) 
            if amount == 0 then 
                return true 
            end

            return vRP.PaymentFull(characterId,amount)
    
        end,

        -- Função para entregar um pagamento para um personagem
        giveCurrency = function(characterId,amount,c_type)

            amount = parseInt(amount)

            if characterId and amount > 0 then

                if not c_type then 
                    c_type = '' 
                end
                
                vRP.GiveBank(characterId,amount)

            end

        end,

    }


    HUD = {

        -- Função para solicitar uma requisição para o player
        requestResponse = function(src,action,infos)
            
            local title,ask = '?','?'
            if action == 'INSPECT_REQUEST' then
                title,ask = 'Revista','Solicitação para lhe revistar pendente, deseja aceitar?'
            elseif action == 'TRADE_REQUEST' then
                title,ask = 'Requisição','Solicitação de negociação pendente, deseje aceitar?'
            elseif action == 'INTERACTION_REQUEST' then
                title,ask = 'Requisição',infos.name..' deseja realizar a interação '..infos.id..' em conjunto. Você conscente?'
            elseif action == 'RESET_CHAR' then
                title,ask = 'Confirmação','Deseja enviar o personagem <b>#'..infos.id..' '..infos.name..'</b> para a criação de personagens?'
            elseif action == 'VEHICLE_SELL' then
                title,ask = 'Proposta de Venda','Deseja comprar um <b>'..infos.vehicle..'</b> por <b>R$ '..formatCurrency(infos.price)..'</b>?'
            elseif action == 'VEHICLE_INVOICE_REPLACE' then
                title,ask = 'Alerta','Este veículo já possuí um <b>pedido de tunagem</b> pendente. Ao acessar a mecânica ele será cancelado. Deseja prosseguir?'
            elseif action == 'VEHICLE_INVOICE_PAYMENT' then
                title,ask = 'Confirmação do Pedido','Deseja realizar o pagamento do pedido de tunagem do veículo <b>'..infos.vehicle..' ('..infos.plate..')</b> por <b>R$ '..formatCurrency(infos.value)..'</b>?'
            elseif action == 'ROUTE_GROUP_INVITE' then
                title,ask = 'Convite para Grupo','<b>'..infos.name..'</b> está lhe convidando para entrar em um grupo de rota (importação). Deseja aceitar?'
            elseif action == 'GAS_STATION_PURCHASE' then
                title,ask = 'Aquisição','Deseja realizar a compra do posto de gasolina \'<b>'..infos.name..'</b>\' por <b>R$ '..formatCurrency(infos.price)..'</b>?'
            end
            return vRP.Request(src,title,ask)

        end,

        -- Função para criar uma barra de progresso para o player
        createProgressBar = function(src,time,text)
            if not text then
                text = 'Progresso' 
            end
            TriggerClientEvent('Progress',src,time,text)
        end

    }

    local vehlist = {}
    for k,v in pairs(VehicleGlobal()) do
        vehlist[GetHashKey(k)] = {
            index = k,
            name = v.Name
        }
    end

    VEHICLES = {

        -- Função para pegar o index (modelo/nome de spawn) de um veículo pela sua hash (GetEntityModel)
        -- Necessário em: @snt-mechanic
        getIndex = function(model)
            if model then
                local info = vehlist[model]
                if info and info.index then
                    return info.index
                end
            end
            return '?'
        end,

        -- Função para pegar o nome 'bonitinho' de um veículo pela sua hash (GetEntityModel)
        -- Necessário em: @snt-fuelstations
        getName = function(model)
            if model then
                local info = vehlist[model]
                if info and info.name then
                    return info.name
                end
            end
            return '?'
        end,

        -- Função para salvar os as modificações (tunagens) de um veículo
        -- Necessário em: @snt-mechanics
        saveMods = function(plate,model,mods)
            exports.oxmysql:query_async('UPDATE `vehicles` SET `snt_mods` = ? WHERE `plate` = ?',{ json.encode(mods), plate })
        end,

    }


else

    ------------------------------------------------------------------------------------------------------------------------
    -- # FUNÇÕES FRAMEWORK CLIENT
    ------------------------------------------------------------------------------------------------------------------------

    CHARACTERS = {

        -- Função para checar se um personagem está morto
        isDead = function()
            return (GetEntityHealth(PlayerPedId()) <= 101)
        end,

        -- Desabilitar o controle de um jogador
        lockActions = function(bool)
            SetPlayerControl(PlayerId(),not bool)
            LocalPlayer.state.animBlocked = bool
            LocalPlayer.state.inventoryBlocked = bool
        end,

        -- Definir a vida máxima de um ped
        setPedMaxHealth = function(ped,value)
            SetEntityMaxHealth(ped,value)
        end,

        -- Setar a vida de um ped
        setPedHealth = function(ped,value)
            SetEntityHealth(ped,value)
        end,

        -- Setar o colete de um ped
        setPedArmour = function(ped,value)
            SetPedArmour(ped,value)
        end,

        -- Alterar o modelo (skin) de um ped
        setPlayerModel = function(player,model_hash)
            SetPlayerModel(player,model_hash)
        end

    }

    HUD = {

        -- Esconder/mostrar a hud para o player
        setActive = function(toggle)
            TriggerEvent('hud:Active',toggle)
        end,

        -- Função para criar uma barra de progresso para o player
        createProgressBar = function(time,text)
            if not text then 
                text = 'Progresso' 
            end
            TriggerEvent('Progress',time,text)
        end

    }


end