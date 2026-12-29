--[[
    FRAMEZERO BRIDGE - VEÍCULOS ZEXFRAMEWORK / FRAMEZERO_GARAGE (GTA VI / ZEXM)

    [PT] Adaptador nativo de veículos próprios (zex_vehicles via zexframework).
]]

local function zex()
    return exports.zexframework
end

local function safe(fn, fallback)
    local ok, res = pcall(fn)
    if ok and res ~= nil then return res end
    return fallback
end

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
        local ok, createdPlate = pcall(function()
            return zex():AddOwnedVehicle(src, tostring(model), plate, (opts and opts.props) or {}, opts and opts.network)
        end)
        if ok and createdPlate then
            return true, type(createdPlate) == "string" and createdPlate or plate
        end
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
        return safe(function() return zex():GetOwnedVehicles(src) end, {})
    end,

    transferVehicle = function(plate, _, toOwner, toSrc)
        local dst = tonumber(toSrc) or resolveSource(toOwner)
        if not dst then return false end
        return safe(function() return zex():TransferVehicle(tostring(plate), dst) == true end, false)
    end,
})
