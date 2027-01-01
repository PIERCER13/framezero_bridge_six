--[[
    FRAMEZERO BRIDGE - INVENTÁRIO QB-INVENTORY / QB-INVENTORY

    [PT] Adaptador do qb-inventory. O que ele não oferece por export continua vindo do qb-core.
    [EN] Adapter for qb-inventory. What it does not offer through exports still comes from qb-core.
]]
local function qb() return exports["qb-inventory"] end

-- Métodos que o framework (qb-core) já resolve / Methods the framework (qb-core) already handles
local function fromFramework(method)
    return function(...)
        local framework = framezero.Active.framework
        if framework and framework[method] then return framework[method](...) end
        return nil
    end
end

framezero.RegisterAdapter("inventory", "qb-inventory", {
    priority = 12,

    detect = function() return framezero.IsStarted("qb-inventory") end,
    init = function() return true end,

    getItemCount = function(src, item)
        local ok, count = pcall(function() return qb():GetItemCount(src, item) end)
        if ok and tonumber(count) then return tonumber(count) end
        return framezero.Call("framework", "getItemCount", src, item) or 0
    end,

    canCarry = function(src, item, amount)
        local ok, can = pcall(function() return qb():CanAddItem(src, item, amount) end)
        return not ok or can ~= false
    end,

    addItem = function(src, item, amount, metadata)
        local ok, added = pcall(function() return qb():AddItem(src, item, amount, nil, metadata) end)
        if ok then return added == true end
        return framezero.Call("framework", "addItem", src, item, amount, metadata) == true
    end,

    removeItem = function(src, item, amount)
        local ok, removed = pcall(function() return qb():RemoveItem(src, item, amount) end)
        if ok then return removed == true end
        return framezero.Call("framework", "removeItem", src, item, amount) == true
    end,

    getInventory = function(src) return framezero.Call("framework", "getInventory", src) or {} end,
    getItemLabel = function(item) return framezero.Call("framework", "getItemLabel", item) or item end,
    getItemWeight = function(item) return framezero.Call("framework", "getItemWeight", item) or 0 end,

    getSlots = fromFramework("getSlots"),
    addToSlot = fromFramework("addToSlot"),
    removeFromSlot = fromFramework("removeFromSlot"),
    setMetadata = fromFramework("setMetadata"),
    openStash = fromFramework("openStash"),
    getItemList = fromFramework("getItemList"),
})
