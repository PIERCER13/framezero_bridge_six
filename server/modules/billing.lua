--[[
    FRAMEZERO BRIDGE - FATURAS / BILLING

    [PT] Cria, lista e paga faturas. Usa o zexframework (tabela zex_bills), o asx-billing ou o
         framezero_bank. O framezero_bank só recebe: as faturas dele são vistas e pagas no aplicativo.
    [EN] Creates, lists and pays bills. Uses zexframework (zex_bills table), asx-billing or
         framezero_bank. framezero_bank only receives: its bills are seen and paid in the app.
]]
framezero.Billing = {}

local safe = framezero.SafeCall

local function wholeAmount(value)
    local amount = framezero.PositiveInt(value)
    local max = Config.MaxMoneyPerCall or 0
    return amount and (max <= 0 or amount <= max) and amount or nil
end

local function toBankApp(target, amount, reason, sender)
    if not framezero.IsStarted("framezero_bank") or not GetPlayerName(target) then return false end
    TriggerEvent("framezero_bank:addBill", target, reason, sender, amount)
    return true
end

function framezero.Billing.Detect()
    for _, name in ipairs({ "asx-billing", "zexframework", "framezero_bank" }) do
        if framezero.IsStarted(name) then return name end
    end
    return nil
end

-- De jogador para jogador / From player to player
function framezero.Billing.SendBill(src, target, amount, reason, sender)
    src, target, amount = tonumber(src), tonumber(target), wholeAmount(amount)
    if not src or not target or not amount then return false end
    reason = tostring(reason or "Fatura / Invoice")
    if framezero.IsStarted("asx-billing") then return (framezero.Asx("asx-billing", "SendBill", src, target, amount, reason)) end
    if toBankApp(target, amount, reason, sender or framezero.API.GetName(src) or "Framezero") then return true end
    return safe(function() return (exports.zexframework:CreateBill(src, target, amount, reason)) == true end, false)
end

-- De uma empresa (emprego) para um jogador / From a company (job) to a player
function framezero.Billing.SendCompanyBill(society, target, amount, reason)
    target, amount = tonumber(target), wholeAmount(amount)
    if type(society) ~= "string" or not target or not amount then return false end
    reason = tostring(reason or "Fatura / Invoice")
    if framezero.IsStarted("asx-billing") then
        local id = framezero.API.GetPlayerId(target)
        return id ~= nil and (framezero.Asx("asx-billing", "SendCompanyBill", society, id, amount, reason))
    end
    if safe(function() return (exports.zexframework:CreateBill(0, target, amount, reason, society)) == true end, false) then return true end
    return toBankApp(target, amount, reason, society)
end

-- { { id, system, label, amount, reason, status } }
function framezero.Billing.GetPendingInvoices(src)
    src = tonumber(src)
    local out = {}
    if framezero.IsStarted("asx-billing") then
        local ok, bills = framezero.Asx("asx-billing", "GetBills", framezero.API.GetPlayerId(src) or "")
        for _, b in ipairs(ok and type(bills) == "table" and bills.toPay or {}) do
            if b.status ~= "paid" and not b.settled then
                out[#out + 1] = { id = tostring(b.id), system = "asx-billing", label = b.from, amount = tonumber(b.amount) or 0, reason = b.label or "", status = "pending" }
            end
        end
    elseif framezero.IsStarted("zexframework") then
        for _, b in ipairs(safe(function() return exports.zexframework:GetBills(src) end, {})) do
            out[#out + 1] = { id = tostring(b.id), system = "zexframework", label = b.from, amount = tonumber(b.amount) or 0, reason = b.label or "", status = "pending" }
        end
    end
    return out
end

-- O zexframework confere o dono, cobra e repassa o valor. No ASX o jogador paga no próprio aplicativo.
-- zexframework checks the owner, charges and passes the value on. On ASX the player pays in its own app.
function framezero.Billing.PayInvoice(src, invoiceId)
    src = tonumber(src)
    if not src or not tonumber(invoiceId) or not framezero.IsStarted("zexframework") then return false end
    return safe(function() return (exports.zexframework:PayBill(src, tonumber(invoiceId))) == true end, false)
end
