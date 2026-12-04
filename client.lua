local circles = {}
local running = false
local function clear(c)
    for _, handle in ipairs(c.handles) do
        StopParticleFxLooped(handle, false)
        RemoveParticleFx(handle, false)
    end
    c.handles = {}
    c.rendered = false
end
local function remove(owner, token)
    local c = circles[owner]
    if c and (not token or c.token == token) then
        clear(c)
        circles[owner] = nil
    end
end
local function render(c)
    if not HasNamedPtfxAssetLoaded(Config.Asset) then
        RequestNamedPtfxAsset(Config.Asset)
        return
    end
    local count = math.min(Config.MaxParticles, math.max(8, math.ceil(2 * math.pi * c.radius / Config.Spacing)))
    for i = 0, count - 1 do
        local angle = i * 2 * math.pi / count
        local x, y = c.x + math.cos(angle)*c.radius, c.y + math.sin(angle)*c.radius
        local found, z = GetGroundZFor_3dCoord(x, y, c.z + 2.0, false)
        if not found then z = c.z - 1.0 end
        UseParticleFxAssetNextCall(Config.Asset)
        local handle = StartParticleFxLoopedAtCoord(Config.Effect, x, y, z + Config.GroundOffset, 0.0, 0.0, 0.0, Config.FlameScale, false, false, false, false)
        if handle ~= 0 then c.handles[#c.handles+1] = handle end
    end
    c.rendered = true
end
local function startWorker()
    if running then return end
    running = true
    CreateThread(function()
        local nextSync = GetGameTimer() + 2000
        while next(circles) do
            local now = GetGameTimer()
            local p = GetEntityCoords(PlayerPedId())
            for owner, c in pairs(circles) do
                if now >= c.deadline then
                    remove(owner, c.token)
                else
                    local near = #(p - vector3(c.x,c.y,c.z)) <= Config.DrawDistance + c.radius
                    if near and not c.rendered then render(c)
                    elseif not near and c.rendered then clear(c) end
                end
            end
            if now >= nextSync then
                TriggerServerEvent('hex-fcircle:sync')
                nextSync = now + 2000
            end
            Wait(250)
        end
        running = false
        RemoveNamedPtfxAsset(Config.Asset)
    end)
end
local function add(owner, entry, remaining)
    local old = circles[owner]
    if old and old.token == entry.token then return end
    remove(owner)
    entry.deadline = GetGameTimer() + remaining
    entry.handles = {}
    entry.rendered = false
    circles[owner] = entry
    startWorker()
end
RegisterNetEvent('hex-fcircle:add', add)
RegisterNetEvent('hex-fcircle:remove', remove)
RegisterNetEvent('hex-fcircle:snapshot', function(snapshot)
    local seen = {}
    for _, item in ipairs(snapshot) do
        seen[item.owner] = true
        add(item.owner, item.entry, item.remaining)
    end
    for owner in pairs(circles) do
        if not seen[owner] then remove(owner) end
    end
end)
CreateThread(function()
    Wait(1000)
    TriggerServerEvent('hex-fcircle:sync')
end)
AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for owner in pairs(circles) do remove(owner) end
    RemoveNamedPtfxAsset(Config.Asset)
end)
