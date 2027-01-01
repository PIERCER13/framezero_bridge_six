--[[
    FRAMEZERO BRIDGE - FRAMEWORK QBCORE E QBOX / QBCORE & QBOX FRAMEWORK

    [PT] Adaptador do qb-core e do qbx_core.
    [EN] Adapter for qb-core and qbx_core.
]]
local function build(name, priority, resource, getCore)
    local Core

    local function player(src)
        return Core and Core.Functions.GetPlayer(src)
    end

    local function meta(src)
        local p = player(src)
        return p and p.PlayerData.metadata or nil
    end

    local function jobTable()
        return Core.Shared and Core.Shared.Jobs or {}
    end

    local adapter = {
        priority = priority,

        detect = function()
            return framezero.IsStarted(resource)
        end,

        init = function()
            Core = getCore()
            AddEventHandler("QBCore:Server:PlayerLoaded", function(p)
                if p and p.PlayerData then framezero.Internal.PlayerLoaded(p.PlayerData.source) end
            end)
            AddEventHandler("QBCore:Server:OnPlayerUnload", function(src) framezero.Internal.PlayerUnloaded(src) end)
            return Core ~= nil
        end,

        -- Jogador / Player
        getId = function(src)
            local p = player(src)
            return p and p.PlayerData.citizenid
        end,

        getSource = function(id)
            local p = Core.Functions.GetPlayerByCitizenId(id)
            return p and p.PlayerData.source
        end,

        getPlayers = function()
            return Core.Functions.GetPlayers()
        end,

        getName = function(src)
            local p = player(src)
            if not p then return nil end
            local info = p.PlayerData.charinfo or {}
            return framezero.Trim(("%s %s"):format(info.firstname or "", info.lastname or ""))
        end,

        hasPermission = function(src, permission)
            if IsPlayerAceAllowed(src, permission) then return true end
            if Core.Functions.HasPermission and Core.Functions.HasPermission(src, permission) then return true end
            local p = player(src)
            if not p then return false end
            local data = p.PlayerData
            return (data.job and data.job.name == permission) or (data.gang and data.gang.name == permission) or false
        end,

        getJob = function(src)
            local p = player(src)
            local job = p and p.PlayerData.job
            if not job then return nil end
            return {
                name = job.name,
                label = job.label,
                grade = job.grade and job.grade.level or 0,
                gradeLabel = job.grade and job.grade.name,
                isboss = job.isboss == true or (type(job.grade) == "table" and job.grade.isboss == true),
                onDuty = job.onduty ~= false,
            }
        end,

        getGang = function(src)
            local p = player(src)
            local gang = p and p.PlayerData.gang
            if not gang then return nil end
            return {
                name = gang.name,
                label = gang.label,
                grade = gang.grade and gang.grade.level or 0,
                gradeLabel = gang.grade and gang.grade.name,
            }
        end,

        setDuty = function(src, onDuty)
            local p = player(src)
            if not p then return false end
            p.Functions.SetJobDuty(onDuty)
            return true
        end,

        setJob = function(src, job, grade)
            local p = player(src)
            return p ~= nil and p.Functions.SetJob(job, grade) == true
        end,

        setJobById = function(id, job, grade)
            if not framezero.DB.TableExists("players") then return false end
            local def = jobTable()[job]
            local g = def and def.grades and (def.grades[tostring(grade)] or def.grades[grade]) or {}
            local row = {
                name = job, label = def and def.label or job, payment = g.payment or 0, onduty = false,
                isboss = g.isboss == true, grade = { name = g.name or tostring(grade), level = grade },
            }
            local rows = framezero.DB.Execute("UPDATE `players` SET `job` = ? WHERE `citizenid` = ?", { json.encode(row), id })
            return (tonumber(rows) or 0) > 0
        end,

        getJobDefinition = function(job)
            local def = jobTable()[job]
            if not def then return nil end
            local grades = {}
            for k, g in pairs(def.grades or {}) do
                local n = tonumber(k)
                if n then grades[n] = { name = g.name or tostring(n), isboss = g.isboss == true } end
            end
            return { name = job, label = def.label or job, grades = grades }
        end,

        getAllJobs = function()
            local out = {}
            for job, def in pairs(jobTable()) do
                local boss = false
                for _, g in pairs(def.grades or {}) do boss = boss or g.isboss == true end
                out[#out + 1] = { name = job, label = def.label or job, boss = boss }
            end
            return out
        end,

        -- Membros que não estão no servidor: { cid, name, grade } / Members who are offline: { cid, name, grade }
        getOfflineMembers = function(job)
            local out = {}
            if not framezero.DB.TableExists("players") then return out end
            for _, r in ipairs(framezero.DB.Query("SELECT citizenid, charinfo, job FROM `players` WHERE JSON_UNQUOTE(JSON_EXTRACT(job, '$.name')) = ?", { job }) or {}) do
                local data, info = framezero.DecodeJson(r.job) or {}, framezero.DecodeJson(r.charinfo) or {}
                out[#out + 1] = {
                    cid = tostring(r.citizenid), grade = tonumber(data.grade and data.grade.level) or 0,
                    name = framezero.Trim((info.firstname or "") .. " " .. (info.lastname or "")),
                }
            end
            return out
        end,

        getGender = function(src)
            local p = player(src)
            local info = p and p.PlayerData.charinfo
            return info and info.gender ~= 0 and info.gender ~= nil and "Female" or "Male"
        end,

        isDead = function(src)
            local data = meta(src)
            return data ~= nil and (data.isdead == true or data.inlaststand == true)
        end,

        getNeeds = function(src)
            local data = meta(src)
            return data and { hunger = tonumber(data.hunger), thirst = tonumber(data.thirst), stress = tonumber(data.stress) } or nil
        end,

        -- Valores positivos dão mais fome e sede / Positive values add hunger and thirst
        varyNeeds = function(src, hunger, thirst)
            local p = player(src)
            if not p then return false end
            local function left(name, value)
                return math.max(0, math.min(100, (tonumber(p.PlayerData.metadata[name]) or 100) - value))
            end
            local food, water = left("hunger", hunger), left("thirst", thirst)
            p.Functions.SetMetaData("hunger", food)
            p.Functions.SetMetaData("thirst", water)
            TriggerClientEvent("hud:client:UpdateNeeds", src, food, water)
            return true
        end,

        registerUsableItem = function(item, cb)
            Core.Functions.CreateUseableItem(item, function(src, data) cb(src, data) end)
            return true
        end,

        -- Dinheiro / Money
        getMoney = function(src, acc)
            local p = player(src)
            return p and p.PlayerData.money[acc] or 0
        end,

        addMoney = function(src, amount, acc)
            local p = player(src)
            return p ~= nil and p.Functions.AddMoney(acc, amount, "framezero") ~= false
        end,

        removeMoney = function(src, amount, acc)
            local p = player(src)
            return p ~= nil and p.Functions.RemoveMoney(acc, amount, "framezero") == true
        end,

        -- Itens (qb-inventory e compatíveis)
        -- Items (qb-inventory and compatible)
        getItemCount = function(src, item)
            local p = player(src)
            if not p then return 0 end
            local total = 0
            for _, it in pairs(p.PlayerData.items or {}) do
                if it and it.name == item then total = total + (it.amount or it.count or 0) end
            end
            return total
        end,

        canCarry = function(src, item, amount)
            if framezero.IsStarted("qb-inventory") then
                local ok, can = pcall(function() return exports["qb-inventory"]:CanAddItem(src, item, amount) end)
                if ok then return can == true end
            end
            return player(src) ~= nil
        end,

        addItem = function(src, item, amount, metadata)
            local p = player(src)
            if not p then return false end
            local added = p.Functions.AddItem(item, amount, nil, metadata)
            if added and Core.Shared.Items[item] then
                TriggerClientEvent("inventory:client:ItemBox", src, Core.Shared.Items[item], "add", amount)
            end
            return added == true
        end,

        removeItem = function(src, item, amount)
            local p = player(src)
            if not p then return false end
            local removed = p.Functions.RemoveItem(item, amount)
            if removed and Core.Shared.Items[item] then
                TriggerClientEvent("inventory:client:ItemBox", src, Core.Shared.Items[item], "remove", amount)
            end
            return removed == true
        end,

        getInventory = function(src)
            local p = player(src)
            local list = {}
            for _, it in pairs(p and p.PlayerData.items or {}) do
                if it and it.name then
                    list[#list + 1] = {
                        name = it.name, label = it.label, amount = it.amount or it.count or 0,
                        slot = it.slot, metadata = it.info, weight = it.weight,
                    }
                end
            end
            return list
        end,

        getSlots = function(src)
            local p = player(src)
            return framezero.NormalizeSlots(p and p.PlayerData.items)
        end,

        addToSlot = function(src, item, amount, metadata, slot)
            local p = player(src)
            return p ~= nil and p.Functions.AddItem(item, amount, tonumber(slot), metadata) == true
        end,

        removeFromSlot = function(src, item, amount, slot)
            local p = player(src)
            return p ~= nil and p.Functions.RemoveItem(item, amount, tonumber(slot)) == true
        end,

        setMetadata = function(src, slot, metadata)
            local p = player(src)
            local items = p and p.PlayerData.items
            local entry = items and (items[tonumber(slot)] or items[tostring(slot)])
            if not entry then return false end
            entry.info = metadata
            p.Functions.SetPlayerData("items", items)
            return true
        end,

        openStash = function(src, id, weightKg, slots)
            exports["qb-inventory"]:OpenInventory(src, id, { maxweight = weightKg * 1000, slots = slots })
            return true
        end,

        getItemList = function() return Core.Shared.Items or {} end,

        getItemLabel = function(item)
            local data = Core.Shared.Items[item]
            return data and data.label or item
        end,

        getItemWeight = function(item)
            local data = Core.Shared.Items[item]
            return data and data.weight or 0
        end,

        -- Veículos (tabela player_vehicles)
        -- Vehicles (player_vehicles table)
        giveVehicle = function(id, model, plate, opts)
            local license = framezero.DB.Scalar("SELECT license FROM players WHERE citizenid = ?", { id })
            framezero.DB.Insert(
                "INSERT INTO player_vehicles (license, citizenid, vehicle, hash, mods, plate, garage, state) VALUES (?, ?, ?, ?, '{}', ?, ?, 1)",
                { license, id, model, GetHashKey(model), plate, opts.garage or Config.VehicleDefaults.Garage }
            )
            return true
        end,

        hasVehicle = function(id, model)
            return framezero.DB.Scalar("SELECT 1 FROM player_vehicles WHERE citizenid = ? AND vehicle = ? LIMIT 1", { id, model }) ~= nil
        end,

        plateExists = function(plate)
            return framezero.DB.Scalar("SELECT 1 FROM player_vehicles WHERE plate = ? LIMIT 1", { plate }) ~= nil
        end,

        getVehicleOwner = function(plate)
            return framezero.DB.Scalar("SELECT citizenid FROM player_vehicles WHERE plate = ? OR plate = ? LIMIT 1", { plate, ("%-8s"):format(plate) })
        end,

        transferVehicle = function(plate, from, to, toSrc)
            local license = toSrc and GetPlayerIdentifierByType(toSrc, "license") or nil
            local set, params = "`citizenid` = ?", { to }
            if license then set, params = set .. ", `license` = ?", { to, license } end
            for _, value in ipairs({ from, plate, ("%-8s"):format(plate) }) do params[#params + 1] = value end
            local rows = framezero.DB.Execute(("UPDATE `player_vehicles` SET %s WHERE `citizenid` = ? AND (`plate` = ? OR `plate` = ?)"):format(set), params)
            return (tonumber(rows) or 0) > 0
        end,

        getPlayerVehicles = function(_, id)
            local list = {}
            for _, row in ipairs(framezero.DB.Query("SELECT * FROM player_vehicles WHERE citizenid = ?", { id }) or {}) do
                list[#list + 1] = {
                    plate = tostring(row.plate), model = tostring(row.vehicle), props = framezero.DecodeJson(row.mods) or {},
                    garage = row.garage, stored = tonumber(row.state) == 1,
                }
            end
            return list
        end,

        -- Interface
        notify = function(src, kind, message, duration)
            TriggerClientEvent("QBCore:Notify", src, message, kind == "info" and "primary" or kind, duration)
        end,

        revive = function(src)
            TriggerClientEvent("hospital:client:Revive", src)
        end,
    }

    framezero.RegisterAdapter("framework", name, adapter)
    return adapter
end

build("qbcore", 20, "qb-core", function()
    local ok, core = pcall(function() return exports["qb-core"]:GetCoreObject() end)
    if ok and core then return core end
    -- QBCore antigo: objeto só pelo evento / Old QBCore: object only through the event
    TriggerEvent("QBCore:GetObject", function(obj) core = obj end)
    return core
end)

-- Qbox: prioridade maior, porque o qbx_core também responde como qb-core.
-- Qbox: higher priority: qbx_core also answers as qb-core.

local qbox = build("qbox", 40, "qbx_core", function()
    -- O Qbox mantém a API do jogador do QBCore pela camada de compatibilidade (qb-core)
    -- Qbox keeps the QBCore player API through the compatibility layer (qb-core)
    local ok, core = pcall(function() return exports["qb-core"]:GetCoreObject() end)
    return ok and core or nil
end)

qbox.hasPermission = function(src, permission)
    if IsPlayerAceAllowed(src, permission) then return true end
    local ok, has = pcall(function() return exports.qbx_core:HasGroup(src, permission) end)
    return ok and has == true
end

qbox.notify = function(src, kind, message, duration)
    exports.qbx_core:Notify(src, message, kind, duration)
end

qbox.setJob = function(src, job, grade)
    return qbox.setJobById(qbox.getId(src), job, grade)
end

qbox.setJobById = function(id, job, grade)
    local ok, added = pcall(function() return exports.qbx_core:AddPlayerToJob(id, job, grade) end)
    if not ok or added == false then return false end
    pcall(function() exports.qbx_core:SetPlayerPrimaryJob(id, job) end)
    return true
end

qbox.removeJob = function(id, job)
    local ok, removed = pcall(function() return exports.qbx_core:RemovePlayerFromJob(id, job) end)
    return ok and removed ~= false
end

qbox.registerUsableItem = function(item, cb)
    exports.qbx_core:CreateUseableItem(item, cb)
    return true
end
