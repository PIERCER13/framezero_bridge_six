--[[
    FRAMEZERO BRIDGE - VEÍCULOS ZEXFRAMEWORK (ZEXM) / ZEXFRAMEWORK VEHICLES (ZEXM)

    [PT] Adaptador dos veículos com dono do zexframework (tabela zex_vehicles).
    [EN] Adapter for the zexframework owned vehicles (zex_vehicles table).
]]
local function zex()
    return exports.zexframework
end

local safe = framezero.SafeCall

local function resolveSource(idOrSrc)
    local s = tonumber(idOrSrc)
    if s and GetPlayerName(s) then return s end
    return framezero.API and framezero.API.GetSource(idOrSrc) or nil
end

framezero.RegisterAdapter("vehicles", "zex_vehicles", {
    priority = 120,

    detect = function()
        return framezero.IsStarted("zexframework")
    end,

    init = function()
        return true
    end,

    giveVehicle = function(id, model, plate, opts)
        local src = resolveSource(id)
        if not src then return false end
        -- AddOwnedVehicle responde "true, placa" ou "false, motivo" / answers "true, plate" or "false, reason"
        local called, ok, created = pcall(function()
            return zex():AddOwnedVehicle(src, tostring(model), plate, (opts and opts.props) or {}, opts and opts.network)
        end)
        if called and ok == true then return true, created or plate end
        return false
    end,

    hasVehicle = function(id, model)
        local src = resolveSource(id)
        if not src then return false end
        local list = safe(function() return zex():GetOwnedVehicles(src) end, {})
        local want = tostring(model or ""):lower()
        for _, v in ipairs(list or {}) do
            if tostring(v.model or ""):lower() == want then return true end
        end
        return false
    end,

    plateExists = function(plate)
        local owner = safe(function() return zex():GetVehicleOwner(tostring(plate or "")) end)
        return owner ~= nil
    end,

    getVehicleOwner = function(plate)
        local charId = safe(function() return zex():GetVehicleOwner(tostring(plate or "")) end)
        return charId and tostring(charId) or nil
    end,

    getPlayerVehicles = function(target)
        local src = resolveSource(target)
        if not src then return {} end
        local list = safe(function() return zex():GetOwnedVehicles(src) end, {})
        for _, v in ipairs(list) do v.label = v.label or v.model end
        return list
    end,

    transferVehicle = function(plate, _, toOwner, toSrc)
        local dst = tonumber(toSrc) or resolveSource(toOwner)
        if not dst then return false end
        return safe(function() return zex():TransferVehicle(tostring(plate), dst) == true end, false)
    end,
})
