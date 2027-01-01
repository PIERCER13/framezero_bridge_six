--[[
    FRAMEZERO BRIDGE - INVENTÁRIO ASX (AMERICASM) / ASX INVENTORY (AMERICASM)

    [PT] Adaptador do asx-inventory: itens, peso, metadados e baús.
    [EN] Adapter for asx-inventory: items, weight, metadata and stashes.
]]
local function inv(method, ...) return framezero.Asx("asx-inventory", method, ...) end

local function idOf(src)
    local ok, id = inv("PlayerInventoryId", tonumber(src))
    return ok and id or ("player:" .. tostring(src))
end

local function itemList()
    local ok, items = inv("GetItems")
    return ok and type(items) == "table" and items or {}
end

local function contents(src)
    local ok, data = inv("GetInventory", idOf(src))
    local list = {}
    for key, it in pairs(ok and type(data) == "table" and data.slots or {}) do
        local amount = type(it) == "table" and tonumber(it.count) or 0
        if amount > 0 then
            list[#list + 1] = {
                slot = tostring(it.slot or key), name = it.item, label = it.label or it.item, amount = amount,
                metadata = type(it.metadata) == "table" and it.metadata or {}, weight = tonumber(it.weight) or 0,
            }
        end
    end
    return list
end

framezero.RegisterAdapter("inventory", "asx-inventory", {
    priority = 118,

    detect = function() return framezero.IsStarted("asx-inventory") end,
    init = function() return true end,

    getItemCount = function(src, item)
        local ok, count = inv("GetItemCount", idOf(src), item)
        return ok and tonumber(count) or 0
    end,

    canCarry = function(src, item, amount) return (inv("CanCarry", idOf(src), item, amount)) end,
    addItem = function(src, item, amount, metadata) return (inv("AddItem", idOf(src), item, amount, metadata)) end,
    removeItem = function(src, item, amount) return (inv("RemoveItem", idOf(src), item, amount)) end,

    getInventory = contents,
    getSlots = contents,

    setMetadata = function(src, slot, metadata)
        return (inv("UpdateItemMetadata", idOf(src), tonumber(slot), metadata))
    end,

    getItemLabel = function(item)
        local data = itemList()[item]
        return data and data.label or item
    end,

    getItemWeight = function(item)
        local data = itemList()[item]
        return data and tonumber(data.weight) or 0
    end,

    getItemList = itemList,

    -- Baús / Stashes
    registerStash = function(id, label, slots, maxWeight)
        return (inv("RegisterContainer", id, "stash", label or id, slots, maxWeight))
    end,

    openStash = function(src, id, weightKg, slots)
        inv("RegisterContainer", id, "stash", id, slots, math.floor(weightKg * 1000))
        return (inv("OpenContainer", src, id))
    end,

    stashCount = function(id, item)
        local ok, count = inv("GetItemCount", id, item)
        return ok and tonumber(count) or 0
    end,
    stashAdd = function(id, item, count, metadata) return (inv("AddItem", id, item, count, metadata)) end,
    stashRemove = function(id, item, count) return (inv("RemoveItem", id, item, count)) end,
})
