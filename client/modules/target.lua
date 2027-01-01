--[[
    FRAMEZERO BRIDGE - TARGET / TARGET

    [PT] Opções ao mirar em lugares, modelos, jogadores e objetos. Usa framezero_target, ox_target,
         qb-target, qtarget ou o seu (custom/client.lua). Sem nenhum, AddSphere mostra um texto e usa a
         tecla E. Tudo some quando o script que criou para.
         Opção: { label, icon?, distance?, onSelect = function(entity, serverId), canInteract? = function(entity) }
    [EN] Options when aiming at places, models, players and objects. Uses framezero_target, ox_target,
         qb-target, qtarget or your own (custom/client.lua). Without any, AddSphere shows a text and uses
         the E key. Everything goes away when the script that created it stops.
         Option: { label, icon?, distance?, onSelect = function(entity, serverId), canInteract? = function(entity) }
]]
local RESOURCES = {
    { "framezero_target", "zex_target" }, { "ox_target", "ox_target" },
    { "qb-target", "qb-target" }, { "qtarget", "qtarget" },
}

local chosen
local function target()
    if chosen then return chosen end
    local name = framezero.GetProviderOverride("client", "target") or Config.Target or "auto"
    if name == "auto" then
        name = framezero.CustomTarget and "custom" or "none"
        for _, option in ipairs(name == "none" and RESOURCES or {}) do
            if framezero.IsStarted(option[1]) and not framezero.IsProviderDisabled("client", "target", option[2]) then
                name = option[2]
                break
            end
        end
    elseif name == "custom" and not framezero.CustomTarget then
        framezero.Log("error", 'Config.Target = "custom", mas framezero.CustomTarget não existe em custom/client.lua.')
        name = "none"
    end
    -- Sem target agora: confere de novo na próxima vez, ele pode iniciar depois
    -- No target now: check again next time, it may start later
    if name ~= "none" then chosen = name end
    return name
end

AddEventHandler("onClientResourceStop", function(res)
    for _, option in ipairs(RESOURCES) do
        if option[1] == res and option[2] == chosen then chosen = nil end
    end
end)

-- Conversão das opções / Option conversion
local function serverIdOf(entity)
    if not entity or entity == 0 or type(IsPedAPlayer) ~= "function" or not IsPedAPlayer(entity) then return nil end
    local player = NetworkGetPlayerIndexFromPed(entity)
    return player ~= -1 and GetPlayerServerId(player) or nil
end

local function choose(option, entity)
    if type(entity) == "table" then entity = entity.entity end
    if option.onSelect then option.onSelect(entity, serverIdOf(entity)) end
end

local function toZex(options, distance)
    local list = {}
    for i, option in ipairs(options) do
        list[i] = {
            text = option.label or ("#" .. i), icon = option.icon or "hand", distance = distance or option.distance or 2.5,
            condition = option.canInteract and function(t) return option.canInteract(t and t.entity) end or nil,
            action = function(t) choose(option, t and t.entity) end,
        }
    end
    return list
end

local function toOx(id, options, distance)
    local list, names = {}, {}
    for i, option in ipairs(options) do
        names[i] = ("%s:%d"):format(id, i)
        list[i] = {
            name = names[i], label = option.label, icon = option.icon, distance = distance or option.distance or 2.0,
            canInteract = option.canInteract and function(entity) return option.canInteract(entity) end or nil,
            onSelect = function(data) choose(option, data) end,
        }
    end
    return list, names
end

local function toQb(options, distance)
    local list, labels = {}, {}
    for i, option in ipairs(options) do
        labels[i] = option.label
        list[i] = {
            label = option.label, icon = option.icon, canInteract = option.canInteract,
            action = function(entity) choose(option, entity) end,
        }
    end
    return { options = list, distance = distance or (options[1] and options[1].distance) or 2.0 }, labels
end

-- Tudo o que foi criado: chave → { owner, remove } / Everything created: key → { owner, remove }
local entries = {}
local fallback = {} -- id → { coords, radius, options }, sem script de target / without a target script

local function remove(key)
    local entry = entries[key]
    if not entry then return false end
    entries[key] = nil
    pcall(entry.remove)
    return true
end

local function keep(key, removeFn)
    entries[key] = { owner = GetInvokingResource() or framezero.Resource, remove = removeFn }
    return true
end

AddEventHandler("onClientResourceStop", function(res)
    local gone = {}
    for key, entry in pairs(entries) do
        if entry.owner == res then gone[#gone + 1] = key end
    end
    for _, key in ipairs(gone) do remove(key) end
end)

local function addToZex(key, what, options, distance)
    local id = exports.framezero_target:Add(what, toZex(options, distance))
    return keep(key, function() exports.framezero_target:Remove(id) end)
end

local function addZone(key, id, coords, radius, options, distance)
    local mode = target()
    coords = vector3(coords.x + 0.0, coords.y + 0.0, coords.z + 0.0)
    radius = (tonumber(radius) or 1.5) + 0.0
    if mode == "custom" then
        framezero.CustomTarget.addSphere(id, coords, radius, options)
        return keep(key, function() framezero.CustomTarget.remove(id) end)
    elseif mode == "zex_target" then
        return addToZex(key, { coords = coords, radius = radius }, options, distance)
    elseif mode == "ox_target" then
        local handle = exports.ox_target:addSphereZone({ coords = coords, radius = radius, options = (toOx(id, options, distance)) })
        return keep(key, function() exports.ox_target:removeZone(handle) end)
    elseif mode ~= "none" then
        exports[mode]:AddCircleZone(id, coords, radius, { name = id, useZ = true }, (toQb(options, distance)))
        return keep(key, function() exports[mode]:RemoveZone(id) end)
    end
    return false
end

-- Lugares e modelos / Places and models
framezero.Publish("RemoveTarget", function(id) remove("target:" .. tostring(id)) end)

framezero.Publish("AddSphere", function(id, coords, radius, options)
    local key = "target:" .. tostring(id)
    remove(key)
    if addZone(key, id, coords, radius, options) then return true end
    fallback[id] = { coords = vector3(coords.x + 0.0, coords.y + 0.0, coords.z + 0.0), radius = (tonumber(radius) or 1.5) + 0.0, options = options }
    return keep(key, function() fallback[id] = nil end)
end)

framezero.Publish("AddModel", function(id, models, options)
    local key, mode = "target:" .. tostring(id), target()
    remove(key)
    if mode == "custom" and framezero.CustomTarget.addModel then
        framezero.CustomTarget.addModel(id, models, options)
        return keep(key, function() framezero.CustomTarget.remove(id) end)
    elseif mode == "zex_target" then
        return addToZex(key, { model = type(models) == "table" and models or { models } }, options)
    elseif mode == "ox_target" then
        local list, names = toOx(id, options)
        exports.ox_target:addModel(models, list)
        return keep(key, function() exports.ox_target:removeModel(models, names) end)
    elseif mode == "qb-target" or mode == "qtarget" then
        local data, labels = toQb(options)
        exports[mode]:AddTargetModel(models, data)
        return keep(key, function() exports[mode]:RemoveTargetModel(models, labels) end)
    end
    framezero.Log("warn", framezero.L("not_supported"), "AddModel", "target: " .. mode)
    return false
end)

framezero.Publish("AddTargetZone", function(id, coords, radius, options, distance)
    local key = "zone:" .. tostring(id)
    remove(key)
    return addZone(key, id, coords, radius, options, distance or 2.0)
end)

framezero.Publish("RemoveTargetZone", function(id) return remove("zone:" .. tostring(id)) end)

-- Uma opção em todos os jogadores / One option on every player
framezero.Publish("AddTargetPlayer", function(id, option)
    local key, mode = "player:" .. tostring(id), target()
    remove(key)
    if mode == "zex_target" then
        return addToZex(key, { type = "player" }, { option })
    elseif mode == "ox_target" then
        local list, names = toOx(id, { option })
        exports.ox_target:addGlobalPlayer(list)
        return keep(key, function() exports.ox_target:removeGlobalPlayer(names) end)
    elseif mode == "qb-target" or mode == "qtarget" then
        local data, labels = toQb({ option })
        exports[mode]:AddGlobalPlayer(data)
        return keep(key, function() exports[mode]:RemoveGlobalPlayer(labels) end)
    end
    return false
end)

framezero.Publish("RemoveTargetPlayer", function(id) return remove("player:" .. tostring(id)) end)

-- Uma entidade criada no cliente / One entity created on the client
framezero.Publish("AddTargetEntity", function(entity, options)
    local key, mode = "entity:" .. tostring(entity), target()
    remove(key)
    if mode == "zex_target" then
        return addToZex(key, { entity = entity }, options)
    elseif mode == "ox_target" then
        local list, names = toOx(key, options)
        exports.ox_target:addLocalEntity(entity, list)
        return keep(key, function() exports.ox_target:removeLocalEntity(entity, names) end)
    elseif mode == "qb-target" or mode == "qtarget" then
        local data, labels = toQb(options)
        exports[mode]:AddTargetEntity(entity, data)
        return keep(key, function() exports[mode]:RemoveTargetEntity(entity, labels) end)
    end
    return false
end)

framezero.Publish("RemoveTargetEntity", function(entity) return remove("entity:" .. tostring(entity)) end)

framezero.Publish("GetTargetName", function()
    local name = target()
    return name ~= "none" and name or nil
end)

-- Sem script de target: texto na tela e tecla na primeira opção disponível
-- Without a target script: on-screen text and a key on the first available option
local function nearestOption()
    local pos = GetEntityCoords(PlayerPedId())
    for id, zone in pairs(fallback) do
        if #(pos - zone.coords) <= zone.radius then
            for _, option in ipairs(zone.options) do
                if not option.canInteract or option.canInteract(nil) then return id, option end
            end
        end
    end
    return nil
end

CreateThread(function()
    local showing
    while true do
        local id, option
        if next(fallback) then id, option = nearestOption() end
        if id ~= showing then
            showing = id
            if id then framezero.API.ShowText(("[E] %s"):format(option.label)) else framezero.API.HideText() end
        end
        if id and IsControlJustReleased(0, Config.Keys.Interact) then choose(option, nil) end
        Wait(id and 0 or 750)
    end
end)
