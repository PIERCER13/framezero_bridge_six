--[[
    FRAMEZERO BRIDGE - ASSISTIR JOGADOR (SERVIDOR) / SPECTATE PLAYER (SERVER)

    [PT] Envia a posição do alvo duas vezes por segundo, para a equipe acompanhar mesmo do outro lado de
         Leonida, e devolve a pessoa ao lugar de antes ao terminar. Só a equipe pode pedir.
    [EN] Sends the target's position twice per second, so staff can follow even across Leonida, and
         returns them to where they were at the end. Only staff can ask for it.
]]
framezero.Spectate = {}

local sessions = {} -- [admin] = { target, back = { x, y, z } }

local function coordsOf(src)
    local ped = GetPlayerPed(src)
    local c = ped and ped ~= 0 and DoesEntityExist(ped) and GetEntityCoords(ped) or nil
    if not c and framezero.IsStarted("zexframework") then
        c = framezero.SafeCall(function() return exports.zexframework:GetPlayerCoords(src) end)
    end
    return c and { x = c.x, y = c.y, z = c.z } or nil
end

-- Administradores e moderadores, como no framezero_admin / Administrators and moderators, as in framezero_admin
local function isStaff(src)
    if framezero.API.IsAdmin(src) then return true end
    for _, group in ipairs({ "mod", "staff" }) do
        if IsPlayerAceAllowed(src, "group." .. group) then return true end
        if framezero.IsStarted("zexframework") and framezero.SafeCall(function()
            return exports.zexframework:HasGroup(src, group) == true
        end, false) then return true end
    end
    return false
end

function framezero.Spectate.Start(admin, target)
    admin, target = tonumber(admin), tonumber(target)
    if not admin or not target or admin == target or not GetPlayerName(admin) or not GetPlayerName(target) then return false end
    if not isStaff(admin) then return false end

    local at = coordsOf(target)
    if not at then return false end
    -- Ao trocar de alvo, o lugar de volta continua sendo o primeiro / Switching targets keeps the first return place
    local previous = sessions[admin]
    sessions[admin] = { target = target, back = previous and previous.back or coordsOf(admin) }
    framezero.AllowTeleport(admin, at.x, at.y, at.z, 15000)
    TriggerClientEvent("framezero_bridge:spectate:start", admin, { target = target, name = GetPlayerName(target), coords = at })
    return true
end

function framezero.Spectate.Stop(admin)
    admin = tonumber(admin)
    local session = admin and sessions[admin]
    if not session then return false end
    sessions[admin] = nil
    local back = session.back
    if back then framezero.AllowTeleport(admin, back.x, back.y, back.z, 15000) end
    TriggerClientEvent("framezero_bridge:spectate:stop", admin, back)
    return true
end

-- Alvo 0 = parar / Target 0 = stop
RegisterNetEvent("framezero_bridge:spectate:request", function(target)
    local src = tonumber(source)
    target = tonumber(target) or 0
    if target == 0 then framezero.Spectate.Stop(src) else framezero.Spectate.Start(src, target) end
end)

CreateThread(function()
    while true do
        for admin, session in pairs(sessions) do
            local at = GetPlayerName(admin) and GetPlayerName(session.target) and coordsOf(session.target)
            if at then TriggerClientEvent("framezero_bridge:spectate:coords", admin, session.target, at) end
        end
        Wait(next(sessions) and 500 or 1500)
    end
end)

AddEventHandler("playerDropped", function()
    local src = tonumber(source)
    sessions[src] = nil
    local watching = {}
    for admin, session in pairs(sessions) do
        if session.target == src then watching[#watching + 1] = admin end
    end
    for _, admin in ipairs(watching) do framezero.Spectate.Stop(admin) end
end)

exports("StartSpectate", framezero.Spectate.Start)
exports("StopSpectate", framezero.Spectate.Stop)
