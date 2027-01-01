--[[
    FRAMEZERO BRIDGE - DISPATCH (CLIENTE) / DISPATCH (CLIENT)

    [PT] Aciona a polícia a partir do cliente e marca o chamado no mapa de quem recebe.
             framezero.Dispatch({ code = "10-90", title = "Assalto a loja", message = "Alarme disparado" })
         Sem coords, usa a posição do jogador. O servidor confere e distribui (server/modules/dispatch.lua).
    [EN] Alerts the police from the client and marks the call on the map of whoever receives it.
             framezero.Dispatch({ code = "10-90", title = "Store robbery", message = "Alarm triggered" })
         Without coords, it uses the player position. The server checks and delivers (server/modules/dispatch.lua).
]]
local function getStreetName(coords)
    local fallback = ("Leonida · %.0f, %.0f"):format(coords.x, coords.y)
    if type(GetStreetNameAtCoord) ~= "function" or type(GetStreetNameFromHashKey) ~= "function" then
        return fallback
    end
    local ok, hash, cross = pcall(GetStreetNameAtCoord, coords.x, coords.y, coords.z)
    if not ok or not hash or hash == 0 then return fallback end
    local found, street = pcall(GetStreetNameFromHashKey, hash)
    if not found or type(street) ~= "string" or street == "" then return fallback end
    if cross and cross ~= 0 then
        local valid, name = pcall(GetStreetNameFromHashKey, cross)
        if valid and type(name) == "string" and name ~= "" then return street .. " & " .. name end
    end
    return street
end

function framezero.ClientDispatch(data)
    if Config.Dispatch == "none" then return false end
    data = type(data) == "table" and data or {}
    local coords = data.coords or GetEntityCoords(PlayerPedId())
    local street = data.street or getStreetName(coords)
    TriggerServerEvent("framezero_bridge:server:dispatch", {
        code = data.code or "10-90",
        title = data.title or "Ocorrência policial",
        message = data.message or ("Atividade suspeita em " .. street),
        coords = { x = coords.x, y = coords.y, z = coords.z },
        street = street,
    })
    return true
end

RegisterNetEvent("framezero_bridge:client:dispatchBlip", function(data)
    if not data or not data.coords then return end
    PlaySoundFrontend(-1, "Event_Message_Purple", "GTAO_FM_Events_Soundset", false)

    local blip = AddBlipForCoord(data.coords.x, data.coords.y, data.coords.z)
    SetBlipSprite(blip, data.sprite or 161)
    SetBlipScale(blip, data.scale or 1.0)
    SetBlipColour(blip, data.color or 1)
    SetBlipAsShortRange(blip, false)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(data.blipText or ("%s · %s"):format(data.code or "10-90", data.title or "Chamado / Call"))
    EndTextCommandSetBlipName(blip)

    local radiusBlip = AddBlipForRadius(data.coords.x, data.coords.y, data.coords.z, 60.0)
    SetBlipColour(radiusBlip, data.color or 1)
    SetBlipAlpha(radiusBlip, 128)

    SetTimeout(tonumber(data.time) or 30000, function()
        if DoesBlipExist(blip) then RemoveBlip(blip) end
        if DoesBlipExist(radiusBlip) then RemoveBlip(radiusBlip) end
    end)
end)
