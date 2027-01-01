--[[
    FRAMEZERO BRIDGE - CAIXA DAS EMPRESAS / COMPANY ACCOUNTS

    [PT] Dinheiro das empresas e facções. Usa o zexframework, o asx-core ou, no ESX, o esx_addonaccount.
         Sem nenhum deles, usa a tabela society_money do banco, se ela existir.
    [EN] Money of companies and gangs. Uses zexframework, asx-core or, on ESX, esx_addonaccount. Without
         any of them, it uses the society_money database table, if it exists.
]]
framezero.Society = {}

local function nameOf(society)
    return type(society) == "string" and (society:gsub("^society_", "")) or ""
end

-- Conta compartilhada do ESX (resposta por callback, com limite de 3 s)
-- ESX shared account (answer through a callback, limited to 3 s)
local function esxAccount(name)
    local p, done = promise.new(), false
    local function finish(value)
        if done then return end
        done = true
        p:resolve(value or false)
    end
    TriggerEvent("esx_addonaccount:getSharedAccount", "society_" .. name, finish)
    SetTimeout(3000, finish)
    return Citizen.Await(p) or nil
end

-- A tabela é conferida antes de usar, e a resposta vale por 60 s
-- The table is checked before use, and the answer is kept for 60 s
local exists, checkedAt
local function hasTable()
    local now = GetGameTimer()
    if exists == nil or now - checkedAt > 60000 then
        exists, checkedAt = framezero.DB.TableExists("society_money"), now
    end
    return exists
end

local PROVIDERS = {
    {
        resource = "zexframework",
        get = function(name) return exports.zexframework:GetSocietyMoney(name) end,
        add = function(name, amount, reason) return (exports.zexframework:AddSocietyMoney(name, amount, reason)) == true end,
        remove = function(name, amount, reason) return (exports.zexframework:RemoveSocietyMoney(name, amount, reason)) == true end,
    },
    {
        resource = "asx-core",
        get = function(name) local ok, value = framezero.Asx("asx-core", "GetSocietyMoney", name) return ok and value or 0 end,
        add = function(name, amount, reason) return (framezero.Asx("asx-core", "AddSocietyMoney", name, amount, reason)) end,
        remove = function(name, amount, reason) return (framezero.Asx("asx-core", "RemoveSocietyMoney", name, amount, reason)) end,
    },
    {
        resource = "esx_addonaccount",
        get = function(name) local account = esxAccount(name) return account and account.money or 0 end,
        add = function(name, amount)
            local account = esxAccount(name)
            if not account or not account.addMoney then return false end
            account.addMoney(amount)
            return true
        end,
        remove = function(name, amount)
            local account = esxAccount(name)
            if not account or not account.removeMoney then return false end
            account.removeMoney(amount)
            return true
        end,
    },
}

local TABLE = {
    get = function(name)
        return hasTable() and framezero.DB.Scalar("SELECT money FROM society_money WHERE society = ? LIMIT 1", { name }) or 0
    end,
    add = function(name, amount)
        if not hasTable() then return false end
        local rows = framezero.DB.Update("INSERT INTO society_money (society, money) VALUES (?, ?) ON DUPLICATE KEY UPDATE money = money + VALUES(money)", { name, amount })
        return (tonumber(rows) or 0) > 0
    end,
    remove = function(name, amount)
        if not hasTable() then return false end
        local rows = framezero.DB.Update("UPDATE society_money SET money = money - ? WHERE society = ? AND money >= ?", { amount, name, amount })
        return (tonumber(rows) or 0) > 0
    end,
}

-- Com um sistema iniciado, a resposta dele é a que vale, mesmo que recuse
-- With a system started, its answer is the one that counts, even when it refuses
local function provider()
    for _, p in ipairs(PROVIDERS) do
        if framezero.IsStarted(p.resource) then return p end
    end
    return TABLE
end

function framezero.Society.GetMoney(society)
    local name = nameOf(society)
    if name == "" then return 0 end
    return tonumber(framezero.SafeCall(function() return provider().get(name) end, 0)) or 0
end

function framezero.Society.AddMoney(society, amount, reason)
    local name = nameOf(society)
    amount = framezero.PositiveInt(amount)
    if name == "" or not amount then return false end
    return framezero.SafeCall(function() return provider().add(name, amount, tostring(reason or "Framezero")) end, false) == true
end

-- Uma retirada por empresa de cada vez: a conferência do saldo e a retirada não se misturam
-- One withdrawal per company at a time: the balance check and the withdrawal never interleave
local removing = {}

function framezero.Society.RemoveMoney(society, amount, reason)
    local name = nameOf(society)
    amount = framezero.PositiveInt(amount)
    if name == "" or not amount then return false end

    local deadline = GetGameTimer() + 5000
    while removing[name] do
        if GetGameTimer() > deadline then return false end
        Wait(0)
    end
    removing[name] = true
    local ok, removed = pcall(function()
        if framezero.Society.GetMoney(name) < amount then return false end
        return provider().remove(name, amount, tostring(reason or "Framezero"))
    end)
    removing[name] = nil
    if not ok then framezero.Log("error", "Society.RemoveMoney: %s", tostring(removed)) end
    return ok and removed == true
end
