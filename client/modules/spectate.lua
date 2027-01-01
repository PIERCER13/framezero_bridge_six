--[[
    FRAMEZERO BRIDGE - ASSISTIR JOGADOR (CLIENTE) / SPECTATE PLAYER (CLIENT)

    [PT] Deixa quem assiste invisível e parado, acompanha o alvo mesmo longe e, ao terminar, espera o
         chão carregar antes de soltar a pessoa. O servidor confere se ela é da equipe.
    [EN] Makes the watcher invisible and still, follows the target even far away and, at the end, waits
         for the ground to load before releasing them. The server checks that they are staff.
]]
framezero.Spectate = {}

local spectating = false
local targetId = nil
local savedPos = nil

local function setSpectatorInvisible(ped, on)
    pcall(SetEntityVisible, ped, not on, false)
    pcall(SetEntityInvincible, ped, on)
    pcall(FreezeEntityPosition, ped, on)
    pcall(SetEntityCollision, ped, not on, not on)
end

RegisterNetEvent("framezero_bridge:spectate:start", function(data)
    if type(data) ~= "table" or not data.coords then return end
    local ped = PlayerPedId()
    if not spectating then
        local c = GetEntityCoords(ped)
        savedPos = { x = c.x, y = c.y, z = c.z }
    end
    spectating = true
    targetId = tonumber(data.target)
    setSpectatorInvisible(ped, true)
    pcall(SetEntityCoordsNoOffset, ped, data.coords.x + 0.0, data.coords.y + 0.0, (data.coords.z + 25.0), false, false, false)

    CreateThread(function()
        local deadline = GetGameTimer() + 4000
        while spectating and GetGameTimer() < deadline do
            local tPlayer = GetPlayerFromServerId(targetId)
            if tPlayer and tPlayer ~= -1 then
                local tPed = GetPlayerPed(tPlayer)
                if tPed and tPed ~= 0 and DoesEntityExist(tPed) then
                    pcall(NetworkSetInSpectatorMode, true, tPed)
                    break
                end
            end
            Wait(150)
        end
    end)
end)

RegisterNetEvent("framezero_bridge:spectate:coords", function(tid, tc)
    if not spectating or tonumber(tid) ~= targetId or type(tc) ~= "table" then return end
    local ped = PlayerPedId()
    local tPlayer = GetPlayerFromServerId(targetId)
    local tPed = (tPlayer and tPlayer ~= -1) and GetPlayerPed(tPlayer) or 0
    if not tPed or tPed == 0 or not DoesEntityExist(tPed) then
        pcall(SetEntityCoordsNoOffset, ped, tc.x + 0.0, tc.y + 0.0, tc.z + 25.0, false, false, false)
    else
        pcall(NetworkSetInSpectatorMode, true, tPed)
    end
end)

RegisterNetEvent("framezero_bridge:spectate:stop", function(back)
    if not spectating then return end
    spectating = false
    targetId = nil
    local ped = PlayerPedId()
    pcall(NetworkSetInSpectatorMode, false, ped)
    local dst = back or savedPos
    savedPos = nil
    if dst then
        pcall(SetEntityCoordsNoOffset, ped, dst.x + 0.0, dst.y + 0.0, dst.z + 0.5, false, false, false)
        pcall(RequestCollisionAtCoord, dst.x + 0.0, dst.y + 0.0, dst.z + 0.5)
        local deadline = GetGameTimer() + 2500
        while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < deadline do
            Wait(50)
        end
    end
    setSpectatorInvisible(ped, false)
end)

function framezero.Spectate.Start(tid)
    TriggerServerEvent("framezero_bridge:spectate:request", tonumber(tid))
end

function framezero.Spectate.Stop()
    TriggerServerEvent("framezero_bridge:spectate:request", 0)
end

function framezero.Spectate.IsActive()
    return spectating == true
end

exports("StartSpectate", framezero.Spectate.Start)
exports("StopSpectate", framezero.Spectate.Stop)
exports("IsSpectating", framezero.Spectate.IsActive)
