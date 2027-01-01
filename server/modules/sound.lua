--[[
    FRAMEZERO BRIDGE - SOM 3D (SERVIDOR) / 3D SOUND (SERVER)

    [PT] Pede ao cliente para tocar um som, para um jogador, para todos ou para quem está perto.
    [EN] Asks the client to play a sound, for one player, for everyone or for whoever is near.
]]
framezero.Sound = {}

-- target: id do jogador ou -1 (todos) / target: player id or -1 (everyone)
function framezero.Sound.Play(target, name, volume, coords, distance)
    target = tonumber(target)
    if type(name) ~= "string" or name == "" or not target then return false end
    if target ~= -1 and not GetPlayerName(target) then return false end
    volume = math.max(0.0, math.min(1.0, tonumber(volume) or 0.5))
    TriggerClientEvent("framezero_bridge:client:playSound", target, name, volume, coords, tonumber(distance) or 15.0)
    return true
end

function framezero.Sound.PlayWithin(coords, radius, name, volume)
    if not coords then return false end
    return framezero.Sound.Play(-1, name, volume, coords, radius)
end
