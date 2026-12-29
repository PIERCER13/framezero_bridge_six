--[[
    FRAMEZERO BRIDGE - PLATAFORMA VI:MP (GTA VI · vimp.app / github.com/VI-MP/VI-MP)

    [PT] Adaptador nativo VI:MP para servidores sem framework externo. Usa license/vimp/uid,
         VimpAllowTeleport, ACE permissions, SQLite/KVP e notificacoes unificadas.
]]

local function getKvpKey(id, kind)
    return ("fz_vimp:%s:%s"):format(tostring(id), tostring(kind))
end

local function readMoney(id, acc)
    if type(GetResourceKvpInt) == "function" then
        return tonumber(GetResourceKvpInt(getKvpKey(id, "money_" .. tostring(acc or "cash")))) or 0
    end
    return 0
end

local function writeMoney(id, acc, val)
    if type(SetResourceKvpInt) == "function" then
        SetResourceKvpInt(getKvpKey(id, "money_" .. tostring(acc or "cash")), math.max(0, math.floor(tonumber(val) or 0)))
        return true
    end
    return false
end

framezero.RegisterAdapter("framework", "vimp", {
    priority = 115,

    detect = function()
        return framezero.GetPlatform and framezero.GetPlatform() == "vimp" and not framezero.IsStarted("zexframework")
    end,

    init = function()
        AddEventHandler("playerJoining", function() framezero.Internal.PlayerLoaded(tonumber(source)) end)
        AddEventHandler("playerDropped", function() framezero.Internal.PlayerUnloaded(tonumber(source)) end)
        return true
    end,

    getId = function(src)
        if type(GetPlayerIdentifierByType) == "function" then
            return GetPlayerIdentifierByType(src, "license")
                or GetPlayerIdentifierByType(src, "vimp")
                or GetPlayerIdentifierByType(src, "uid")
                or tostring(src)
        end
        return tostring(src)
    end,

    getSource = function(id)
        local want = tostring(id)
        for _, sid in ipairs(GetPlayers() or {}) do
            local s = tonumber(sid)
            if s and type(GetPlayerIdentifierByType) == "function" then
                if GetPlayerIdentifierByType(s, "license") == want
                    or GetPlayerIdentifierByType(s, "vimp") == want
                    or GetPlayerIdentifierByType(s, "uid") == want then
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
        local id = framezero.Adapters.framework.vimp.getId(src)
        return readMoney(id, acc)
    end,

    addMoney = function(src, amount, acc)
        local id = framezero.Adapters.framework.vimp.getId(src)
        return writeMoney(id, acc, readMoney(id, acc) + (tonumber(amount) or 0))
    end,

    removeMoney = function(src, amount, acc)
        local id = framezero.Adapters.framework.vimp.getId(src)
        local cur = readMoney(id, acc)
        local amt = tonumber(amount) or 0
        if cur < amt then return false end
        return writeMoney(id, acc, cur - amt)
    end,

    notify = function(src, kind, message, duration)
        TriggerClientEvent(framezero.Resource .. ":client:notify", src, kind, tostring(message or ""), tonumber(duration) or 4500)
    end,
})
