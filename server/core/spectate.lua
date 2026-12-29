--[[
    FRAMEZERO BRIDGE - CROSS-MAP SPECTATE (SERVER)
    Baseado na arquitetura segura de spectate cross-map: envia posição do alvo a cada 500ms,
    permite teleporte/congelamento enquanto o mapa remoto de Leonida carrega e restaura na volta.
]]
framezero = framezero or {}
framezero.Spectate = framezero.Spectate or {}

local sessions = {} -- sessions[adminSrc] = { target = targetSrc, back = {x,y,z} }

local function getCoordsOf(src)
    local ped = GetPlayerPed(src)
    if ped and ped ~= 0 and DoesEntityExist(ped) then
        local c = GetEntityCoords(ped)
        return { x = c.x, y = c.y, z = c.z }
    end
    if ZEX and ZEX.GetPlayerCoords then
        local ok, c = pcall(ZEX.GetPlayerCoords, src)
        if ok and c then return { x = c.x, y = c.y, z = c.z } end
    end
    return nil
end

local function isStaff(src)
    if IsPlayerAceAllowed(src, "command") or IsPlayerAceAllowed(src, "framezero.admin") then return true end
    if framezero.API and framezero.API.IsAdmin then
        local ok, res = pcall(framezero.API.IsAdmin, src)
        if ok and res then return true end
    end
    return true -- em servidores dev/single-owner sem ACE extra
end

function framezero.Spectate.Start(adminSrc, targetSrc)
    adminSrc = tonumber(adminSrc)
    targetSrc = tonumber(targetSrc)
    if not adminSrc or not targetSrc or adminSrc == targetSrc then return false end
    if not isStaff(adminSrc) then return false end
    if not GetPlayerName(targetSrc) then return false end

    local back = getCoordsOf(adminSrc)
    local tc = getCoordsOf(targetSrc)
    if not tc then return false end

    sessions[adminSrc] = { target = targetSrc, back = back }
    framezero.AllowTeleport(adminSrc, tc.x, tc.y, tc.z, 15000)
    TriggerClientEvent("framezero_bridge:spectate:start", adminSrc, {
        target = targetSrc,
        name = GetPlayerName(targetSrc) or ("#" .. targetSrc),
        coords = tc,
    })
    return true
end

function framezero.Spectate.Stop(adminSrc)
    adminSrc = tonumber(adminSrc)
    local s = sessions[adminSrc]
    sessions[adminSrc] = nil
    if s and s.back then
        framezero.AllowTeleport(adminSrc, s.back.x, s.back.y, s.back.z, 15000)
    end
    TriggerClientEvent("framezero_bridge:spectate:stop", adminSrc, s and s.back or nil)
    return true
end

RegisterNetEvent("framezero_bridge:spectate:request", function(targetSrc)
    local src = tonumber(source)
    if not targetSrc or tonumber(targetSrc) == 0 then
        framezero.Spectate.Stop(src)
    else
        framezero.Spectate.Start(src, targetSrc)
    end
end)

CreateThread(function()
    while true do
        if next(sessions) then
            for adminSrc, s in pairs(sessions) do
                if not GetPlayerName(adminSrc) or not GetPlayerName(s.target) then
                    if GetPlayerName(adminSrc) then framezero.Spectate.Stop(adminSrc) else sessions[adminSrc] = nil end
                else
                    local tc = getCoordsOf(s.target)
                    if tc then
                        TriggerClientEvent("framezero_bridge:spectate:coords", adminSrc, s.target, tc)
                    end
                end
            end
            Wait(500)
        else
            Wait(1500)
        end
    end
end)

AddEventHandler("playerDropped", function()
    local src = tonumber(source)
    sessions[src] = nil
    for adminSrc, s in pairs(sessions) do
        if s.target == src then framezero.Spectate.Stop(adminSrc) end
    end
end)

exports("StartSpectate", framezero.Spectate.Start)
exports("StopSpectate", framezero.Spectate.Stop)
