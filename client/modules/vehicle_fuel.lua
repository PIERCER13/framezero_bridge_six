--[[
    FRAMEZERO BRIDGE - COMBUSTÍVEL / FUEL

    [PT] Nível de combustível de 0 a 100. Lê do framezero_fuel (veículo em que você está), do asx-fuel ou
         do próprio veículo. Nos dois primeiros quem grava é o servidor: use as funções de servidor deles
         para abastecer de verdade.
    [EN] Fuel level from 0 to 100. Reads from framezero_fuel (the vehicle you are in), asx-fuel or the
         vehicle itself. On the first two the server does the saving: use their server functions to
         really refuel.
]]
framezero.Fuel = {}

local function active()
    local forced = framezero.GetProviderOverride("client", "fuel") or Config.Fuel or "auto"
    if forced == "none" or forced == "native" then return "native" end
    for _, name in ipairs({ "framezero_fuel", "asx-fuel" }) do
        if (forced == "auto" or forced == name) and framezero.IsStarted(name)
            and not framezero.IsProviderDisabled("client", "fuel", name) then return name end
    end
    return "native"
end

local function valid(veh) return veh and veh ~= 0 and DoesEntityExist(veh) end

function framezero.Fuel.GetName() return active() end

function framezero.Fuel.Get(veh)
    if not valid(veh) then return 0.0 end
    local name, level = active(), nil
    if name == "framezero_fuel" and veh == GetVehiclePedIsIn(PlayerPedId(), false) then
        level = framezero.SafeCall(function() return exports.framezero_fuel:GetFuel() end)
    elseif name == "asx-fuel" then
        level = framezero.SafeCall(function() return exports["asx-fuel"]:GetFuel(veh) end)
    end
    local state = Entity(veh).state
    return tonumber(level) or tonumber(state["framezero:fuel"]) or tonumber(state.fuel) or tonumber(GetVehicleFuelLevel(veh)) or 100.0
end

function framezero.Fuel.Set(veh, amount)
    if not valid(veh) then return false end
    local level = math.max(0.0, math.min(100.0, (tonumber(amount) or 100.0) + 0.0))
    SetVehicleFuelLevel(veh, level)
    if active() ~= "native" then return false end
    Entity(veh).state:set("framezero:fuel", level, true)
    return true
end
