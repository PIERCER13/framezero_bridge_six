-- ============================================================================
-- FRAMEZERO BRIDGE v2.1 — ADAPTADOR DE VEÍCULOS ASX (asx-vehicles)
-- ============================================================================
framezero = framezero or {}
framezero.Vehicles = framezero.Vehicles or {}

local asxVeh = {
    name = 'asx-vehicles',
    priority = 116,
    detect = function()
        return type(GetResourceState) == 'function' and GetResourceState('asx-vehicles') == 'started'
    end,
    getOwned = function(citizenid)
        local ok, list = pcall(function() return exports['asx-vehicles']:GetOwned(tostring(citizenid)) end)
        return ok and list or {}
    end,
    hasKey = function(citizenid, plate)
        local ok, yes = pcall(function() return exports['asx-vehicles']:HasKey(tostring(citizenid), tostring(plate)) end)
        return ok and yes == true
    end,
    registerVehicle = function(def)
        local ok, r = pcall(function() return exports['asx-vehicles']:RegisterVehicle(def) end)
        return ok and r or { ok = false }
    end,
}

framezero.Vehicles['asx-vehicles'] = asxVeh
