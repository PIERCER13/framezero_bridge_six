--[[
    FRAMEZERO BRIDGE - INVENTÁRIO OX_INVENTORY / OX_INVENTORY INVENTORY

    [PT] Adaptador do ox_inventory.
    [EN] Adapter for ox_inventory.
]]
local ox = function() return exports.ox_inventory end
local items

local function itemData(name)
    items = items or ox():Items() or {}
    return items[name]
end

framezero.RegisterAdapter("inventory", "ox_inventory", {
    priority = 30,

    detect = function() return framezero.IsStarted("ox_inventory") end,
    init = function() return true end,

    getItemCount = function(src, item, metadata)
        return ox():GetItemCount(src, item, metadata) or 0
    end,

    canCarry = function(src, item, amount, metadata)
        return ox():CanCarryItem(src, item, amount, metadata) == true
    end,

    addItem = function(src, item, amount, metadata)
        if not ox():CanCarryItem(src, item, amount, metadata) then return false end
        local ok = ox():AddItem(src, item, amount, metadata)
        return ok == true or (type(ok) == "table" and ok[1] ~= nil)
    end,

    removeItem = function(src, item, amount, metadata, slot)
        return ox():RemoveItem(src, item, amount, metadata, slot) == true
    end,

    getSlot = function(src, slot)
        local it = ox():GetSlot(src, slot)
        if type(it) ~= "table" then return nil end
        return {
            name = it.name, label = it.label, amount = it.count or 0,
            slot = it.slot, metadata = it.metadata, weight = it.weight,
        }
    end,

    setMetadata = function(src, slot, metadata)
        if type(metadata) ~= "table" then return false end
        ox():SetMetadata(src, slot, metadata)
        return true
    end,

    canCarryWeight = function(src, weight)
        local ok, res = pcall(function() return ox():CanCarryWeight(src, weight) end)
        if ok and res ~= nil then return res == true end
        return nil
    end,

    setMaxWeight = function(src, grams)
        local ok = pcall(function() ox():SetMaxWeight(src, grams) end)
        return ok
    end,

    clearInventory = function(src)
        local ok = pcall(function() ox():ClearInventory(src) end)
        return ok
    end,

    getSlots = function(src) return framezero.NormalizeSlots(ox():GetInventoryItems(src)) end,

    addToSlot = function(src, item, amount, metadata, slot)
        local added = ox():AddItem(src, item, amount, metadata, tonumber(slot))
        return added ~= false and added ~= nil
    end,

    removeFromSlot = function(src, item, amount, slot)
        return ox():RemoveItem(src, item, amount, nil, tonumber(slot)) == true
    end,

    getItemList = function() return ox():Items() or {} end,

    -- Baús / Stashes
    registerStash = function(id, label, slots, maxWeight, groups, coords)
        ox():RegisterStash(id, label, slots, maxWeight, nil, groups, coords)
        return true
    end,

    openStash = function(src, id, weightKg, slots)
        ox():RegisterStash(id, id, slots, weightKg * 1000)
        ox():forceOpenInventory(src, "stash", id)
        return true
    end,

    stashCount = function(id, item) return ox():Search(id, "count", item) end,
    stashAdd = function(id, item, count, metadata) return ox():AddItem(id, item, count, metadata) == true end,
    stashRemove = function(id, item, count) return ox():RemoveItem(id, item, count) == true end,

    getInventory = function(src)
        local list = {}
        for _, it in pairs(ox():GetInventoryItems(src) or {}) do
            if it and it.name then
                list[#list + 1] = {
                    name = it.name, label = it.label, amount = it.count or 0,
                    slot = it.slot, metadata = it.metadata, weight = it.weight,
                }
            end
        end
        return list
    end,

    getItemLabel = function(item)
        local data = itemData(item)
        return data and data.label or item
    end,

    getItemWeight = function(item)
        local data = itemData(item)
        return data and data.weight or 0
    end,
})
