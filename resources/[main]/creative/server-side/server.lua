local lifespan = {}
local AllowEntity = {}

-----------------------------------------------------------------------------------------------------------------------------------------
-- DELETE PROPS/VEHICLES
-----------------------------------------------------------------------------------------------------------------------------------------
local PROP_WHITELIST = {
     -- carinho de bebe
     [`carrinhodebebe_by_joao`] = true,
    -- Objetos do desmanche:
    [`imp_prop_impexp_car_door_01a`] = true,
    [`imp_prop_impexp_trunk_02a`] = true,
    [`imp_prop_impexp_trunk_01a`] = true,
    [`imp_prop_impexp_tyre_01a`] = true,
    [`v_ind_cf_shelf2`] = true,
    [`p_s_scuba_tank_s`] = true,
    [`p_parachute_s`] = true,
    [`p_parachute1_s`] = true,
    [`p_parachute1_sp_dec`] = true,
    [`p_parachute1_mp_dec`] = true,
    [`p_parachute1_sp_s`] = true,
    [`p_parachute1_mp_s`] = true,
    -- cs-hall:
    ['prop_speaker_07'] = true,
    ['prop_huge_display_01'] = true,
    ['ba_prop_battle_club_speaker_large'] = true,
    ['v_ilev_cin_screen'] = true,
    ['cs_prop_hall_spotlight'] = true,
    ['ba_prop_club_smoke_machine'] = true,
    ['prop_cs_pour_tube'] = true,
    ['xs_propintarena_speakers_01a'] = true,
    ['h4_prop_battle_club_screen'] = true,
    -- Outros objetos:
    [`totem`] = true,
    ['tiutoxico_piramide_cenario_1_2'] = true,
    ['tiutoxico_piramide_cenario_1_3'] = true,
    ['tiutoxico_piramide_plataforma_1'] = true,
    ['tiutoxico_piramide_letreiro_1'] = true,
    ['tiutoxico_piramide_letreiro_2'] = true,
    ['tiutoxico_piramide_letreiro_3'] = true,
    ['tiutoxico_piramide_letreiro_4'] = true,
    ['tiutoxico_piramide_letreiro_5'] = true,
    ['tiutoxico_piramide_cordas_2'] = true,
    ['tiutoxico_piramide_cordas'] = true,
    ['tiutoxico_piramide_cenario_3'] = true,
    ['tiutoxico_piramide_cenario_2'] = true,
    ['tiutoxico_lamp'] = true,
    ['tiutoxico_lamp_2'] = true,
    ['tiutoxico_lamp_3'] = true,
    ['tiutoxico_lamp_4'] = true,
    ['tiutoxico_piramide_elevador_1'] = true,
    ['tiutoxico_piramide_elevador_2'] = true,
    ['tiutoxico_piramide_elevador_3'] = true,
    ['tiutoxico_piramide_elevador_4'] = true,
    ['tiutoxico_piramide_elevador_5'] = true,
    ['vestido_hall'] = true,
    ['ovodespascoasoul_by_joao'] = true,
    -- Descrever objetos aqui ao inserir:
}


local function includeDnCollectionsModels()
    if GetResourceState('dn_collections') == 'missing' then
        return
    end

    local content = LoadResourceFile('dn_collections', 'shared/catalog.lua')
    if not content then
        return
    end

    local env = {}
    local chunk, err = load(content, '@dn_collections:shared/catalog.lua', 't', env)
    if not chunk then
        print('dn_collections: falha ao carregar catalog.lua: ' .. tostring(err))
        return
    end

    local ok, execErr = pcall(chunk)
    if not ok then
        print('dn_collections: falha ao executar catalog.lua: ' .. tostring(execErr))
        return
    end

    local catalog = env.CollectionsCatalog
    if type(catalog) ~= 'table' then
        return
    end

    for _, entry in pairs(catalog) do
        local modelName = entry and entry.prop and entry.prop.model
        if type(modelName) == 'string' and modelName ~= '' then
            AllowEntity[GetHashKey(modelName)] = true
        end
    end
end

Citizen.CreateThread(includeDnCollectionsModels)

for key, value in pairs(PROP_WHITELIST) do
    AllowEntity[GetHashKey(key)] = value
end

AddEventHandler("entityRemoved", function(id)
    lifespan[id] = nil
end)

AddEventHandler("entityCreated", function(id)
    if DoesEntityExist(id) then
        local typeid = GetEntityType(id)
        if typeid == 3 then 
            local model = GetEntityModel(id)

            if AllowEntity[model] then
                return
            end

            Wait(1000)

            if not DoesEntityExist(id) then
                return
            end

            if not Entity(id).state.lafy then
                lifespan[id] = os.time() + 300
            end
        end
    end
end)

CreateThread(function()
    while true do
        local now = os.time()

       for _, id in pairs(GetAllVehicles()) do
           local driver = DoesEntityExist(GetPedInVehicleSeat(id, -1))

           if driver or not lifespan[id] then
                lifespan[id] = now + (60 * 30) -- 30 minutos
           end
       end

       for id, time in pairs(lifespan) do
            if time < now then
                local success, err = pcall(DeleteSafeObject, id)
                if not success then
                    print("Error deleting object: " .. err)
                end
            end
        end

        Wait(30000)
    end
end)


CreateThread(function()
	while true do 
		local allObjects = GetAllObjects()

		if #allObjects >= 300 then
            print("Deletando objetos...")
			for _i,item in pairs(allObjects) do
                if not Entity(item).state.lafy then
    	            local success, err = pcall(DeleteSafeObject, item)
                    if success then
                        if lifespan[item] then
                            lifespan[item] = nil
                        end
                    else
                        print("Error deleting object: " .. err)
                    end
    	        end
    	    end
		end
		
		-- if (#GetAllPeds() - GetNumPlayerIndices()) >= 100 then
		-- 	for _,pedHandle in pairs(GetAllPeds()) do
    	--             local success, err = pcall(DeleteSafeObject, pedHandle)
        --             if not success then
        --                 print("Error deleting ped: " .. err)
        --             end
    	--     end
		-- end

		Wait(15000)
	end
end)

function DeleteSafeObject(object)
	if DoesEntityExist(object) then
		DeleteEntity(object)
	end
end

AddEventHandler("explosionEvent", function(sender, ev)
	CancelEvent()
end)

-- AddEventHandler("Connect", function(id, source)
-- 	SetPlayerCullingRadius(source, 230.0)
-- end)

-- RegisterCommand("cullingplayer", function(source)
--     if source ~= 0 then return end
    
--     for _, player in pairs(GetPlayers()) do
--         SetPlayerCullingRadius(player, 230.0)
--     end
--     print("Culling Atualizado")
-- end)

-- RegisterCommand("cullingvehicle", function(source)
--     if source ~= 0 then return end
    
--     for _, Vehicle in pairs(GetAllVehicles()) do
--         SetEntityDistanceCullingRadius(Vehicle, 700.0)
--     end
--     print("Culling Atualizado")
-- end)