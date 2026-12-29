--[[
    FRAMEZERO BRIDGE - PERSISTÊNCIA AUTOMÁTICA DO JOGADOR (CLIENT)
    Envia snapshot de posição/vida/modelo a cada 30s para a bridge salvar por license.
]]
framezero = framezero or {}
framezero.Persist = framezero.Persist or {}

local lastSavedState = nil

RegisterNetEvent("framezero_bridge:persist:loaded", function(st)
    if type(st) == "table" then lastSavedState = st end
end)

CreateThread(function()
    Wait(4000)
    TriggerServerEvent("framezero_bridge:persist:request")
    while true do
        Wait(30000)
        local ped = PlayerPedId()
        if ped and ped ~= 0 and DoesEntityExist(ped) then
            local c = GetEntityCoords(ped)
            if c and (math.abs(c.x) > 1.0 or math.abs(c.y) > 1.0) then
                TriggerServerEvent("framezero_bridge:persist:save", {
                    x = c.x, y = c.y, z = c.z,
                    heading = GetEntityHeading(ped) or 0.0,
                    health = GetEntityHealth(ped) or 200,
                    armor = GetPedArmour and GetPedArmour(ped) or 0,
                    model = GetEntityModel(ped) or 0,
                })
            end
        end
    end
end)

exports("GetCachedLastPosition", function() return lastSavedState or framezero.OfficialSpawn end)
