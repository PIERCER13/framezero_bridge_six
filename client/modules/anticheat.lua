--[[
    FRAMEZERO BRIDGE - ANTICHEAT (CLIENTE) / ANTICHEAT (CLIENT)

    [PT] No GTA 6 as liberações são dadas só pelo servidor (framezero_shield), porque o cliente pode ser
         alterado. Estas funções continuam aqui para os scripts que as chamam, e não fazem nada.
    [EN] On GTA 6 the allowances are only given by the server (framezero_shield), because the client can
         be tampered with. These functions stay here for the scripts that call them, and do nothing.
]]
local AC = {}
framezero.Anticheat = AC

for _, name in ipairs({
    "Teleport", "SetInvincible", "SetVisible", "SetSpectating", "PedModel", "Spawn", "Camera", "CameraDestroyed",
    "Weapon", "Heal", "Revive", "Explosion", "Particle", "ReleaseAll",
}) do
    AC[name] = function() end
end

function AC.GetName() return nil end
function AC.ExecuteServerEvent(name, ...) TriggerServerEvent(name, ...) end
