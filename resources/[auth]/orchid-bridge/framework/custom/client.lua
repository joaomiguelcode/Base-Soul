if GetResourceState('orchid-core') ~= 'started' then
    Events = { playerLoaded = "", setJob = "" }
    return
end

Events = {
    playerLoaded = "orchid:playerLoaded", -- player loaded event
    setJob = "orchid:setJob" -- setJob event
}