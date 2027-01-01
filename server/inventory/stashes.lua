--[[
    FRAMEZERO BRIDGE - BAÚS / STASHES

    [PT] Baús compartilhados. O inventário ativo cria, abre e conta; aqui fica a lista do que foi
         registrado, para registrar de novo quando o inventário reinicia.
    [EN] Shared stashes. The active inventory creates, opens and counts; here is the list of what was
         registered, to register it again when the inventory restarts.
]]
framezero.Stashes = { registry = {} }

local INVENTORIES = { zexframework = true, ["asx-inventory"] = true, ox_inventory = true }

local function call(method, fallback, ...)
    local adapter = framezero.Active.inventory
    if not adapter or not adapter[method] then return fallback end
    local ok, result = pcall(adapter[method], ...)
    if not ok then
        framezero.Log("warn", "%s: %s", method, tostring(result))
        return fallback
    end
    return result
end

-- Sem inventário com baú registrável (ex.: qb-inventory), o baú é criado ao abrir: conta como registrado.
-- Without an inventory that registers stashes (e.g. qb-inventory), it is created on opening: counts as registered.
local function apply(s)
    return call("registerStash", true, s.id, s.label or s.id, s.slots, s.weight, s.groups, s.coords) ~= false
end

function framezero.Stashes.Register(id, label, slots, weight, groups, coords)
    if not id or id == "" then return false end
    local stash = { id = id, label = label, slots = tonumber(slots) or 50, weight = tonumber(weight) or 100000, groups = groups, coords = coords }
    framezero.Stashes.registry[id] = stash
    return apply(stash)
end

function framezero.Stashes.Count(id, item)
    if not id or not item then return 0 end
    return tonumber(call("stashCount", 0, id, item)) or 0
end

function framezero.Stashes.Add(id, item, count, metadata)
    if not id or not item then return false end
    return call("stashAdd", false, id, item, framezero.PositiveInt(count) or 1, metadata) == true
end

function framezero.Stashes.Remove(id, item, count)
    if not id or not item then return false end
    return call("stashRemove", false, id, item, framezero.PositiveInt(count) or 1) == true
end

AddEventHandler("onServerResourceStart", function(res)
    if not INVENTORIES[res] then return end
    CreateThread(function()
        Wait(1500) -- deixa o inventário terminar de subir / lets the inventory finish starting
        local count = 0
        for _, stash in pairs(framezero.Stashes.registry) do
            apply(stash)
            count = count + 1
        end
        if count > 0 then framezero.Log("info", "%d baú(s) registrados de novo após o início de '%s'.", count, res) end
    end)
end)
