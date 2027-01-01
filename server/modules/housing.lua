--[[
    FRAMEZERO BRIDGE - CASAS / HOUSING

    [PT] Casas do jogador e quem pode entrar. Usa o framezero_houses ou o asx-housing.
    [EN] The player's houses and who can enter. Uses framezero_houses or asx-housing.
]]
framezero.Housing = {}

function framezero.Housing.Detect()
    for _, name in ipairs({ "asx-housing", "framezero_houses" }) do
        if framezero.IsStarted(name) then return name end
    end
    return nil
end

-- { { id, label, coords, price, status = "owned" | "rented" | "key", locked } }
function framezero.Housing.GetOwnedProperties(src)
    src = tonumber(src)
    local system, out = framezero.Housing.Detect(), {}
    if system == "framezero_houses" then
        for _, h in ipairs(framezero.SafeCall(function() return exports.framezero_houses:GetHouses(src) end, {})) do
            out[#out + 1] = {
                id = tostring(h.id), label = h.name, coords = h.coords, price = tonumber(h.paid) or 0, locked = h.locked,
                status = h.owner and (h.rented and "rented" or "owned") or "key",
            }
        end
    elseif system == "asx-housing" then
        local id = framezero.API.GetPlayerId(src)
        local ok, homes = framezero.Asx("asx-housing", "GetHomes", id or "")
        for _, h in ipairs(ok and type(homes) == "table" and homes or {}) do
            local owner = h.owner == true or h.owner == id
            out[#out + 1] = { id = tostring(h.id), label = h.label or tostring(h.id), price = 0, status = owner and "owned" or "key" }
        end
    end
    return out
end

function framezero.Housing.HasPropertyAccess(src, propertyId)
    if propertyId == nil then return false end
    if framezero.Housing.Detect() == "asx-housing" then
        return (framezero.Asx("asx-housing", "HasAccess", framezero.API.GetPlayerId(src) or "", tostring(propertyId)))
    end
    for _, house in ipairs(framezero.Housing.GetOwnedProperties(src)) do
        if house.id == tostring(propertyId) then return true end
    end
    return false
end
