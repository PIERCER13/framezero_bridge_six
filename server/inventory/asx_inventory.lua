-- ============================================================================
-- FRAMEZERO BRIDGE v2.1 — ADAPTADOR DE INVENTÁRIO ASX (asx-inventory)
-- ============================================================================
framezero = framezero or {}
framezero.Inventories = framezero.Inventories or {}

local asxInv = {
    name = 'asx-inventory',
    priority = 116,
    detect = function()
        return type(GetResourceState) == 'function' and GetResourceState('asx-inventory') == 'started'
    end,
    addItem = function(src, item, count, meta)
        local ok, r = pcall(function()
            return exports['asx-inventory']:AddItem('player:' .. tostring(src), tostring(item), tonumber(count) or 1, meta)
        end)
        return ok and (type(r) ~= 'table' or r.ok ~= false)
    end,
    removeItem = function(src, item, count)
        local ok, r = pcall(function()
            return exports['asx-inventory']:RemoveItem('player:' .. tostring(src), tostring(item), tonumber(count) or 1)
        end)
        return ok and (type(r) ~= 'table' or r.ok ~= false)
    end,
    getItemCount = function(src, item)
        local ok, n = pcall(function()
            return exports['asx-inventory']:GetItemCount('player:' .. tostring(src), tostring(item))
        end)
        return ok and tonumber(n) or 0
    end,
}

framezero.Inventories['asx-inventory'] = asxInv
