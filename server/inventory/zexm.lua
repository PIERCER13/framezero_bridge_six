--[[
    FRAMEZERO BRIDGE - INVENTÁRIO ZEXFRAMEWORK (ZEXM) / ZEXFRAMEWORK INVENTORY (ZEXM)

    [PT] Adaptador do inventário do zexframework: itens, compartimentos, dados do item e baús.
    [EN] Adapter for the zexframework inventory: items, slots, item data and stashes.
]]
local function zex()
    return exports.zexframework
end

local safe = framezero.SafeCall

local function normalizeSlots(inv)
    local raw = type(inv) == "table" and (inv.items or inv) or {}
    local list = {}
    for key, it in pairs(raw) do
        if type(it) == "table" and it.name then
            local amount = tonumber(it.count or it.amount) or 0
            if amount > 0 then
                list[#list + 1] = {
                    slot = tostring(it.slot or key),
                    name = it.name,
                    label = it.label or it.name,
                    amount = amount,
                    metadata = type(it.data) == "table" and it.data or (type(it.metadata) == "table" and it.metadata or {}),
                    weight = tonumber(it.weight) or 0,
                }
            end
        end
    end
    return list
end

framezero.RegisterAdapter("inventory", "zex_inventory", {
    priority = 120,

    detect = function()
        return framezero.IsStarted("zexframework")
    end,

    init = function()
        return true
    end,

    getItemCount = function(src, item)
        return tonumber(safe(function() return zex():GetItemCount(src, item) end, 0)) or 0
    end,

    canCarry = function(src, item, amount)
        return safe(function() return zex():CanCarryItem(src, item, amount) == true end, false)
    end,

    addItem = function(src, item, amount, metadata)
        return safe(function() return zex():AddItem(src, item, amount, metadata) == true end, false)
    end,

    removeItem = function(src, item, amount, _, slot)
        return safe(function() return zex():RemoveItem(src, item, amount, tonumber(slot)) == true end, false)
    end,

    getSlot = function(src, slot)
        local it = safe(function() return zex():GetItem(src, tonumber(slot)) end)
        if type(it) ~= "table" or not it.name then return nil end
        return {
            name = it.name,
            label = it.label or it.name,
            amount = tonumber(it.count or it.amount) or 0,
            slot = it.slot or tonumber(slot),
            metadata = it.data or {},
            weight = tonumber(it.weight) or 0,
        }
    end,

    getSlots = function(src)
        return normalizeSlots(safe(function() return zex():GetInventory(src) end, {}))
    end,

    addToSlot = function(src, item, amount, metadata)
        return safe(function() return zex():AddItem(src, item, amount, metadata) == true end, false)
    end,

    removeFromSlot = function(src, item, amount, slot)
        return safe(function() return zex():RemoveItem(src, item, amount, tonumber(slot)) == true end, false)
    end,

    setMetadata = function(src, slot, metadata)
        if type(metadata) ~= "table" then return false end
        return safe(function() return zex():SetItemData(src, tonumber(slot), metadata) == true end, false)
    end,

    getInventory = function(src)
        return normalizeSlots(safe(function() return zex():GetInventory(src) end, {}))
    end,

    getItemLabel = function(item)
        local items = safe(function() return zex():GetItems() end, {})
        local data = items and items[item]
        return (data and data.label) or item
    end,

    getItemWeight = function(item)
        local items = safe(function() return zex():GetItems() end, {})
        local data = items and items[item]
        return (data and tonumber(data.weight)) or 0
    end,

    getItemList = function()
        return safe(function() return zex():GetItems() end, {})
    end,

    setMaxWeight = function(src, grams)
        local p = safe(function() return zex():GetPlayer(src) end)
        if type(p) == "table" and p.setMaxWeight then
            return safe(function() p.setMaxWeight(tonumber(grams) or 30000); return true end, false)
        end
        return false
    end,

    registerStash = function(id, label, slots, maxWeight)
        return safe(function()
            return zex():RegisterStash(id, {
                label = label or id,
                slots = tonumber(slots) or 40,
                weight = tonumber(maxWeight) or 100000,
            }) == true
        end, false)
    end,

    openStash = function(src, id, weightKg, slots)
        safe(function()
            zex():RegisterStash(id, {
                label = id,
                slots = tonumber(slots) or 40,
                weight = math.floor((tonumber(weightKg) or 100) * 1000),
            })
        end)
        local p = safe(function() return zex():GetPlayer(src) end)
        if type(p) == "table" and p.openStash then
            return safe(function() return p.openStash(id) ~= false end, false)
        end
        return false
    end,

    stashCount = function(id, item)
        return tonumber(safe(function() return zex():GetStash(id).getItemCount(item) end, 0)) or 0
    end,
    stashAdd = function(id, item, count, metadata)
        return safe(function() return zex():GetStash(id).addItem(item, count, metadata) == true end, false)
    end,
    stashRemove = function(id, item, count)
        return safe(function() return zex():GetStash(id).removeItem(item, count) == true end, false)
    end,
})
