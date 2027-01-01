--[[
    FRAMEZERO BRIDGE - VEÍCULOS ASX (AMERICASM) / ASX VEHICLES (AMERICASM)

    [PT] Adaptador do asx-vehicles. A placa é sempre criada pelo ASX; a transferência de dono não existe
         nos exports dele, então TransferVehicleOwnership devolve false.
    [EN] Adapter for asx-vehicles. The plate is always created by ASX; its exports have no ownership
         transfer, so TransferVehicleOwnership returns false.
]]
local function veh(method, ...) return framezero.Asx("asx-vehicles", method, ...) end

local function owned(id)
    local ok, list = veh("GetOwned", tostring(id))
    return ok and type(list) == "table" and list or {}
end

framezero.RegisterAdapter("vehicles", "asx-vehicles", {
    priority = 118,

    detect = function() return framezero.IsStarted("asx-vehicles") end,
    init = function() return true end,

    -- O ASX só aceita CreateOwned de resources "asx-*": se ele recusar, devolve false.
    -- ASX only accepts CreateOwned from "asx-*" resources: if it refuses, this returns false.
    giveVehicle = function(id, model, _, opts)
        local garage = opts.garage or Config.VehicleDefaults.AsxGarage
        if not garage or garage == "" then return false end
        local ok, plate = veh("CreateOwned", tostring(id), model, garage, opts.job)
        return ok, ok and plate or nil
    end,

    hasVehicle = function(id, model)
        for _, v in ipairs(owned(id)) do
            if tostring(v.model):lower() == tostring(model):lower() then return true end
        end
        return false
    end,

    plateExists = function(plate)
        local ok, spawned = veh("GetSpawned", plate)
        return ok and spawned ~= nil
    end,

    getPlayerVehicles = function(_, id)
        local list = {}
        for _, v in ipairs(owned(id)) do
            list[#list + 1] = {
                plate = v.plate, model = v.model, label = v.label, garage = v.garage,
                stored = v.state == "stored", state = v.state,
            }
        end
        return list
    end,

    getVehicleOwner = function(plate)
        local ok, spawned = veh("GetSpawned", plate)
        return ok and type(spawned) == "table" and spawned.owner and tostring(spawned.owner) or nil
    end,

    transferVehicle = function() return false end,
})
