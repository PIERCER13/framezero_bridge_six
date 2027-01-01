--[[
    FRAMEZERO BRIDGE - CHAVES DE VEÍCULO (CLIENTE) / VEHICLE KEYS (CLIENT)

    [PT] Chaves guardadas enquanto o jogador está no servidor, e trancar ou destrancar o veículo. Com
         framezero_inventory ou asx-vehiclekeys, a chave de verdade é entregue pelo servidor.
    [EN] Keys kept while the player is on the server, and locking or unlocking the vehicle. With
         framezero_inventory or asx-vehiclekeys, the real key is given by the server.
]]
framezero.VehicleKeys = {}

local keys = {}

local function clean(plate) return framezero.Trim(plate):upper() end

function framezero.VehicleKeys.Give(plate)
    plate = clean(plate)
    if plate == "" then return false end
    keys[plate] = true
    return true
end

function framezero.VehicleKeys.Remove(plate)
    plate = clean(plate)
    if plate == "" then return false end
    keys[plate] = nil
    return true
end

function framezero.VehicleKeys.Has(plate) return keys[clean(plate)] == true end

function framezero.VehicleKeys.Lock(veh, locked)
    if not veh or not DoesEntityExist(veh) then return false end
    SetVehicleDoorsLocked(veh, locked and 2 or 1)
    return true
end

RegisterNetEvent("framezero_bridge:client:giveVehicleKeys", function(plate) framezero.VehicleKeys.Give(plate) end)
RegisterNetEvent("framezero_bridge:client:removeVehicleKeys", function(plate) framezero.VehicleKeys.Remove(plate) end)
