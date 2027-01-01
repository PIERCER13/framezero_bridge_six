--[[
    FRAMEZERO BRIDGE - TRANSFERÊNCIA E DINHEIRO COMPARTILHADO / TRANSFER & SHARED MONEY

    [PT] Dinheiro de emprego e facção, e transferência segura entre contas. As bases não têm uma transação
         única entre sistemas diferentes: a bridge trava as contas, debita, credita e, se o crédito
         falhar, devolve o valor. Se até a devolução falhar, grava um erro no log para conferir.
    [EN] Job and gang money, and safe transfers between accounts. The bases have no single transaction
         across different systems: the bridge locks the accounts, debits, credits and, if the credit
         fails, returns the amount. If even the return fails, it logs an error to be checked.
]]
framezero.SharedMoney = {}
framezero.Transfer = {}

local Shared = framezero.SharedMoney

local function validReason(reason)
    return type(reason) == "string" and framezero.Trim(reason) ~= ""
end

local function societyKey(kind, id)
    id = tostring(id or "")
    if id == "" then return nil end
    if kind == "gang" then return "gang_" .. id end
    return id
end

function Shared.Get(kind, id, account)
    if kind ~= "job" and kind ~= "gang" then return 0 end
    account = account or "bank"
    if account ~= "bank" then return 0 end
    local key = societyKey(kind, id)
    return key and framezero.Society.GetMoney(key) or 0
end

function Shared.Add(kind, id, amount, reason, account)
    if kind ~= "job" and kind ~= "gang" then return false end
    if not validReason(reason) then
        framezero.Log("warn", "AddSharedMoney recusado: 'reason' é obrigatório.")
        return false
    end
    amount = framezero.PositiveInt(amount)
    if not amount then return false end
    account = account or "bank"
    local ok
    if account == "bank" then
        local key = societyKey(kind, id)
        ok = key and framezero.Society.AddMoney(key, amount, reason) or false
    end
    if ok then
        framezero.Ledger.Record({ owner = kind, id = id, account = account }, amount, Shared.Get(kind, id, account), reason, GetInvokingResource())
    end
    return ok == true
end

function Shared.Remove(kind, id, amount, reason, account)
    if kind ~= "job" and kind ~= "gang" then return false end
    if not validReason(reason) then
        framezero.Log("warn", "RemoveSharedMoney recusado: 'reason' é obrigatório.")
        return false
    end
    amount = framezero.PositiveInt(amount)
    if not amount then return false end
    account = account or "bank"
    local ok
    if account == "bank" then
        local key = societyKey(kind, id)
        ok = key and framezero.Society.RemoveMoney(key, amount, reason) or false
    end
    if ok then
        framezero.Ledger.Record({ owner = kind, id = id, account = account }, -amount, Shared.Get(kind, id, account), reason, GetInvokingResource())
    end
    return ok == true
end

-- Pontas da transferência / Transfer endpoints

local function endpoint(ref)
    if type(ref) ~= "table" then return nil end
    local account = tostring(ref.account or "bank")

    if ref.source then
        local src = tonumber(ref.source)
        if not src or GetPlayerName(src) == nil then return nil end
        local fw = framezero.Active.framework
        if not fw then return nil end
        if account == "bank" then
            return {
                key = "p:" .. src .. ":bank",
                get = function() return framezero.Banking.GetBalance(src) end,
                add = function(n, why) return framezero.Banking.AddMoney(src, n, why) == true end,
                remove = function(n, why) return framezero.Banking.RemoveMoney(src, n, why) == true end,
            }
        end
        return {
            key = "p:" .. src .. ":" .. account,
            get = function() return tonumber(fw.getMoney and fw.getMoney(src, account)) or 0 end,
            add = function(n, why) return fw.addMoney and fw.addMoney(src, n, account, why) == true end,
            remove = function(n, why) return fw.removeMoney and fw.removeMoney(src, n, account, why) == true end,
        }
    end

    if (ref.owner == "job" or ref.owner == "gang") and ref.id ~= nil then
        return {
            key = ref.owner .. ":" .. tostring(ref.id) .. ":" .. account,
            get = function() return Shared.Get(ref.owner, ref.id, account) end,
            add = function(n, why) return Shared.Add(ref.owner, ref.id, n, why, account) end,
            remove = function(n, why) return Shared.Remove(ref.owner, ref.id, n, why, account) end,
            shared = true,
        }
    end
    return nil
end

local locks = {}

local function withLocks(keys, fn)
    table.sort(keys)
    local deadline = GetGameTimer() + 5000
    while true do
        local busy = false
        for _, k in ipairs(keys) do if locks[k] then busy = true break end end
        if not busy then break end
        if GetGameTimer() > deadline then return false, "lock_timeout" end
        Wait(0)
    end
    for _, k in ipairs(keys) do locks[k] = true end
    local ok, res = pcall(fn)
    for _, k in ipairs(keys) do locks[k] = nil end
    if not ok then
        framezero.Log("error", "TransferMoney: %s", tostring(res))
        return false, "error"
    end
    return res
end

-- from/to: referência de conta (ver ledger.lua). Retorna true/false.
-- from/to: account reference (see ledger.lua). Returns true/false.
function framezero.Transfer.Money(from, to, amount, reason, fee)
    if not validReason(reason) then
        framezero.Log("warn", "TransferMoney recusado: 'reason' é obrigatório.")
        return false
    end
    amount = framezero.PositiveInt(amount)
    if not amount then return false end
    fee = math.max(0, math.floor(tonumber(fee) or 0))
    if Config.MaxMoneyPerCall and Config.MaxMoneyPerCall > 0 and amount > Config.MaxMoneyPerCall then
        framezero.Log("warn", "TransferMoney abortado: quantia %s excede Config.MaxMoneyPerCall (%s)", amount, Config.MaxMoneyPerCall)
        return false
    end

    local a, b = endpoint(from), endpoint(to)
    if not a or not b or a.key == b.key then return false end
    local total = amount + fee
    local actor = GetInvokingResource()

    local result = withLocks({ a.key, b.key }, function()
        if (tonumber(a.get()) or 0) < total then return false end
        if not a.remove(total, reason) then return false end
        if not b.add(amount, reason) then
            if not a.add(total, "rollback: " .. reason) then
                framezero.Log("error", "TransferMoney: ROLLBACK FALHOU (%s -> %s, %s). Conferir manualmente.", a.key, b.key, total)
                framezero.Ledger.Record(from, 0, nil, "ROLLBACK_FAILED: " .. reason, actor)
            end
            return false
        end
        return true
    end)

    -- contas compartilhadas já gravam o próprio ledger em Shared.Add/Remove / shared accounts already write their own ledger in Shared.Add/Remove
    if result == true then
        -- O dinheiro em mãos vai direto ao adaptador: avisa aqui / Cash goes straight to the adapter: notify here
        if from.source and from.account == "cash" then pcall(TriggerEvent, "framezero_bridge:moneyCommitted", from.source, -total, "cash", reason) end
        if to.source and to.account == "cash" then pcall(TriggerEvent, "framezero_bridge:moneyCommitted", to.source, amount, "cash", reason) end
        if not a.shared then framezero.Ledger.Record(from, -total, a.get(), reason, actor) end
        if not b.shared then framezero.Ledger.Record(to, amount, b.get(), reason, actor) end
        -- A taxa sai da conta de origem e não entra em nenhuma conta: fica registrada à parte
        -- The fee leaves the source account and enters no account: it is recorded separately
        if fee > 0 then framezero.Ledger.Record(from, 0, nil, ("fee %d (retida): %s"):format(fee, reason), actor) end
    end
    return result == true
end
