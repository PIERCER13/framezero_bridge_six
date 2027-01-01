--[[
    FRAMEZERO BRIDGE - CHAVES DE VEÍCULO (SERVIDOR) / VEHICLE KEYS (SERVER)

    [PT] Entrega e retira chaves. No ZexM a chave é o item car_key do framezero_inventory; no ASX é o
         chaveiro do asx-vehiclekeys. Sem nenhum dos dois, a bridge guarda as chaves no cliente.
    [EN] Gives and takes keys. On ZexM the key is the framezero_inventory car_key item; on ASX it is the
         asx-vehiclekeys fob. Without either, the bridge keeps the keys on the client.
]]
framezero.VehicleKeys = {}

local function samePlate(a, b)
    return framezero.Trim(a):upper() == framezero.Trim(b):upper()
end

local function networkOf(plate)
    for _, veh in ipairs(GetAllVehicles() or {}) do
        if DoesEntityExist(veh) and samePlate(GetVehicleNumberPlateText(veh), plate) then
            return NetworkGetNetworkIdFromEntity(veh)
        end
    end
    return nil
end

function framezero.VehicleKeys.Give(src, plate)
    src = tonumber(src)
    plate = framezero.Trim(plate)
    if not src or not GetPlayerName(src) or plate == "" then return false end

    if framezero.IsStarted("asx-vehiclekeys") then
        return (framezero.Asx("asx-vehiclekeys", "IssueKeyFob", src, plate))
    end
    if framezero.IsStarted("framezero_inventory") then
        -- A chave é ligada ao veículo que está no mundo / The key is tied to the vehicle that is in the world
        local network = framezero.SafeCall(function() return networkOf(plate) end)
        if network and framezero.SafeCall(function()
            return exports.framezero_inventory:GiveVehicleKey(src, network) == true
        end, false) then return true end
    end
    TriggerClientEvent("framezero_bridge:client:giveVehicleKeys", src, plate)
    return true
end

function framezero.VehicleKeys.Remove(src, plate)
    src = tonumber(src)
    plate = framezero.Trim(plate)
    if not src or not GetPlayerName(src) or plate == "" then return false end
    TriggerClientEvent("framezero_bridge:client:removeVehicleKeys", src, plate)
    return true
end
