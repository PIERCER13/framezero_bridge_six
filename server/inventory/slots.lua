--[[
    FRAMEZERO BRIDGE - COMPARTIMENTOS E METADADOS / SLOTS & METADATA

    [PT] Itens por compartimento, metadados, abertura de baú, fome e sede, e lista de itens. Onde o
         inventário não guarda metadados (ESX padrão, VI:MP, standalone), GetSlots devolve nil e
         SupportsMetadata devolve false.
    [EN] Items per slot, metadata, stash opening, hunger and thirst, and the item list. Where the
         inventory keeps no metadata (default ESX, VI:MP, standalone), GetSlots returns nil and
         SupportsMetadata returns false.
]]
local function filled(meta)
    return type(meta) == "table" and next(meta) ~= nil and meta or nil
end

-- Lista padronizada / Standard list: { slot (string), name, amount, metadata, durability, id }
function framezero.NormalizeSlots(items)
    local list = {}
    for key, it in pairs(type(items) == "table" and items or {}) do
        local name = type(it) == "table" and (it.name or it.item)
        local amount = name and tonumber(it.amount or it.count) or 0
        if name and amount > 0 then
            list[#list + 1] = {
                slot = tostring(it.slot or key), name = name, label = it.label, amount = amount, id = it.id,
                metadata = filled(it.metadata) or filled(it.info) or {}, durability = it.durability,
            }
        end
    end
    return list
end

-- Inventário ativo; sem ele, o do framework / The active inventory; without it, the framework's
local function adapterWith(method)
    local adapter = framezero.Active.inventory or framezero.Active.framework
    return adapter and adapter[method] and adapter or nil
end

local function slotCall(method, fallback, src, ...)
    src = tonumber(src)
    local adapter = src and GetPlayerName(src) and adapterWith(method)
    if not adapter then return fallback end
    local ok, result = pcall(adapter[method], src, ...)
    if not ok then
        framezero.Log("warn", "%s: %s", method, tostring(result))
        return fallback
    end
    return result
end

framezero.Publish("SupportsMetadata", function()
    return adapterWith("getSlots") ~= nil and adapterWith("setMetadata") ~= nil
end)

framezero.Publish("GetSlots", function(src) return slotCall("getSlots", nil, src) end)

framezero.Publish("AddItemToSlot", function(src, item, amount, metadata, slot, durability)
    if not framezero.IsAllowedResource() then return false end
    return slotCall("addToSlot", false, src, item, framezero.PositiveInt(amount) or 1, filled(metadata), slot, durability) == true
end)

framezero.Publish("RemoveItemFromSlot", function(src, item, amount, slot)
    if not framezero.IsAllowedResource() then return false end
    return slotCall("removeFromSlot", false, src, item, framezero.PositiveInt(amount) or 1, slot) == true
end)

framezero.Publish("SetSlotMetadata", function(src, slot, metadata)
    if not framezero.IsAllowedResource() then return false end
    return slotCall("setMetadata", false, src, slot, metadata or {}) ~= false
end)

-- weight em kg / weight in kg
framezero.Publish("OpenStash", function(src, id, weight, slots)
    return slotCall("openStash", false, src, tostring(id), tonumber(weight) or 50, tonumber(slots) or 50) == true
end)

-- Valores positivos dão mais fome e sede; negativos alimentam
-- Positive values add hunger and thirst; negative values feed
framezero.Publish("VaryNeeds", function(src, hunger, thirst)
    src = tonumber(src)
    local framework = framezero.Active.framework
    if not src or not framework or not framework.varyNeeds then return false end
    return framework.varyNeeds(src, tonumber(hunger) or 0, tonumber(thirst) or 0) == true
end)

framezero.Publish("GetItemList", function()
    local adapter = adapterWith("getItemList")
    return adapter and adapter.getItemList() or {}
end)

framezero.Publish("GetInventoryName", function()
    return framezero.ActiveName("inventory") or "framework"
end)

framezero.Callback.Register("inventoryName", function()
    while not framezero.Ready do Wait(100) end
    return framezero.API.GetInventoryName()
end)
