--[[
    FRAMEZERO BRIDGE - PLATAFORMA AMERICASM / AMERICASM PLATFORM

    [PT] Usado no AmericasM quando não há framework. Identifica por cta/asm, usa as permissões ACE,
         o aviso nativo NotifyPlayer e guarda o dinheiro no KVP do servidor.
    [EN] Used on AmericasM when there is no framework. Identifies by cta/asm, uses ACE permissions,
         the native NotifyPlayer and keeps the money in the server KVP.
]]
local function kvpKey(id, kind)
    return ("fz_am:%s:%s"):format(tostring(id), tostring(kind))
end

local function readMoney(id, acc)
    if type(GetResourceKvpInt) == "function" then
        return tonumber(GetResourceKvpInt(kvpKey(id, "money_" .. tostring(acc or "cash")))) or 0
    end
    return 0
end

local function writeMoney(id, acc, val)
    if type(SetResourceKvpInt) == "function" then
        SetResourceKvpInt(kvpKey(id, "money_" .. tostring(acc or "cash")), math.max(0, math.floor(tonumber(val) or 0)))
        return true
    end
    return false
end

framezero.RegisterAdapter("framework", "americasm", {
    priority = 114,

    detect = function()
        return framezero.GetPlatform and framezero.GetPlatform() == "americasm" and not framezero.IsStarted("zexframework")
    end,

    init = function()
        AddEventHandler("playerJoining", function() framezero.Internal.PlayerLoaded(tonumber(source)) end)
        AddEventHandler("playerDropped", function() framezero.Internal.PlayerUnloaded(tonumber(source)) end)
        return true
    end,

    getId = function(src)
        if type(GetPlayerIdentifierByType) == "function" then
            return GetPlayerIdentifierByType(src, "cta")
                or GetPlayerIdentifierByType(src, "asm")
                or GetPlayerIdentifierByType(src, "license")
                or tostring(src)
        end
        return tostring(src)
    end,

    getSource = function(id)
        local want = tostring(id)
        for _, sid in ipairs(GetPlayers() or {}) do
            local s = tonumber(sid)
            if s and type(GetPlayerIdentifierByType) == "function" then
                if GetPlayerIdentifierByType(s, "cta") == want
                    or GetPlayerIdentifierByType(s, "asm") == want
                    or GetPlayerIdentifierByType(s, "license") == want then
                    return s
                end
            end
        end
        return nil
    end,

    getPlayers = function()
        local list = {}
        for _, src in ipairs(GetPlayers() or {}) do list[#list + 1] = tonumber(src) end
        return list
    end,

    getName = function(src)
        return GetPlayerName(src)
    end,

    hasPermission = function(src, permission)
        return IsPlayerAceAllowed(src, permission) or IsPlayerAceAllowed(src, "group.admin") or IsPlayerAceAllowed(src, "group.owner")
    end,

    getMoney = function(src, acc)
        local id = framezero.Adapters.framework.americasm.getId(src)
        return readMoney(id, acc)
    end,

    addMoney = function(src, amount, acc)
        local id = framezero.Adapters.framework.americasm.getId(src)
        return writeMoney(id, acc, readMoney(id, acc) + (tonumber(amount) or 0))
    end,

    removeMoney = function(src, amount, acc)
        local id = framezero.Adapters.framework.americasm.getId(src)
        local cur = readMoney(id, acc)
        local amt = tonumber(amount) or 0
        if cur < amt then return false end
        return writeMoney(id, acc, cur - amt)
    end,

    revive = function(src, health)
        return type(RevivePlayer) == "function" and RevivePlayer(src, (tonumber(health) or 200) + 0.0) == true
    end,

    notify = function(src, kind, message, duration)
        if type(NotifyPlayer) == "function" then
            pcall(NotifyPlayer, tonumber(src), {
                title = "Framezero",
                description = tostring(message or ""),
                type = framezero.NotifyType(kind),
                duration = math.max(1000, math.min(30000, tonumber(duration) or 5000)),
            })
            return
        end
        TriggerClientEvent(framezero.Resource .. ":client:notify", src, kind, tostring(message or ""), tonumber(duration) or 4500)
    end,
})
