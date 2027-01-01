--[[
    FRAMEZERO BRIDGE - SOM (CLIENTE) / SOUND (CLIENT)

    [PT] Toca um som do próprio jogo pelo nome. Com coords, só quem está dentro da distância escuta.
    [EN] Plays a game sound by name. With coords, only whoever is within the distance hears it.
]]
framezero.Sound = {}

local SET = "HUD_FRONTEND_DEFAULT_SOUNDSET"

function framezero.Sound.Play(name, _, coords, distance)
    if type(name) ~= "string" or name == "" then return false end
    if coords then
        local pos = GetEntityCoords(PlayerPedId())
        if #(pos - vector3(coords.x + 0.0, coords.y + 0.0, coords.z + 0.0)) > (tonumber(distance) or 15.0) then return false end
    end
    PlaySoundFrontend(-1, name, SET, true)
    return true
end

-- Os sons do jogo são curtos e terminam sozinhos / Game sounds are short and end by themselves
function framezero.Sound.Stop() return false end

RegisterNetEvent("framezero_bridge:client:playSound", function(name, volume, coords, distance)
    framezero.Sound.Play(name, volume, coords, distance)
end)
