-- ============================================================================
-- FRAMEZERO BRIDGE v2.1 — ADAPTADOR AMERICASM 6.4 ASX FRAMEWORK (asx-core)
-- Suporta retorno { ok, value, error } e retry automatico 1-tick em "busy"
-- ============================================================================
framezero = framezero or {}
framezero.Frameworks = framezero.Frameworks or {}

local function callAsx(fnName, ...)
    local args = { ... }
    for attempt = 1, 3 do
        local ok, res = pcall(function()
            return exports['asx-core'][fnName](exports['asx-core'], table.unpack(args))
        end)
        if not ok then return false, tostring(res) end
        if type(res) == 'table' and res.ok ~= nil then
            if res.ok then return true, res.value end
            if res.error == 'busy' and attempt < 3 then
                Wait(20)
            else
                return false, res.error
            end
        else
            return true, res
        end
    end
    return false, 'busy'
end

local asx = {
    name = 'asx-core',
    priority = 116,

    detect = function()
        return type(GetResourceState) == 'function' and GetResourceState('asx-core') == 'started'
    end,

    getPlayer = function(src)
        local ok, p = callAsx('GetPlayerData', src)
        return ok and p or nil
    end,

    getIdentifier = function(src)
        local p = asx.getPlayer(src)
        if p and p.citizenid then return tostring(p.citizenid) end
        if type(GetPlayerIdentifierByType) == 'function' then
            return GetPlayerIdentifierByType(src, 'cta') or GetPlayerIdentifierByType(src, 'asm') or ('asx:' .. tostring(src))
        end
        return 'asx:' .. tostring(src)
    end,

    getName = function(src)
        local p = asx.getPlayer(src)
        if p and p.name then return tostring(p.name) end
        return GetPlayerName(src) or ('ID ' .. tostring(src))
    end,

    getMoney = function(src, account)
        local p = asx.getPlayer(src)
        if p and type(p.accounts) == 'table' then
            local acc = (account == 'cash' or account == 'money') and 'cash' or 'bank'
            return tonumber(p.accounts[acc]) or 0
        end
        return 0
    end,

    addMoney = function(src, account, amount, reason)
        local acc = (account == 'cash' or account == 'money') and 'cash' or 'bank'
        local ok = callAsx('AddMoney', src, acc, math.floor(tonumber(amount) or 0), tostring(reason or 'Framezero'))
        return ok
    end,

    removeMoney = function(src, account, amount, reason)
        local acc = (account == 'cash' or account == 'money') and 'cash' or 'bank'
        local ok = callAsx('RemoveMoney', src, acc, math.floor(tonumber(amount) or 0), tostring(reason or 'Framezero'))
        return ok
    end,

    getJob = function(src)
        local p = asx.getPlayer(src)
        if p and type(p.job) == 'table' then
            return { name = p.job.name or 'unemployed', label = p.job.label or 'Desempregado', grade = tonumber(p.job.grade) or 0 }
        end
        return { name = 'unemployed', label = 'Desempregado', grade = 0 }
    end,

    notify = function(src, msg, kind, duration)
        if type(NotifyPlayer) == 'function' then
            pcall(NotifyPlayer, src, { title = 'FRAMEZERO', description = tostring(msg), type = kind or 'info', duration = (duration or 5) * 1000 })
        else
            TriggerClientEvent('framezero_core:notify', src, tostring(msg), kind or 'info')
        end
    end,
}

framezero.Frameworks['asx-core'] = asx
