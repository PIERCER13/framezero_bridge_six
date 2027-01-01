--[[
    FRAMEZERO BRIDGE - FRAMEWORK ZEXFRAMEWORK (ZEXM) / ZEXFRAMEWORK FRAMEWORK (ZEXM)

    [PT] Adaptador do zexframework: jogadores, identidade, dinheiro, empregos, chefia, fome e sede, morte,
         aviso na tela, inventário e itens usáveis.
    [EN] Adapter for zexframework: players, identity, money, jobs, boss, hunger and thirst, death,
         on-screen notification, inventory and usable items.
]]
local function zex()
    return exports.zexframework
end

local safe = framezero.SafeCall

local function mapNotifyKind(kind)
    kind = framezero.NotifyType(kind)
    if kind == "success" then return "success" end
    if kind == "error" then return "error" end
    if kind == "warning" then return "info" end
    return "info"
end

local function msToSec(duration)
    local n = tonumber(duration) or 4000
    if n > 60 then n = math.floor((n + 500) / 1000) end
    return math.max(1, math.min(20, math.floor(n)))
end

local function normalizeItems(inv)
    local raw = type(inv) == "table" and (inv.items or inv) or {}
    local list = {}
    for key, it in pairs(raw) do
        if type(it) == "table" and it.name then
            list[#list + 1] = {
                name = it.name,
                label = it.label or it.name,
                amount = tonumber(it.count or it.amount) or 0,
                slot = it.slot or key,
                metadata = it.data or it.metadata or {},
                weight = tonumber(it.weight) or 0,
            }
        end
    end
    return list
end

framezero.RegisterAdapter("framework", "zexframework", {
    priority = 120,

    detect = function()
        return framezero.IsStarted("zexframework")
    end,

    init = function()
        AddEventHandler("zex:playerLoaded", function(src)
            if src then framezero.Internal.PlayerLoaded(tonumber(src)) end
        end)
        AddEventHandler("zex:playerDropped", function(src)
            if src then framezero.Internal.PlayerUnloaded(tonumber(src)) end
        end)
        AddEventHandler("playerDropped", function()
            if source then framezero.Internal.PlayerUnloaded(tonumber(source)) end
        end)
        return true
    end,

    -- Jogador / Player
    getId = function(src)
        local data = safe(function() return zex():GetPlayerData(src) end)
        if type(data) == "table" then
            if data.characterId then return tostring(data.characterId) end
            if data.identifier and data.identifier ~= "" then return tostring(data.identifier) end
        end
        if type(GetPlayerIdentifierByType) == "function" then
            local lic = GetPlayerIdentifierByType(src, "license")
            if lic and lic ~= "" then return lic end
        end
        return tostring(src)
    end,

    getSource = function(id)
        local num = tonumber(id)
        if num then
            local p = safe(function() return zex():GetPlayerByCharacterId(num) end)
            if type(p) == "table" and p.source then return tonumber(p.source) end
        end
        local byIdent = safe(function() return zex():GetPlayerByIdentifier(tostring(id)) end)
        if type(byIdent) == "table" and byIdent.source then return tonumber(byIdent.source) end
        local want = tostring(id)
        for _, sid in ipairs(GetPlayers() or {}) do
            local s = tonumber(sid)
            if s then
                local d = safe(function() return zex():GetPlayerData(s) end)
                if type(d) == "table" and (tostring(d.characterId) == want or tostring(d.identifier) == want) then
                    return s
                end
            end
        end
        return nil
    end,

    getPlayers = function()
        local list = {}
        local raw = safe(function() return zex():GetPlayers() end)
        if type(raw) == "table" and #raw > 0 then
            for _, p in ipairs(raw) do
                if type(p) == "number" then
                    list[#list + 1] = p
                elseif type(p) == "table" and p.source then
                    list[#list + 1] = tonumber(p.source)
                end
            end
            if #list > 0 then return list end
        end
        for _, src in ipairs(GetPlayers() or {}) do
            list[#list + 1] = tonumber(src)
        end
        return list
    end,

    getName = function(src)
        local id = safe(function() return zex():GetIdentity(src) end)
        if type(id) == "table" and (id.firstname or id.lastname) then
            local full = framezero.Trim(("%s %s"):format(id.firstname or "", id.lastname or ""))
            if full ~= "" then return full end
        end
        local d = safe(function() return zex():GetPlayerData(src) end)
        if type(d) == "table" and d.name and d.name ~= "" then return tostring(d.name) end
        return GetPlayerName(src)
    end,

    getGender = function(src)
        local id = safe(function() return zex():GetIdentity(src) end)
        if type(id) == "table" and id.sex then
            local s = tostring(id.sex):lower()
            if s == "f" or s == "female" or s == "feminino" then return "Female" end
        end
        return "Male"
    end,

    isDead = function(src)
        return safe(function() return zex():IsDead(src) == true end, false)
    end,

    hasPermission = function(src, permission)
        if IsPlayerAceAllowed(src, permission) then return true end
        if safe(function() return zex():HasGroup(src, permission) == true end, false) then return true end
        if safe(function() return zex():HasJob(src, permission) == true end, false) then return true end
        if safe(function() return zex():HasAccess(src, { permission }) == true end, false) then return true end
        return false
    end,

    getJob = function(src)
        local job = safe(function() return zex():GetJob(src) end)
        if type(job) ~= "table" then return nil end
        return {
            name = job.name or "unemployed",
            label = job.label or job.name or "Desempregado",
            grade = tonumber(job.grade) or 0,
            gradeLabel = job.gradeLabel or job.grade_label or "",
            isboss = job.isBoss == true or safe(function() return zex():IsBoss(src) == true end, false),
            onDuty = job.duty ~= false,
        }
    end,

    setJob = function(src, job, grade)
        return safe(function() return zex():SetJob(src, job, tonumber(grade) or 0) == true end, false)
    end,

    -- id: identificador da conta ("license:..."). O número do personagem só serve com ele no servidor.
    -- id: the account identifier ("license:..."). The character number only works while they are online.
    setJobById = function(id, job, grade)
        return safe(function() return zex():SetJobByIdentifier(tostring(id), job, tonumber(grade) or 0) == true end, false)
    end,

    setDuty = function(src, onDuty)
        return safe(function() return zex():GetPlayer(src).setDuty(onDuty == true) == true end, false)
    end,

    getJobDefinition = function(name)
        local def = safe(function() return zex():GetJobs() end, {})[name]
        if not def then return nil end
        local grades = {}
        for n, g in pairs(def.grades or {}) do
            grades[tonumber(n) or 0] = { name = g.label or g.name or tostring(n), isboss = g.boss == true }
        end
        return { name = name, label = def.label or name, grades = grades }
    end,

    getAllJobs = function()
        local out = {}
        for name, def in pairs(safe(function() return zex():GetJobs() end, {})) do
            local boss = false
            for _, g in pairs(def.grades or {}) do boss = boss or g.boss == true end
            out[#out + 1] = { name = name, label = def.label or name, boss = boss }
        end
        return out
    end,

    onDutyCount = function(name)
        return tonumber(safe(function() return (zex():GetOnDuty(name)) end))
    end,

    getGang = function(src)
        local meta = safe(function() return zex():GetMeta(src, "gang") end)
        if type(meta) == "table" and meta.name then
            return {
                name = meta.name,
                label = meta.label or meta.name,
                grade = tonumber(meta.grade) or 0,
                gradeLabel = meta.gradeLabel or "",
            }
        end
        return nil
    end,

    -- Dinheiro / Money
    getMoney = function(src, acc)
        if acc == "cash" or acc == "money" then
            return tonumber(safe(function() return zex():GetMoney(src) end, 0)) or 0
        end
        return tonumber(safe(function() return zex():GetAccountMoney(src, acc) end, 0)) or 0
    end,

    addMoney = function(src, amount, acc, reason)
        reason = reason or "framezero"
        if acc == "cash" or acc == "money" then
            return safe(function() return zex():AddMoney(src, amount, reason) == true end, false)
        end
        return safe(function() return zex():AddAccountMoney(src, acc, amount, reason) == true end, false)
    end,

    removeMoney = function(src, amount, acc, reason)
        reason = reason or "framezero"
        if acc == "cash" or acc == "money" then
            return safe(function() return zex():RemoveMoney(src, amount, reason) == true end, false)
        end
        return safe(function() return zex():RemoveAccountMoney(src, acc, amount, reason) == true end, false)
    end,

    -- Necessidades / Needs (fome & sede nativas do zexframework)
    getNeeds = function(src)
        local st = safe(function() return zex():GetStatuses(src) end)
        if type(st) == "table" then
            return { hunger = tonumber(st.hunger) or 100, thirst = tonumber(st.thirst) or 100 }
        end
        return nil
    end,

    varyNeeds = function(src, hunger, thirst)
        local ok = false
        if tonumber(hunger) and hunger ~= 0 then
            if hunger > 0 then
                ok = safe(function() return zex():RemoveStatus(src, "hunger", hunger) == true end, false) or ok
            else
                ok = safe(function() return zex():AddStatus(src, "hunger", math.abs(hunger)) == true end, false) or ok
            end
        end
        if tonumber(thirst) and thirst ~= 0 then
            if thirst > 0 then
                ok = safe(function() return zex():RemoveStatus(src, "thirst", thirst) == true end, false) or ok
            else
                ok = safe(function() return zex():AddStatus(src, "thirst", math.abs(thirst)) == true end, false) or ok
            end
        end
        return ok
    end,

    -- Inventário embutido do zexframework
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
        return safe(function() return zex():RemoveItem(src, item, amount, slot) == true end, false)
    end,

    getInventory = function(src)
        return normalizeItems(safe(function() return zex():GetInventory(src) end, {}))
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

    registerUsableItem = function(item, cb)
        return safe(function()
            return zex():RegisterUsableItem(item, function(src, it)
                cb(src, it)
            end) == true
        end, false)
    end,

    revive = function(src, health)
        return safe(function() return zex():Revive(src, nil, tonumber(health) or 200) ~= false end, false)
    end,

    notify = function(src, kind, message, duration)
        safe(function()
            zex():Notify(src, tostring(message or ""), mapNotifyKind(kind), msToSec(duration))
        end)
    end,
})
