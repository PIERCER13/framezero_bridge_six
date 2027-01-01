--[[
    FRAMEZERO BRIDGE - APARÊNCIA (CLIENTE) / APPEARANCE (CLIENT)

    [PT] Lê e aplica a aparência do personagem pelo illenium-appearance ou pelo fivem-appearance, que têm
         as mesmas funções.
    [EN] Reads and applies the character appearance through illenium-appearance or fivem-appearance,
         which share the same functions.
]]
framezero.Appearance = {}

local function active()
    local forced = framezero.GetProviderOverride("client", "appearance") or Config.Appearance or "auto"
    if forced == "none" then return nil end
    for _, name in ipairs({ "illenium-appearance", "fivem-appearance" }) do
        if (forced == "auto" or forced == name) and framezero.IsStarted(name)
            and not framezero.IsProviderDisabled("client", "appearance", name) then return name end
    end
    return nil
end

function framezero.Appearance.GetName() return active() or "none" end

function framezero.Appearance.Get(ped)
    local name = active()
    return name and framezero.SafeCall(function() return exports[name]:getPedAppearance(ped or PlayerPedId()) end) or nil
end

function framezero.Appearance.Set(data, ped)
    local name = active()
    if type(data) ~= "table" or not name then return false end
    return (pcall(function() exports[name]:setPedAppearance(ped or PlayerPedId(), data) end))
end

RegisterNetEvent("framezero_bridge:client:setAppearance", function(data)
    framezero.Appearance.Set(data)
end)
