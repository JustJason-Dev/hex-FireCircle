local active = {}
local serial = 0
local lastCast = {}
local function remove(id)
    local old = active[id]
    if not old then return end
    active[id] = nil
    TriggerClientEvent('hex-fcircle:remove', -1, id, old.token)
end
for command, radius in pairs(Config.Sizes) do
    local r = radius
    RegisterCommand(command, function(source)
        if source == 0 then return end
        local ped = GetPlayerPed(source)
        if ped == 0 or not DoesEntityExist(ped) then return end
        local now = GetGameTimer()
        local cooldown = math.max(0, Config.Cooldown) * 1000
        local function notify(message)
            TriggerClientEvent('chat:addMessage', source, {args={'Fire Circle', message}})
        end
        if lastCast[source] and now - lastCast[source] < cooldown then
            notify(('Wait %d second(s) before casting again.'):format(math.ceil((cooldown - (now - lastCast[source])) / 1000)))
            return
        end
        local count, owned = 0, 0
        for id, entry in pairs(active) do
            if entry.expires <= now then
                remove(id)
            else
                count = count + 1
                if entry.owner == source then owned = owned + 1 end
            end
        end
        if owned >= Config.MaxCirclesPerPlayer then
            notify('You have reached your active circle limit. Wait for a circle to expire.')
            return
        end
        if count >= Config.MaxActiveCircles then
            notify('Too many active circles. Try again shortly.')
            return
        end
        local pos = GetEntityCoords(ped)
        serial = serial + 1
        local token = serial
        local duration = math.max(1, Config.Duration) * 1000
        local entry = {owner=source, token=token, x=pos.x, y=pos.y, z=pos.z, radius=r, bucket=GetPlayerRoutingBucket(source), expires=GetGameTimer()+duration}
        active[token] = entry
        lastCast[source] = now
        for _, player in ipairs(GetPlayers()) do
            local id = tonumber(player)
            if GetPlayerRoutingBucket(id) == entry.bucket then
                TriggerClientEvent('hex-fcircle:add', id, token, entry, duration)
            end
        end
        SetTimeout(duration, function()
            remove(token)
        end)
    end, false)
end
RegisterNetEvent('hex-fcircle:sync', function()
    local id = source
    local bucket = GetPlayerRoutingBucket(id)
    local snapshot = {}
    for owner, entry in pairs(active) do
        local remaining = entry.expires - GetGameTimer()
        if entry.bucket == bucket and remaining > 0 then
            snapshot[#snapshot+1] = {owner=owner, entry=entry, remaining=remaining}
        end
    end
    TriggerClientEvent('hex-fcircle:snapshot', id, snapshot)
end)
AddEventHandler('playerDropped', function()
    local player = source
    lastCast[player] = nil
    for id, entry in pairs(active) do
        if entry.owner == player then remove(id) end
    end
end)
