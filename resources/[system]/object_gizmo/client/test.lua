local model = `prop_mp_cone_02`
RegisterCommand('testGizmo', function()
    local offset = GetEntityCoords(cache.ped) + GetEntityForwardVector(cache.ped) * 3
    lib.requestModel(model)
    local obj = CreateObject(model, offset.x, offset.y, offset.z, false, false, false)
    local data = exports.object_gizmo:useGizmo(obj)

    lib.print.info(data)
end)

-- Teste do hallbuilder dentro do object_gizmo
RegisterCommand('testHallGizmo', function()
    local Ped = PlayerPedId()
    local model = `prop_mp_cone_02`
    local offset = GetEntityCoords(Ped) + GetEntityForwardVector(Ped) * 3
    
    lib.requestModel(model)
    local obj = CreateObject(model, offset.x, offset.y, offset.z, false, false, false)
    local data = exports.object_gizmo:useGizmo(obj)
    
    print("Hall Gizmo retornou:", json.encode(data))
    
    if DoesEntityExist(obj) then
        DeleteEntity(obj)
    end
end)
