--[[
    FRAMEZERO BRIDGE - FRAMEWORK ESX / ESX FRAMEWORK

    [PT] Adaptador do es_extended.
    [EN] Adapter for es_extended.
]]
local ESX
local ACCOUNTS = { cash = "money", bank = "bank", dirty = "black_money" }

local function player(src)
    return ESX and ESX.GetPlayerFromId(src)
end

local function account(name)
    return ACCOUNTS[name] or name
end

local function jobTable()
    return (ESX.GetJobs and ESX.GetJobs()) or ESX.Jobs or {}
end

-- No ESX o chefe é o grau chamado "boss" ou, sem ele, o maior grau.
-- In ESX the boss is the grade named "boss" or, without it, the highest grade.
local function topGrade(def)
    local top = -1
    for k in pairs(def and def.grades or {}) do top = math.max(top, tonumber(k) or 0) end
    return top
end

framezero.RegisterAdapter("framework", "esx", {
    priority = 30,

    detect = function()
        return framezero.IsStarted("es_extended")
    end,

    init = function()
        local ok, shared = pcall(function() return exports["es_extended"]:getSharedObject() end)
        ESX = ok and shared or nil
        if not ESX then TriggerEvent("esx:getSharedObject", function(obj) ESX = obj end) end

        AddEventHandler("esx:playerLoaded", function(src) framezero.Internal.PlayerLoaded(src) end)
        AddEventHandler("esx:playerDropped", function(src) framezero.Internal.PlayerUnloaded(src) end)
        return ESX ~= nil
    end,

    -- Jogador / Player
    getId = function(src)
        local p = player(src)
        return p and p.identifier
    end,

    getSource = function(id)
        local p = ESX.GetPlayerFromIdentifier and ESX.GetPlayerFromIdentifier(id)
        if p then return p.source end
        for _, src in ipairs(ESX.GetPlayers()) do
            local xp = ESX.GetPlayerFromId(src)
            if xp and xp.identifier == id then return src end
        end
    end,

    getPlayers = function()
        local list = {}
        if ESX.GetExtendedPlayers then
            for _, p in pairs(ESX.GetExtendedPlayers()) do list[#list + 1] = p.source end
        else
            for _, src in ipairs(ESX.GetPlayers()) do list[#list + 1] = src end
        end
        return list
    end,

    getName = function(src)
        local p = player(src)
        if not p then return nil end
        return (p.getName and p.getName()) or p.get("firstName") or GetPlayerName(src)
    end,

    hasPermission = function(src, permission)
        local p = player(src)
        if not p then return false end
        if p.getGroup and p.getGroup() == permission then return true end
        return p.job ~= nil and p.job.name == permission
    end,

    getJob = function(src)
        local p = player(src)
        if not p or not p.job then return nil end
        return {
            name = p.job.name,
            label = p.job.label,
            grade = p.job.grade,
            gradeLabel = p.job.grade_label,
            onDuty = p.job.onDuty ~= false,
        }
    end,

    isBoss = function(src, name)
        local p = player(src)
        local job = p and p.job
        if not job or job.name ~= name then return false end
        local top = topGrade(jobTable()[name])
        return job.grade_name == "boss" or (top >= 0 and (tonumber(job.grade) or 0) >= top)
    end,

    setDuty = function(src, onDuty)
        local p = player(src)
        if not p or not p.setJobDuty then return false end
        p.setJobDuty(onDuty)
        return true
    end,

    setJob = function(src, name, grade)
        local p = player(src)
        if not p or not p.setJob then return false end
        p.setJob(name, grade)
        return true
    end,

    setJobById = function(id, name, grade)
        if not framezero.DB.TableExists("users") then return false end
        local rows = framezero.DB.Execute("UPDATE `users` SET `job` = ?, `job_grade` = ? WHERE `identifier` = ?", { name, grade, id })
        return (tonumber(rows) or 0) > 0
    end,

    getJobDefinition = function(name)
        local def = jobTable()[name]
        if not def then return nil end
        local top, grades = topGrade(def), {}
        for k, g in pairs(def.grades or {}) do
            local n = tonumber(k)
            if n then grades[n] = { name = g.label or g.name or tostring(n), isboss = g.name == "boss" or n == top } end
        end
        return { name = name, label = def.label or name, grades = grades }
    end,

    getAllJobs = function()
        local out = {}
        for name, def in pairs(jobTable()) do
            out[#out + 1] = { name = name, label = def.label or name, boss = name ~= "unemployed" }
        end
        return out
    end,

    -- Membros que não estão no servidor: { cid, name, grade } / Members who are offline: { cid, name, grade }
    getOfflineMembers = function(name)
        local out = {}
        if not framezero.DB.TableExists("users") then return out end
        for _, r in ipairs(framezero.DB.Query("SELECT identifier, firstname, lastname, job_grade FROM `users` WHERE `job` = ?", { name }) or {}) do
            out[#out + 1] = {
                cid = tostring(r.identifier), grade = tonumber(r.job_grade) or 0,
                name = framezero.Trim((r.firstname or "") .. " " .. (r.lastname or "")),
            }
        end
        return out
    end,

    getGender = function(src)
        local p = player(src)
        local sex = p and p.get and p.get("sex")
        return (sex == "f" or sex == "female" or sex == 1) and "Female" or "Male"
    end,

    -- esx_status guarda a saciedade de 0 a 1000000 / esx_status keeps satiety from 0 to 1000000
    varyNeeds = function(src, hunger, thirst)
        for status, value in pairs({ hunger = hunger, thirst = thirst }) do
            if value ~= 0 then
                TriggerClientEvent(value > 0 and "esx_status:remove" or "esx_status:add", src, status, math.floor(math.abs(value) * 10000))
            end
        end
        return true
    end,

    registerUsableItem = function(item, cb)
        ESX.RegisterUsableItem(item, function(src, _, data) cb(src, data) end)
        return true
    end,

    -- Dinheiro
    -- ESX antigo (1.1/1.2) guarda a carteira fora das contas: usa getMoney/addMoney nesse caso
    -- Money
    -- Old ESX (1.1/1.2) keeps the wallet outside the accounts: uses getMoney/addMoney in that case
    getMoney = function(src, acc)
        local p = player(src)
        if not p then return 0 end
        local data = p.getAccount(account(acc))
        if data then return data.money end
        if acc == "cash" and p.getMoney then return p.getMoney() end
        return 0
    end,

    addMoney = function(src, amount, acc)
        local p = player(src)
        if not p then return false end
        if not p.getAccount(account(acc)) and acc == "cash" and p.addMoney then
            p.addMoney(amount)
            return true
        end
        p.addAccountMoney(account(acc), amount)
        return true
    end,

    removeMoney = function(src, amount, acc)
        local p = player(src)
        if not p then return false end
        local data = p.getAccount(account(acc))
        if not data and acc == "cash" and p.getMoney then
            if p.getMoney() < amount then return false end
            p.removeMoney(amount)
            return true
        end
        if not data or data.money < amount then return false end
        p.removeAccountMoney(account(acc), amount)
        return true
    end,

    -- Itens (inventário padrão do ESX)
    -- Items (default ESX inventory)
    getItemCount = function(src, item)
        local p = player(src)
        local data = p and p.getInventoryItem(item)
        return data and data.count or 0
    end,

    canCarry = function(src, item, amount)
        local p = player(src)
        return p ~= nil and (not p.canCarryItem or p.canCarryItem(item, amount))
    end,

    addItem = function(src, item, amount, metadata)
        local p = player(src)
        if not p or (p.canCarryItem and not p.canCarryItem(item, amount)) then return false end
        p.addInventoryItem(item, amount, metadata)
        return true
    end,

    removeItem = function(src, item, amount)
        local p = player(src)
        local data = p and p.getInventoryItem(item)
        if not data or data.count < amount then return false end
        p.removeInventoryItem(item, amount)
        return true
    end,

    getInventory = function(src)
        local p = player(src)
        local list = {}
        for _, it in pairs(p and p.getInventory() or {}) do
            local amount = it.count or it.amount or 0
            if amount > 0 then
                list[#list + 1] = { name = it.name, label = it.label, amount = amount, weight = it.weight }
            end
        end
        return list
    end,

    getItemLabel = function(item)
        if ESX.GetItemLabel then return ESX.GetItemLabel(item) or item end
        return (ESX.Items and ESX.Items[item] and ESX.Items[item].label) or item
    end,

    getItemWeight = function(item)
        return ESX.Items and ESX.Items[item] and ESX.Items[item].weight or 0
    end,

    -- Veículos (tabela owned_vehicles)
    -- Vehicles (owned_vehicles table)
    giveVehicle = function(id, model, plate, opts)
        framezero.DB.Insert("INSERT INTO owned_vehicles (owner, plate, vehicle, type, stored) VALUES (?, ?, ?, ?, 1)", {
            id, plate, json.encode({ model = GetHashKey(model), plate = plate }), opts.type or Config.VehicleDefaults.Type,
        })
        return true
    end,

    hasVehicle = function(id, model)
        local hash = GetHashKey(model)
        for _, row in ipairs(framezero.DB.Query("SELECT vehicle FROM owned_vehicles WHERE owner = ?", { id }) or {}) do
            local data = json.decode(row.vehicle or "{}") or {}
            if data.model == hash then return true end
        end
        return false
    end,

    plateExists = function(plate)
        return framezero.DB.Scalar("SELECT 1 FROM owned_vehicles WHERE plate = ? LIMIT 1", { plate }) ~= nil
    end,

    getVehicleOwner = function(plate)
        return framezero.DB.Scalar("SELECT owner FROM owned_vehicles WHERE plate = ? OR plate = ? LIMIT 1", { plate, ("%-8s"):format(plate) })
    end,

    transferVehicle = function(plate, from, to)
        local rows = framezero.DB.Execute("UPDATE `owned_vehicles` SET `owner` = ? WHERE `owner` = ? AND (`plate` = ? OR `plate` = ?)",
            { to, from, plate, ("%-8s"):format(plate) })
        return (tonumber(rows) or 0) > 0
    end,

    getPlayerVehicles = function(_, id)
        local list = {}
        for _, row in ipairs(framezero.DB.Query("SELECT * FROM owned_vehicles WHERE owner = ?", { id }) or {}) do
            local props = framezero.DecodeJson(row.vehicle) or {}
            list[#list + 1] = {
                plate = tostring(row.plate), model = tostring(props.model or ""), props = props,
                garage = row.parking or row.garage, stored = row.stored == 1 or row.stored == true,
            }
        end
        return list
    end,

    -- Interface
    notify = function(src, kind, message, duration)
        TriggerClientEvent("esx:showNotification", src, message, kind == "warning" and "info" or kind, duration)
    end,

    revive = function(src)
        TriggerClientEvent("esx_ambulancejob:revive", src)
    end,
})
