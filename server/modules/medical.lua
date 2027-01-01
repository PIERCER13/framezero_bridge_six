--[[
    FRAMEZERO BRIDGE - MÉDICO (SERVIDOR) / MEDICAL (SERVER)

    [PT] Levantar, curar e avisar quando alguém morre ou é levantado. Quem levanta é o framework (ou a
         plataforma, no AmericasM); a cura usa a função nativa do ZexM ou o cliente.
    [EN] Revive, heal and tell when someone dies or is revived. The framework does the revive (or the
         platform, on AmericasM); healing uses the ZexM native function or the client.
]]
framezero.Medical = {}

local deathHandlers, reviveHandlers = {}, {}

local function fire(list, ...)
    for _, handler in ipairs(list) do pcall(handler.cb, ...) end
end

local function add(list, cb)
    if type(cb) ~= "function" then return false end
    list[#list + 1] = { cb = cb, res = GetInvokingResource() }
    return true
end

function framezero.Medical.GetName()
    return framezero.IsStarted("framezero_death") and "framezero_death" or "framework"
end

function framezero.Medical.Revive(src)
    src = tonumber(src)
    if not src or not GetPlayerName(src) or framezero.API.Revive(src) == false then return false end
    fire(reviveHandlers, src)
    return true
end

function framezero.Medical.Heal(src, amount)
    src = tonumber(src)
    if not src or not GetPlayerName(src) then return false end
    amount = tonumber(amount) or 200
    framezero.Anticheat.Heal(src)
    if type(ZexM) == "table" and type(ZexM.AddPlayerHealth) == "function" and pcall(ZexM.AddPlayerHealth, src, amount) then
        return true
    end
    TriggerClientEvent("framezero_bridge:client:heal", src, amount)
    return true
end

function framezero.Medical.OnPlayerDeath(cb) return add(deathHandlers, cb) end
function framezero.Medical.OnPlayerRevive(cb) return add(reviveHandlers, cb) end

AddEventHandler("zex:playerDied", function(src, info)
    fire(deathHandlers, tonumber(src), info or {})
end)

-- Avisos do cliente (baseevents e bridge): são entrada do jogador, não use para dar recompensa.
-- Client notices (baseevents and bridge): they are player input, do not use them to give rewards.
RegisterNetEvent("baseevents:onPlayerDied", function(killerType, pos)
    fire(deathHandlers, source, { killerType = killerType, coords = pos })
end)

RegisterNetEvent("baseevents:onPlayerKilled", function(killerId, data)
    fire(deathHandlers, source, { killerId = killerId, data = data })
end)

RegisterNetEvent("framezero_bridge:server:playerRevived", function()
    fire(reviveHandlers, source)
end)

AddEventHandler("onResourceStop", function(res)
    for _, list in ipairs({ deathHandlers, reviveHandlers }) do
        for i = #list, 1, -1 do
            if list[i].res == res then table.remove(list, i) end
        end
    end
end)
