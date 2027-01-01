--[[
    FRAMEZERO BRIDGE - PORTAS (SERVIDOR) / DOORLOCK (SERVER)

    [PT] Tranca e destranca portas pelo framezero_doors, framezero_doorlock ou asx-doorlock.
    [EN] Locks and unlocks doors through framezero_doors, framezero_doorlock or asx-doorlock.
]]
framezero.Doorlock = {}

local SYSTEMS = {
    { resource = "asx-doorlock", set = function(id, locked) return (framezero.Asx("asx-doorlock", "SetDoorLocked", tostring(id), locked)) end },
    { resource = "framezero_doors", set = function(id, locked) return (exports.framezero_doors:SetLocked(tonumber(id) or id, locked)) ~= false end },
    { resource = "framezero_doorlock", set = function(id, locked) return (exports.framezero_doorlock:SetDoorState(tonumber(id) or id, locked)) ~= false end },
}

local function active()
    local forced = framezero.GetProviderOverride("server", "doorlock") or Config.Doorlock or "auto"
    for _, system in ipairs(forced ~= "none" and SYSTEMS or {}) do
        if (forced == "auto" or forced == system.resource) and framezero.IsStarted(system.resource)
            and not framezero.IsProviderDisabled("server", "doorlock", system.resource) then return system end
    end
    return nil
end

function framezero.Doorlock.GetName()
    local system = active()
    return system and system.resource or "none"
end

function framezero.Doorlock.SetState(doorId, locked)
    local system = active()
    if not system then
        framezero.Log("warn", "Nenhum sistema de portas ligado para a porta '%s' / No door system running.", tostring(doorId))
        return false
    end
    return framezero.SafeCall(function() return system.set(doorId, locked == true or locked == 1) end, false) == true
end

-- Pedido vindo do cliente: é entrada do jogador. Só atende quem tem um dos empregos de
-- Config.DoorlockClientJobs (vazio = desligado), com limite de chamadas.
-- Request coming from the client: it is player input. It only serves those with one of the jobs in
-- Config.DoorlockClientJobs (empty = off), with a call limit.
RegisterNetEvent("framezero_bridge:server:setDoorState", function(doorId, locked)
    local src = source
    if type(doorId) ~= "string" and type(doorId) ~= "number" then return end
    if type(doorId) == "string" and #doorId > 64 then return end
    if not framezero.RateLimit.Allow(src, "setDoorState", 5, 5000) then return end

    local job = framezero.API.GetJob(src)
    for _, name in ipairs(Config.DoorlockClientJobs or {}) do
        if job and job.name == name then
            framezero.Doorlock.SetState(doorId, locked)
            return
        end
    end
    if #(Config.DoorlockClientJobs or {}) > 0 then
        framezero.Log("warn", "setDoorState negado para o jogador %s (emprego sem permissão).", src)
    end
end)
