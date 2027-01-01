--[[
    FRAMEZERO BRIDGE - FRAMEWORK ASX (AMERICASM) / ASX FRAMEWORK (AMERICASM)

    [PT] Adaptador do asx-core. As funções que mudam dados (dinheiro, emprego, itens) só são aceitas de
         resources confiáveis: coloque "framezero_bridge" em ASXConfig.trustedResources, no arquivo
         asx-core/shared/config.lua.
    [EN] Adapter for asx-core. Functions that change data (money, job, items) are only accepted from
         trusted resources: add "framezero_bridge" to ASXConfig.trustedResources, in the file
         asx-core/shared/config.lua.
]]
-- Chama um export do ASX e devolve: deu certo (boolean), valor ou motivo.
-- O ASX responde { ok, value, error }, "true, valor" ou só o valor; "busy" pede para tentar de novo.
-- Calls an ASX export and returns: success (boolean), value or reason.
-- ASX answers { ok, value, error }, "true, value" or just the value; "busy" asks to try again.
function framezero.Asx(resource, method, ...)
    if GetResourceState(resource) ~= "started" then return false, "not_started" end
    local args = table.pack(...)
    for attempt = 1, 3 do
        local called, first, second = pcall(function()
            return exports[resource][method](exports[resource], table.unpack(args, 1, args.n))
        end)
        if not called then
            framezero.Log("debug", "%s:%s → %s", resource, method, tostring(first))
            return false, tostring(first)
        end
        local ok, value = true, first
        if type(first) == "table" and type(first.ok) == "boolean" then
            ok = first.ok
            value = ok and first.value or first.error
        elseif type(first) == "boolean" then
            ok, value = first, second
        end
        if ok or value ~= "busy" or attempt == 3 then return ok, value end
        Wait(20)
    end
end

local function core(method, ...) return framezero.Asx("asx-core", method, ...) end

local ACCOUNTS = { cash = "cash", money = "cash", bank = "bank", dirty = "black_money" }

local function account(name) return ACCOUNTS[name or "cash"] or name end

local function player(src)
    local ok, data = core("GetPlayerData", tonumber(src))
    return ok and type(data) == "table" and data or nil
end

local function jobList()
    local ok, jobs = core("GetJobs")
    return ok and type(jobs) == "table" and jobs or {}
end

local usable = {}

framezero.RegisterAdapter("framework", "asx-core", {
    priority = 118,

    detect = function() return framezero.IsStarted("asx-core") end,

    init = function()
        AddEventHandler("asx:playerLoaded", function(src) framezero.Internal.PlayerLoaded(tonumber(src)) end)
        AddEventHandler("asx:playerLogout", function(src) framezero.Internal.PlayerUnloaded(tonumber(src)) end)
        AddEventHandler("playerDropped", function() framezero.Internal.PlayerUnloaded(tonumber(source)) end)
        -- Evento interno do asx-core: avisa a resource que registrou o item. Só vale vindo do servidor.
        -- Internal asx-core event: tells the resource that registered the item. Only valid from the server.
        AddEventHandler("asx:internal:useItem", function(owner, src, item, data)
            if owner ~= framezero.Resource or (source ~= nil and source ~= 0 and source ~= "") then return end
            if usable[item] then usable[item](src, data or { name = item }) end
        end)
        return true
    end,

    -- Jogador / Player
    getId = function(src)
        local p = player(src)
        return p and p.citizenid and tostring(p.citizenid) or nil
    end,

    getSource = function(id)
        local ok, p = core("GetPlayerByCitizenId", tostring(id))
        if not ok then return nil end
        return tonumber(type(p) == "table" and p.source or p)
    end,

    getPlayers = function()
        local list = {}
        local ok, all = core("GetPlayers")
        for _, p in pairs(ok and type(all) == "table" and all or {}) do
            list[#list + 1] = tonumber(type(p) == "table" and p.source or p)
        end
        return list
    end,

    getName = function(src)
        local p = player(src)
        if not p then return nil end
        local full = framezero.Trim(("%s %s"):format(p.firstname or "", p.lastname or ""))
        return full ~= "" and full or p.name
    end,

    getGender = function(src)
        local p = player(src)
        local sex = tostring(p and p.sex or ""):lower()
        return (sex == "f" or sex == "female") and "Female" or "Male"
    end,

    isDead = function(src)
        local state = Player(src).state
        return state ~= nil and state["player:downed"] ~= nil and state["player:downed"] ~= false
    end,

    hasPermission = function(src, permission)
        if IsPlayerAceAllowed(src, permission) then return true end
        if (core("HasGroup", src, permission)) or (core("IsAllowed", src, permission)) then return true end
        local p = player(src)
        return p ~= nil and type(p.job) == "table" and p.job.name == permission
    end,

    -- Emprego / Job
    getJob = function(src)
        local p = player(src)
        local job = p and p.job
        if type(job) ~= "table" then return nil end
        return {
            name = job.name or "unemployed",
            label = job.label or job.name or "unemployed",
            grade = tonumber(job.grade) or 0,
            gradeLabel = job.grade_label or job.grade_name or "",
            isboss = job.is_boss == true,
            onDuty = job.onduty ~= false,
        }
    end,

    setJob = function(src, job, grade) return (core("SetJob", src, job, grade)) end,
    setJobById = function(id, job, grade) return (core("SetJobByCitizenId", id, job, grade)) end,
    setDuty = function(src, onDuty) return (core("SetDuty", src, onDuty)) end,

    getJobDefinition = function(name)
        local def = jobList()[name]
        if not def then return nil end
        local grades = {}
        for _, g in pairs(def.grades or {}) do
            local n = tonumber(g.grade)
            if n then grades[n] = { name = g.label or g.name or tostring(n), isboss = g.is_boss == true } end
        end
        return { name = name, label = def.label or name, grades = grades }
    end,

    getAllJobs = function()
        local out = {}
        for name, def in pairs(jobList()) do
            local boss = false
            for _, g in pairs(def.grades or {}) do boss = boss or g.is_boss == true end
            out[#out + 1] = { name = name, label = def.label or name, boss = boss }
        end
        return out
    end,

    -- Dinheiro / Money
    getMoney = function(src, acc)
        local ok, value = core("GetMoney", src, account(acc))
        return ok and tonumber(value) or 0
    end,

    addMoney = function(src, amount, acc, reason) return (core("AddMoney", src, account(acc), amount, reason or "framezero")) end,
    removeMoney = function(src, amount, acc, reason) return (core("RemoveMoney", src, account(acc), amount, reason or "framezero")) end,

    -- Fome e sede (asx-needs) / Hunger and thirst (asx-needs)
    getNeeds = function(src)
        local ok, needs = framezero.Asx("asx-needs", "GetNeeds", src)
        if not ok or type(needs) ~= "table" then return nil end
        return { hunger = tonumber(needs.hunger), thirst = tonumber(needs.thirst), stress = tonumber(needs.stress) }
    end,

    varyNeeds = function(src, hunger, thirst)
        local done = false
        for need, value in pairs({ hunger = hunger, thirst = thirst }) do
            if value ~= 0 then done = (framezero.Asx("asx-needs", "AddNeed", src, need, -value)) or done end
        end
        return done
    end,

    -- Itens usáveis, aviso e cura / Usable items, notification and revive
    registerUsableItem = function(item, cb)
        usable[item] = cb
        return (core("RegisterUsableItem", item))
    end,

    notify = function(src, kind, message, duration)
        framezero.Adapters.framework.americasm.notify(src, kind, message, duration)
    end,

    revive = function(src, health)
        return type(RevivePlayer) == "function" and RevivePlayer(src, (tonumber(health) or 200) + 0.0) == true
    end,
})
