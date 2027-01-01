--[[
    FRAMEZERO BRIDGE - APARÊNCIA (SERVIDOR) / APPEARANCE (SERVER)

    [PT] Lê e grava a aparência do personagem. Usa o asx-clothing (só leitura), o illenium-appearance ou o
         fivem-appearance; sem eles, aplica no cliente pelo evento da bridge.
    [EN] Reads and saves the character appearance. Uses asx-clothing (read only), illenium-appearance or
         fivem-appearance; without them, applies it on the client through the bridge event.
]]
framezero.Appearance = {}

local SYSTEMS = { "asx-clothing", "illenium-appearance", "fivem-appearance" }

local function active()
    local forced = framezero.GetProviderOverride("server", "appearance") or Config.Appearance or "auto"
    for _, name in ipairs(forced ~= "none" and SYSTEMS or {}) do
        if (forced == "auto" or forced == name) and framezero.IsStarted(name)
            and not framezero.IsProviderDisabled("server", "appearance", name) then return name end
    end
    return nil
end

function framezero.Appearance.GetName() return active() or "none" end

function framezero.Appearance.Get(src)
    src = tonumber(src)
    local name = active()
    if not src or not GetPlayerName(src) or not name then return nil end
    if name == "asx-clothing" then
        local ok, look = framezero.Asx(name, "GetAppearance", src)
        return ok and look or nil
    end
    return framezero.SafeCall(function() return exports[name]:getPlayerAppearance(src) end)
end

function framezero.Appearance.Save(src, data)
    src = tonumber(src)
    if not src or not GetPlayerName(src) or type(data) ~= "table" then return false end
    local name = active()
    if name == "asx-clothing" then return false end
    if name and pcall(function() exports[name]:setPlayerAppearance(src, data) end) then return true end
    TriggerClientEvent("framezero_bridge:client:setAppearance", src, data)
    return true
end
