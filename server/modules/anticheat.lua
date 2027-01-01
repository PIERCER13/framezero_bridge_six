--[[
    FRAMEZERO BRIDGE - ANTICHEAT (SERVIDOR) / ANTICHEAT (SERVER)

    [PT] Avisa o framezero_shield que uma ação foi o servidor que fez (teleporte, modelo, arma, cura,
         criação de veículo), para o jogador não ser marcado. Sem ele, nada muda.
    [EN] Tells framezero_shield that an action was made by the server (teleport, model, weapon, heal,
         vehicle spawn), so the player is not flagged. Without it, nothing changes.
]]
local AC = {}
framezero.Anticheat = AC

local SHIELD = "framezero_shield"

local function enabled()
    local wanted = tostring(Config.Anticheat or "auto"):lower()
    return wanted ~= "none" and framezero.IsStarted(SHIELD)
end

-- Libera uma ação por alguns segundos / Allows an action for a few seconds
local function allow(src, key, seconds)
    src = tonumber(src)
    if not src or not enabled() then return false end
    return framezero.SafeCall(function() return exports[SHIELD]:AllowTemporary(src, seconds or 5, key) end, false) == true
end

function AC.GetName() return enabled() and SHIELD or nil end
function AC.Teleport(src) return allow(src, "move") end
function AC.PedModel(src) return allow(src, "model") end
function AC.Weapon(src) return allow(src, "weapon") end
function AC.Heal(src) return allow(src, "health") end

-- entity: o veículo ou objeto criado. Libera para o dono dele na rede.
-- entity: the created vehicle or object. Allowed for its network owner.
function AC.Entity(entity)
    if not entity or entity == 0 or not enabled() then return false end
    local owner = framezero.SafeCall(function() return NetworkGetEntityOwner(entity) end)
    return allow(owner, "entity")
end

function AC.HasBypass(src)
    if not enabled() then return false end
    return framezero.SafeCall(function() return exports[SHIELD]:IsWhitelisted(tonumber(src)) end, false) == true
end

-- O banimento é do zexframework; sem ele, o jogador só é desconectado
-- The ban belongs to zexframework; without it, the player is only disconnected
-- duration em segundos, 0 = permanente / duration in seconds, 0 = permanent
function AC.Ban(src, reason, _, duration)
    src = tonumber(src)
    if not src or not GetPlayerName(src) then return false end
    if framezero.IsStarted("zexframework") then
        local minutes = math.ceil((tonumber(duration) or 0) / 60)
        local length = minutes > 0 and (minutes .. "m") or "perm"
        return framezero.SafeCall(function()
            return (exports.zexframework:Ban(src, length, tostring(reason or "Framezero")))
        end, false) == true
    end
    return AC.Kick(src, reason)
end

function AC.Kick(src, reason)
    if not tonumber(src) or not GetPlayerName(tonumber(src)) then return false end
    DropPlayer(tostring(src), tostring(reason or "Desconectado / Disconnected"))
    return true
end

-- Mantidos para scripts antigos: no GTA 6 não há token nem evento a registrar
-- Kept for old scripts: on GTA 6 there is no token or event to register
function AC.VerifyToken() return true end
function AC.RegisterSafeEvent() return true end
