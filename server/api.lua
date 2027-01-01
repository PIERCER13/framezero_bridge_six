--[[
    FRAMEZERO BRIDGE - API DO SERVIDOR / SERVER API

    [PT] Funções públicas do servidor, escolha dos adaptadores e início da bridge. Toda função daqui vira
         export direto e pode ser trocada em custom/server.lua.
    [EN] Public server functions, adapter selection and bridge startup. Every function here becomes a
         direct export and can be replaced in custom/server.lua.
]]
local API = {}
framezero.Internal = { loaded = {}, unloaded = {} }

local function framework() return framezero.Active.framework end

local function isOnline(src)
    src = tonumber(src)
    return src ~= nil and GetPlayerName(src) ~= nil
end

-- Há um método opcional do framework ativo? / Does the active framework have this optional method?
local function has(method)
    local fw = framework()
    return fw ~= nil and fw[method] ~= nil
end

local function dirtyMoney()
    return Config.DirtyMoney[framework().name] or {}
end

local function isAllowedResource()
    if not Config.AllowedResources or #Config.AllowedResources == 0 then return true end
    local invoker = GetInvokingResource()
    if not invoker or invoker == framezero.Resource then return true end
    for _, res in ipairs(Config.AllowedResources) do
        if res == invoker then return true end
    end
    framezero.Log("warn", "Acesso bloqueado: resource '%s' não está em Config.AllowedResources.", invoker)
    return false
end

framezero.IsAllowedResource = isAllowedResource

-- Alvo = source online OU id do personagem. Online sem personagem carregado => nil
-- (nunca usa o número do source como id de personagem).
-- Target = online source OR character id. Online without a loaded character => nil
-- (never uses the source number as a character id).
local function resolveCharId(target)
    if target == nil then return nil end
    if isOnline(target) then return API.GetPlayerId(target) end
    return tostring(target)
end

local function runCallbacks(list, label, ...)
    local dead
    for i = 1, #list do
        local ok, err = pcall(list[i].cb, ...)
        if not ok then
            local msg = tostring(err)
            if msg:find("script host failed", 1, true) or msg:find("function reference", 1, true) then
                dead = dead or {}
                dead[#dead + 1] = i
                framezero.Log("warn", "%s: callback de '%s' removido (o resource parou ou reiniciou).", label, list[i].res or "?")
            else
                framezero.Log("error", "%s: %s", label, msg)
            end
        end
    end
    if dead then for j = #dead, 1, -1 do table.remove(list, dead[j]) end end
end

function framezero.Internal.PlayerLoaded(src)
    runCallbacks(framezero.Internal.loaded, "OnPlayerLoaded", src, API.GetPlayerId(src))
end

function framezero.Internal.PlayerUnloaded(src)
    runCallbacks(framezero.Internal.unloaded, "OnPlayerUnloaded", src)
end

function API.OnPlayerLoaded(cb)   framezero.Internal.loaded[#framezero.Internal.loaded + 1]     = { cb = cb, res = GetInvokingResource() } end
function API.OnPlayerUnloaded(cb) framezero.Internal.unloaded[#framezero.Internal.unloaded + 1] = { cb = cb, res = GetInvokingResource() } end

AddEventHandler("onResourceStop", function(res)
    if res == framezero.Resource then return end
    for _, list in ipairs({ framezero.Internal.loaded, framezero.Internal.unloaded }) do
        for i = #list, 1, -1 do
            if list[i].res == res then table.remove(list, i) end
        end
    end
end)

function API.GetPlayerId(src)
    if not isOnline(src) then return nil end
    local id = framezero.Call("framework", "getId", tonumber(src))
    return id and tostring(id) or nil
end

function API.GetSource(id)
    if id == nil then return nil end
    return framezero.Call("framework", "getSource", id)
end
API.GetPlayerByIdentifier = API.GetSource

function API.GetPlayers()
    return framezero.Call("framework", "getPlayers") or {}
end

function API.GetName(src)
    if not isOnline(src) then return nil end
    return framezero.Call("framework", "getName", tonumber(src)) or GetPlayerName(src)
end
API.GetPlayerName = API.GetName

function API.HasPermission(src, permission)
    if not isOnline(src) or type(permission) ~= "string" then return false end
    return framezero.Call("framework", "hasPermission", tonumber(src), permission) == true
end

-- Equipe do servidor: ACE, ou grupo owner/admin do framework
-- Server staff: ACE, or the framework owner/admin group
local ADMIN_ACES = { "command", "framezero.admin", "group.owner", "group.admin" }

function API.IsAdmin(src)
    src = tonumber(src)
    if src == 0 then return true end
    if not isOnline(src) then return false end
    for _, ace in ipairs(ADMIN_ACES) do
        if IsPlayerAceAllowed(src, ace) then return true end
    end
    for _, group in ipairs({ "owner", "admin" }) do
        if framezero.IsStarted("zexframework") then
            if framezero.SafeCall(function() return exports.zexframework:HasGroup(src, group) == true end, false) then return true end
        elseif framezero.IsStarted("asx-core") and (framezero.Asx("asx-core", "HasGroup", src, group)) then
            return true
        end
    end
    return false
end

function API.GetJob(src)
    if not isOnline(src) then return nil end
    return framezero.Call("framework", "getJob", tonumber(src))
end

function API.GetGang(src)
    if not isOnline(src) then return nil end
    return framezero.Call("framework", "getGang", tonumber(src))
end

function API.HasGang(src, gangName, minGrade)
    if not isOnline(src) or not gangName then return false end
    local gang = API.GetGang(src)
    if gang and gang.name == gangName then
        return (tonumber(gang.grade) or 0) >= (tonumber(minGrade) or 0)
    end
    return false
end

function API.SetDuty(src, onDuty)
    if not isAllowedResource() or not isOnline(src) then return false end
    src = tonumber(src)
    local duty = onDuty == true
    pcall(function() Player(src).state:set("duty", duty, true) end)
    return has("setDuty") and framework().setDuty(src, duty) == true
end

function API.IsBoss(src, jobName)
    if not isOnline(src) then return false end
    src = tonumber(src)
    local job = API.GetJob(src)
    local wanted = jobName or (job and job.name)
    if not wanted or not job or job.name ~= wanted then return false end
    return job.isboss == true or (has("isBoss") and framework().isBoss(src, wanted) == true)
end

-- { name, label, grades = { [n] = { name, isboss } } }
function API.GetJobDefinition(jobName)
    if type(jobName) ~= "string" or jobName == "" then return nil end
    if has("getJobDefinition") then return framework().getJobDefinition(jobName) end
    return { name = jobName, label = jobName, grades = { [0] = { name = jobName, isboss = false } } }
end

-- { { name, label, boss } }. Sem uma lista no framework, mostra os empregos de quem está no servidor.
-- { { name, label, boss } }. Without a list in the framework, shows the jobs of whoever is online.
function API.GetAllJobs()
    local out = {}
    if has("getAllJobs") then
        out = framework().getAllJobs() or {}
    else
        local seen = {}
        for _, src in ipairs(API.GetPlayers()) do
            local job = API.GetJob(src)
            if job and job.name and not seen[job.name] then
                seen[job.name] = true
                out[#out + 1] = { name = job.name, label = job.label or job.name, boss = true }
            end
        end
    end
    table.sort(out, function(a, b) return tostring(a.label):lower() < tostring(b.label):lower() end)
    return out
end

-- { { cid, name, grade, online, onDuty } }. Quem está fora só aparece onde o framework guarda isso no banco.
-- { { cid, name, grade, online, onDuty } }. Offline people only show where the framework keeps it in the database.
function API.GetJobMembers(jobName)
    if type(jobName) ~= "string" or jobName == "" then return {} end
    local out, seen = {}, {}
    for _, src in ipairs(API.GetPlayers()) do
        local job = API.GetJob(src)
        local cid = job and job.name == jobName and API.GetPlayerId(src)
        if cid then
            seen[cid] = true
            out[#out + 1] = { cid = cid, name = API.GetName(src) or cid, grade = tonumber(job.grade) or 0, online = true, onDuty = job.onDuty ~= false }
        end
    end
    for _, member in ipairs(has("getOfflineMembers") and framework().getOfflineMembers(jobName) or {}) do
        if not seen[member.cid] then
            member.online, member.onDuty = false, false
            if member.name == "" then member.name = member.cid end
            out[#out + 1] = member
        end
    end
    table.sort(out, function(a, b)
        if a.grade ~= b.grade then return a.grade > b.grade end
        return tostring(a.name) < tostring(b.name)
    end)
    return out
end

-- target: jogador no servidor OU id do personagem. No ZexM, quem está fora precisa do identificador "license:...".
-- target: online player OR character id. On ZexM, someone offline needs the "license:..." identifier.
function API.SetJob(target, jobName, grade)
    if not isAllowedResource() then return false end
    if not target or type(jobName) ~= "string" or jobName == "" then return false end
    grade = math.floor(tonumber(grade) or 0)
    local src = isOnline(target) and tonumber(target) or API.GetSource(tostring(target))
    if src then return has("setJob") and framework().setJob(src, jobName, grade) == true end
    return has("setJobById") and framework().setJobById(tostring(target), jobName, grade) == true
end

-- Com jobName, só demite quem está nesse emprego / With jobName, only fires someone who is in that job
function API.RemoveJob(target, jobName)
    if not isAllowedResource() or not target then return false end
    local src = isOnline(target) and tonumber(target) or API.GetSource(tostring(target))
    if jobName and has("removeJob") then
        local cid = src and API.GetPlayerId(src) or tostring(target)
        return framework().removeJob(cid, jobName) == true
    end
    if jobName and src then
        local job = API.GetJob(src)
        if not job or job.name ~= jobName then return false end
    end
    return API.SetJob(target, "unemployed", 0)
end

local function percent(value)
    value = tonumber(value)
    return value and math.max(0, math.min(100, math.floor(value))) or nil
end

-- Saciedade de 0 a 100 (100 = satisfeito) / Satiety from 0 to 100 (100 = full)
function API.GetNeeds(src)
    if not isOnline(src) then return {} end
    src = tonumber(src)
    local state = Player(src).state or {}
    local needs = has("getNeeds") and framework().getNeeds(src) or {}
    return {
        hunger = percent(state.hunger) or percent(needs.hunger),
        thirst = percent(state.thirst) or percent(needs.thirst),
        stress = percent(state.stress) or percent(needs.stress),
    }
end

-- "Male" ou "Female" / "Male" or "Female"
function API.GetGender(src)
    if not isOnline(src) or not has("getGender") then return "Male" end
    return framework().getGender(tonumber(src)) or "Male"
end

function API.IsPlayerDead(src)
    if not isOnline(src) then return false end
    src = tonumber(src)
    local state = Player(src).state
    if state and (state.isDead or state.dead or state.isLastStand or state.inLastStand) then return true end
    if has("isDead") then return framework().isDead(src) == true end
    local ped = GetPlayerPed(src)
    return ped ~= nil and ped ~= 0 and DoesEntityExist(ped) and GetEntityHealth(ped) <= 101
end

-- Dinheiro / Money
function API.GetMoney(src, account)
    if not isOnline(src) then return 0 end
    account = account or "cash"
    if account == "dirty" and dirtyMoney().item then return API.GetItemCount(src, dirtyMoney().item) end
    return tonumber(framezero.Call("framework", "getMoney", tonumber(src), account)) or 0
end

-- Aceita as duas ordens: (src, quantia, conta, motivo) e (src, conta, quantia, motivo)
-- Accepts both orders: (src, amount, account, reason) and (src, account, amount, reason)
local function changeMoney(method, sign, src, amount, account, reason)
    if not isAllowedResource() then return false end
    if tonumber(amount) == nil and tonumber(account) then amount, account = account, amount end
    amount = framezero.PositiveInt(amount)
    if not amount or not isOnline(src) then return false end
    local max = Config.MaxMoneyPerCall or 0
    if max > 0 and amount > max then
        framezero.Log("warn", "%s recusado para %s: %s passa de Config.MaxMoneyPerCall (%s).", method, src, amount, max)
        return false
    end
    account = account or "cash"
    local item = account == "dirty" and dirtyMoney().item
    if item then
        if sign > 0 then return API.AddItem(src, item, amount) end
        return API.RemoveItem(src, item, amount)
    end
    reason = tostring(reason or GetInvokingResource() or "framezero")
    local done = framezero.Call("framework", method, tonumber(src), amount, account, reason) == true
    if done then pcall(TriggerEvent, "framezero_bridge:moneyCommitted", tonumber(src), sign * amount, account, reason) end
    return done
end

function API.AddMoney(src, amount, account, reason)
    return changeMoney("addMoney", 1, src, amount, account, reason)
end

function API.RemoveMoney(src, amount, account, reason)
    return changeMoney("removeMoney", -1, src, amount, account, reason)
end

local function inv(method, ...)
    local adapter = framezero.Active.inventory
    if adapter and adapter[method] then return adapter[method](...) end
    return framezero.Call("framework", method, ...)
end

function API.GetItemCount(src, item, metadata)
    if not isOnline(src) or type(item) ~= "string" then return 0 end
    return tonumber(inv("getItemCount", tonumber(src), item, metadata)) or 0
end

function API.HasItem(src, item, amount, metadata)
    return API.GetItemCount(src, item, metadata) >= (framezero.PositiveInt(amount) or 1)
end

function API.CanCarry(src, item, amount, metadata)
    amount = framezero.PositiveInt(amount)
    if not amount or not isOnline(src) then return false end
    return inv("canCarry", tonumber(src), item, amount, metadata) ~= false
end

function API.AddItem(src, item, amount, metadata)
    if not isAllowedResource() then return false end
    amount = framezero.PositiveInt(amount)
    if not amount or not isOnline(src) or type(item) ~= "string" then return false end
    if Config.MaxItemPerCall and Config.MaxItemPerCall > 0 and amount > Config.MaxItemPerCall then
        framezero.Log("warn", "AddItem abortado para src %s (%s): quantia %s excede Config.MaxItemPerCall (%s)", src, item, amount, Config.MaxItemPerCall)
        return false
    end
    return inv("addItem", tonumber(src), item, amount, metadata) == true
end

function API.RemoveItem(src, item, amount, metadata, slot)
    if not isAllowedResource() then return false end
    amount = framezero.PositiveInt(amount)
    if not amount or not isOnline(src) or type(item) ~= "string" then return false end
    if Config.MaxItemPerCall and Config.MaxItemPerCall > 0 and amount > Config.MaxItemPerCall then
        framezero.Log("warn", "RemoveItem abortado para src %s (%s): quantia %s excede Config.MaxItemPerCall (%s)", src, item, amount, Config.MaxItemPerCall)
        return false
    end
    return inv("removeItem", tonumber(src), item, amount, metadata, slot) == true
end

function API.GetSlot(src, slot)
    slot = tonumber(slot)
    if not isOnline(src) or not slot then return nil end
    local res = inv("getSlot", tonumber(src), slot)
    if type(res) == "table" then return res end
    for _, it in ipairs(API.GetInventory(src)) do
        if tonumber(it.slot) == slot then return it end
    end
    return nil
end

function API.SetItemMetadata(src, slot, metadata)
    if not isAllowedResource() then return false end
    if not isOnline(src) or not tonumber(slot) or type(metadata) ~= "table" then return false end
    local adapter = framezero.Active.inventory or framework()
    return adapter ~= nil and adapter.setMetadata ~= nil and adapter.setMetadata(tonumber(src), tonumber(slot), metadata) ~= false
end

function API.GetInventory(src)
    if not isOnline(src) then return {} end
    local list = inv("getInventory", tonumber(src)) or {}
    for _, it in ipairs(list) do it.label = it.label or API.GetItemLabel(it.name) end
    return list
end

function API.GetItemLabel(item)
    return inv("getItemLabel", item) or item
end

function API.GetItemWeight(item)
    return tonumber(inv("getItemWeight", item)) or 0
end

-- Fecha a interface do inventário do jogador (evita telas sobrepostas ao abrir minigames/hacks)
-- Closes the player's inventory interface (avoids overlapping screens when opening minigames/hacks)
function API.CloseInventory(src)
    if not isOnline(src) then return end
    src = tonumber(src)
    if framezero.IsStarted("ox_inventory") and pcall(function() exports.ox_inventory:closeInventory(src) end) then return end
    if framezero.IsStarted("qb-inventory") then TriggerClientEvent("inventory:client:close", src) end
    TriggerClientEvent("framezero_bridge:client:closeInventory", src)
end

-- No ox_inventory o item chama o export "use<Item>" da bridge; nos demais, quem avisa é o framework
-- On ox_inventory the item calls the bridge export "use<Item>"; on the others the framework notifies
local function registerUsableNow(item, cb, again)
    if framezero.IsStarted("ox_inventory") and not again then
        exports("use" .. item:gsub("^%l", string.upper), function(event, used, inventory, slot, data)
            if event == "usingItem" then cb(inventory and inventory.id, used, inventory, slot, data) end
        end)
    end
    if not has("registerUsableItem") then return framezero.IsStarted("ox_inventory") end
    local ok, done = pcall(framework().registerUsableItem, item, cb)
    return ok and done ~= false
end

-- Veículos / Vehicles
local function vehicles(method, ...)
    local adapter = framezero.Active.vehicles
    if adapter and adapter[method] then return adapter[method](...) end
    return framezero.Call("framework", method, ...)
end

local PLATE_CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ0123456789"

function API.GeneratePlate()
    local prefix = Config.VehicleDefaults.PlatePrefix or ""
    local size = math.max(1, (Config.VehicleDefaults.PlateLength or 8) - #prefix)
    for _ = 1, 25 do
        local plate = prefix
        for _ = 1, size do
            local i = math.random(1, #PLATE_CHARS)
            plate = plate .. PLATE_CHARS:sub(i, i)
        end
        if not vehicles("plateExists", plate) then return plate end
    end
    return prefix .. tostring(os.time()):sub(-size)
end

-- target: source online OU id do personagem. Retorna a placa ou false.
-- target: online source OR character id. Returns the plate or false.
function API.GiveVehicle(target, model, opts)
    if not isAllowedResource() then return false end
    if type(model) ~= "string" or model == "" then return false end
    opts = opts or {}
    local id = resolveCharId(target)
    if not id then return false end
    local plate = opts.plate or API.GeneratePlate()
    local ok, finalPlate = vehicles("giveVehicle", id, model, plate, opts)
    local plateAssigned = ok and (finalPlate or plate) or false
    if plateAssigned and opts.keys ~= false and isOnline(target) then
        framezero.VehicleKeys.Give(target, plateAssigned)
    end
    return plateAssigned
end

function API.HasVehicle(target, model)
    local id = resolveCharId(target)
    if not id then return false end
    return vehicles("hasVehicle", id, model) == true
end

-- Id do personagem dono da placa, ou nil / Character id of the plate's owner, or nil
function API.GetVehicleOwner(plate)
    plate = framezero.Trim(plate)
    if plate == "" then return nil end
    local owner = vehicles("getVehicleOwner", plate)
    return owner and tostring(owner) or nil
end

-- Passa o veículo de um personagem para outro / Moves the vehicle from one character to another
function API.TransferVehicleOwnership(plate, fromOwner, toOwner, toSrc)
    if not isAllowedResource() then return false, "forbidden" end
    plate = framezero.Trim(plate)
    if plate == "" or not fromOwner or not toOwner then return false, "invalid_args" end
    local from, to = tostring(fromOwner), tostring(toOwner)
    if from == to then return false, "same_owner" end
    if API.GetVehicleOwner(plate) ~= from then return false, "not_owner" end

    toSrc = isOnline(toSrc) and tonumber(toSrc) or nil
    if vehicles("transferVehicle", plate, from, to, toSrc) ~= true then return false, "transfer_failed" end
    if toSrc then pcall(framezero.VehicleKeys.Give, toSrc, plate) end
    return true
end

local NOTIFY_KINDS = {
    info = true, inform = true, success = true, ok = true,
    error = true, danger = true, warning = true, warn = true,
    money = true, announce = true, importante = true, aviso = true,
    negado = true, sucesso = true, primary = true,
}

-- Interface
function API.Notify(src, kind, message, duration)
    if not isOnline(src) then return end
    if type(kind) == "table" then
        duration = kind.duration or duration
        message = kind.message or kind.text or kind.description or ""
        kind = kind.type or kind.kind or "info"
    elseif type(kind) == "string" and not NOTIFY_KINDS[kind:lower()] then
        if message == nil or type(message) == "number" or (type(message) == "string" and NOTIFY_KINDS[message:lower()]) then
            if type(message) == "number" then
                duration = message
                message = kind
                kind = "info"
            else
                local realMsg = kind
                kind = (type(message) == "string" and message) or "info"
                message = realMsg
            end
        end
    end
    message = tostring(message or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if message == "" or NOTIFY_KINDS[message:lower()] then return end
    kind, duration = framezero.NotifyType(kind), tonumber(duration) or 5000
    local n = framezero.Active.notify
    if n == "zex_notify" then
        local sec = duration > 60 and math.max(1, math.min(20, math.floor((duration + 500) / 1000))) or math.max(1, math.floor(duration))
        local zkind = kind == "success" and "success" or (kind == "error" and "error" or "info")
        if framezero.IsStarted("zexframework") then
            pcall(function() exports.zexframework:Notify(src, tostring(message), zkind, sec) end)
        else
            TriggerClientEvent("framezero_bridge:client:notifyProvider", src, "zex_notify", kind, tostring(message), duration)
        end
    elseif n == "ox_lib" then
        TriggerClientEvent("ox_lib:notify", src, { description = message, type = kind == "info" and "inform" or kind, duration = duration })
    else
        framezero.Call("framework", "notify", tonumber(src), kind, tostring(message), duration)
    end
end
API.NotifyServer = API.Notify

-- Caixa de texto na tela do jogador. Retorna o texto ou nil (cancelou).
-- Text box on the player's screen. Returns the text or nil (cancelled).
function API.Prompt(src, title, placeholder)
    if not isOnline(src) then return nil end
    local text = framezero.Callback.AwaitClient(tonumber(src), "prompt", 120000, title, placeholder or "")
    text = type(text) == "string" and framezero.Trim(text) or ""
    return text ~= "" and text or nil
end

-- Pergunta Sim/Não com teclas (Config.Keys). Retorna true/false.
-- Yes/No question with keys (Config.Keys). Returns true/false.
function API.Request(src, message, timeoutSeconds)
    if not isOnline(src) then return false end
    local ms = (tonumber(timeoutSeconds) or 30) * 1000
    return framezero.Callback.AwaitClient(tonumber(src), "request", ms + 1000, message, ms) == true
end

function API.Revive(src, health)
    if not isOnline(src) then return false end
    return has("revive") and framework().revive(tonumber(src), health) ~= false
end

-- Celular (asx-phone). Sem um celular com funções de servidor, devolvem nil ou false.
-- target: jogador no servidor OU número do telefone.
-- Phone (asx-phone). Without a phone that has server functions, they return nil or false.
-- target: online player OR phone number.
local function phoneCall(method, ...)
    local phone = framezero.Active.phone
    return phone and phone[method] and phone[method](...) or nil
end

-- Número do telefone do jogador (string) ou nil.
-- Player phone number (string) or nil.
function API.GetPhoneNumber(src)
    if not isOnline(src) then return nil end
    local n = phoneCall("getNumber", tonumber(src))
    return n and tostring(n) or nil
end

function API.IsInCall(src)
    if not isOnline(src) then return false end
    return phoneCall("isInCall", tonumber(src)) == true
end

local function toPhoneNumber(target)
    if isOnline(target) then return API.GetPhoneNumber(target) end
    local n = target ~= nil and tostring(target) or ""
    return n ~= "" and n or nil
end

function API.SendMail(target, data)
    data = data or {}
    local number = toPhoneNumber(target)
    if not number or type(data.message) ~= "string" then return false end
    return phoneCall("sendMail", number, {
        subject = tostring(data.subject or Config.PhoneSender or "Framezero"),
        message = data.message,
        sender  = tostring(data.sender or Config.PhoneSender or "Framezero"),
    }) == true
end

function API.SendMessage(target, message, sender)
    if type(message) ~= "string" then return false end
    local src = isOnline(target) and tonumber(target) or nil
    local number = toPhoneNumber(target)
    if not number and not src then return false end
    sender = sender and tostring(sender) or tostring(Config.PhoneSender or "Framezero")
    return phoneCall("sendMessage", number, tostring(message), sender, src) == true
end

function API.GetSourceByPhoneNumber(number)
    if type(number) ~= "string" and type(number) ~= "number" then return nil end
    return phoneCall("getSourceByNumber", tostring(number))
end

function API.SendPhoneLocation(target, x, y, opts)
    local src = isOnline(target) and tonumber(target) or nil
    local number = toPhoneNumber(target)
    if not number and not src then return false end
    local nx, ny = tonumber(x), tonumber(y)
    if not nx or not ny then return false end
    return phoneCall("sendLocation", number, nx, ny, opts, src) == true
end

function API.EmergencyPhoneAlert(src, data)
    if not isOnline(src) then return false end
    data = type(data) == "table" and data or { content = tostring(data or "") }
    local text = data.content or data.message or data.body
    if type(text) ~= "string" then return false end
    return phoneCall("emergencyAlert", tonumber(src), {
        app     = data.app,
        appId   = data.appId,
        title   = data.title,
        content = text,
        image   = data.image or data.thumbnail or data.icon,
    }) == true
end

function API.PhoneNotify(src, data)
    if not isOnline(src) then return false end
    data = data or {}
    local text = data.content or data.message or data.body
    if type(text) ~= "string" then return false end
    return phoneCall("notify", tonumber(src), {
        app       = data.app,
        appId     = data.appId,
        category  = data.category,
        title     = data.title,
        content   = text,
        message   = text,
        image     = data.image or data.thumbnail,
        thumbnail = data.thumbnail or data.image,
        avatarUrl = data.avatarUrl or data.thumbnail or data.image,
        clickData = data.clickData,
    }) == true
end

function API.HasPhone(src)
    if not isOnline(src) then return false end
    local res = phoneCall("hasPhone", tonumber(src))
    if res ~= nil then return res == true end
    return API.GetPhoneNumber(tonumber(src)) ~= nil
end

function API.GetPhoneContacts(src)
    if not isOnline(src) then return {} end
    local res = phoneCall("getContacts", tonumber(src))
    return type(res) == "table" and res or {}
end

function API.IsPhoneFlightMode(src)
    if not isOnline(src) then return false end
    return phoneCall("isFlightMode", tonumber(src)) == true
end

function API.PhoneNotifyEveryone(data, save)
    if type(data) ~= "table" then return false end
    if phoneCall("notifyEveryone", data, save == true) == true then return true end
    for _, playerId in ipairs(GetPlayers()) do
        local src = tonumber(playerId)
        if src then API.PhoneNotify(src, data) end
    end
    return true
end

API.RegisterCallback = framezero.Callback.Register
API.AwaitClient = framezero.Callback.AwaitClient

-- SQL cru só para resources autorizados (Config.AllowedResources)
-- Raw SQL only for authorized resources (Config.AllowedResources)
API.DB = {}
for name, fn in pairs(framezero.DB) do
    if type(fn) == "function" then
        API.DB[name] = function(...)
            if not isAllowedResource() then return nil end
            return fn(...)
        end
    end
end

-- As mesmas funções como export direto: DBQuery, DBSingle, DBScalar, DBInsert, DBUpdate, DBExecute...
-- The same functions as direct exports: DBQuery, DBSingle, DBScalar, DBInsert, DBUpdate, DBExecute...
for _, name in ipairs({ "Query", "Single", "Scalar", "Insert", "Update", "Execute", "HasDriver", "WaitReady", "TableExists" }) do
    API["DB" .. name] = API.DB[name]
end

API.Dispatch = function(data) return framezero.Dispatch.Send(data) end
API.SetDoorState = function(doorId, locked, options) return framezero.Doorlock.SetState(doorId, locked, options) end
API.LogDiscord = function(title, message, opts) return framezero.Logger.LogDiscord(title, message, opts) end
API.Anticheat = framezero.Anticheat

-- Chaves de Veículos / Vehicle Keys
API.GiveVehicleKeys = function(target, plate) return isAllowedResource() and framezero.VehicleKeys.Give(target, plate) end
API.RemoveVehicleKeys = function(target, plate) return isAllowedResource() and framezero.VehicleKeys.Remove(target, plate) end
API.GetPlayerVehicles = function(target)
    local id = resolveCharId(target)
    if not id then return {} end
    return vehicles("getPlayerVehicles", isOnline(target) and tonumber(target) or id, id) or {}
end
API.GetOwnedVehicles = API.GetPlayerVehicles

-- Banco pessoal e caixa das empresas / Personal bank and company accounts
API.GetBankBalance = function(src)
    if not isOnline(src) then return 0 end
    return framezero.Banking.GetBalance(src)
end
API.AddBankMoney = function(src, amount, reason)
    if not isAllowedResource() or not isOnline(src) then return false end
    return framezero.Banking.AddMoney(src, amount, reason)
end
API.RemoveBankMoney = function(src, amount, reason)
    if not isAllowedResource() or not isOnline(src) then return false end
    return framezero.Banking.RemoveMoney(src, amount, reason)
end

API.GetSocietyMoney = function(name) return framezero.Society.GetMoney(name) or 0 end
API.AddSocietyMoney = function(name, amount, reason)
    if not isAllowedResource() then return false end
    return framezero.Society.AddMoney(name, amount, reason) == true
end
API.RemoveSocietyMoney = function(name, amount, reason)
    if not isAllowedResource() then return false end
    return framezero.Society.RemoveMoney(name, amount, reason) == true
end
API.GetPendingInvoices = function(src)
    if not isOnline(src) then return {} end
    return framezero.Billing.GetPendingInvoices(src) or {}
end
API.PayInvoice = function(src, invoiceId, sys)
    if not isAllowedResource() or not isOnline(src) then return false end
    return framezero.Billing.PayInvoice(src, invoiceId, sys) == true
end

-- Casas e prisão / Houses and jail
API.GetOwnedProperties = function(src) return isOnline(src) and (framezero.Housing.GetOwnedProperties(src) or {}) or {} end
API.HasPropertyAccess = function(src, propId) return isOnline(src) and (framezero.Housing.HasPropertyAccess(src, propId) or false) or false end
API.CanJail = function() return framezero.Jail.IsAvailable() or false end
API.JailPlayer = function(target, minutes, reason, officer)
    if not isAllowedResource() then return false end
    return framezero.Jail.SendToJail(target, minutes, reason, officer) == true
end
-- Baús compartilhados / Shared stashes
API.RegisterStash = function(id, label, slots, maxWeight, groups)
    if not isAllowedResource() then return false end
    return framezero.Stashes.Register(id, label, slots, maxWeight, groups)
end
API.StashCount = function(id, item) return framezero.Stashes.Count(id, item) or 0 end
API.StashAdd = function(id, item, count, metadata)
    if not isAllowedResource() then return false end
    return framezero.Stashes.Add(id, item, count, metadata) or false
end
API.StashRemove = function(id, item, count, metadata)
    if not isAllowedResource() then return false end
    return framezero.Stashes.Remove(id, item, count, metadata) or false
end

-- Extensões: dinheiro seguro, ledger, inventário em lote, jobs e contagens / Extensions: safe money, ledger, batch inventory, jobs and counts

-- Itens usáveis: guardados e reaplicados quando o inventário/framework reinicia
-- Usable items: stored and reapplied when the inventory/framework restarts
local usableRegistry = {}

function API.RegisterUsableItem(item, cb)
    -- O callback de outra resource pode chegar como referência chamável do Cfx.
    -- The callback from another resource may arrive as a callable Cfx reference.
    if type(cb) == "table" and rawget(cb, "__cfx_functionReference") then
        local ref = cb
        cb = function(...) return ref(...) end
    end
    if type(item) ~= "string" or item == "" or type(cb) ~= "function" then return false end
    usableRegistry[item] = { cb = cb, res = GetInvokingResource() }
    return registerUsableNow(item, cb)
end

local REAPPLY_ON_START = { "zexframework", "asx-core", "ox_inventory", "qb-inventory", "qb-core", "qbx_core", "es_extended" }

AddEventHandler("onServerResourceStart", function(res)
    if res == framezero.Resource then return end
    local match = false
    for _, name in ipairs(REAPPLY_ON_START) do
        if name == res then match = true break end
    end
    if not match then return end
    CreateThread(function()
        Wait(2000)
        for item, entry in pairs(usableRegistry) do
            pcall(registerUsableNow, item, entry.cb, true)
        end
    end)
end)

-- Dinheiro seguro
-- Referência de conta: { source = 12, account = "bank" } ou { owner = "job"|"gang", id = "police", account = "bank" }
-- Shared money
-- Account reference: { source = 12, account = "bank" } or { owner = "job"|"gang", id = "police", account = "bank" }
function API.TransferMoney(from, to, amount, reason, fee)
    if not isAllowedResource() then return false end
    return framezero.Transfer.Money(from, to, amount, reason, fee)
end

-- { rows = { { id, amount, balance, reason, actor, at } }, next = <id> | nil }  (mais novo primeiro)
-- { rows = { { id, amount, balance, reason, actor, at } }, next = <id> | nil }  (newest first)
function API.GetAccountHistory(ref, query)
    if not isAllowedResource() then return { rows = {} } end
    return framezero.Ledger.GetHistory(ref, query)
end

function API.GetSharedMoney(kind, id, account)
    return framezero.SharedMoney.Get(kind, id, account)
end

function API.AddSharedMoney(kind, id, amount, reason, account)
    if not isAllowedResource() then return false end
    return framezero.SharedMoney.Add(kind, id, amount, reason, account)
end

function API.RemoveSharedMoney(kind, id, amount, reason, account)
    if not isAllowedResource() then return false end
    return framezero.SharedMoney.Remove(kind, id, amount, reason, account)
end

-- Inventário em lote
-- items = { { name = "water", count = 2, metadata = {} }, ... }: valida peso e espaço de todos juntos.
-- Batch inventory
-- items = { { name = "water", count = 2, metadata = {} }, ... }: validates weight and space of all together.
function API.CanCarryItems(src, items)
    if not isOnline(src) or type(items) ~= "table" or #items == 0 then return false end
    src = tonumber(src)

    local list, merged = {}, {}
    for _, it in ipairs(items) do
        local name = it.name or it.item
        local count = framezero.PositiveInt(it.count or it.amount)
        if type(name) ~= "string" or not count then return false end
        if it.metadata == nil and merged[name] then
            merged[name].count = merged[name].count + count
        else
            local entry = { name = name, count = count, metadata = it.metadata }
            list[#list + 1] = entry
            if it.metadata == nil then merged[name] = entry end
        end
    end

    local adapter = framezero.Active.inventory
    if adapter and adapter.canCarryItems then
        local ok, res = pcall(adapter.canCarryItems, src, list)
        if ok and res ~= nil then return res == true end
    end
    local fw = framework()
    if fw and fw.canCarryItems then
        local ok, res = pcall(fw.canCarryItems, src, list)
        if ok and res ~= nil then return res == true end
    end

    -- Alternativa: peso total (quando o inventário informa) + checagem item a item
    -- Alternative: total weight (when the inventory reports it) + item-by-item check
    if adapter and adapter.canCarryWeight then
        local total = 0
        for _, it in ipairs(list) do total = total + API.GetItemWeight(it.name) * it.count end
        local ok, res = pcall(adapter.canCarryWeight, src, total)
        if ok and res == false then return false end
    end
    for _, it in ipairs(list) do
        if not API.CanCarry(src, it.name, it.count, it.metadata) then return false end
    end
    return true
end

-- Grava o inventário do jogador agora (antes de venda, apreensão etc.). cb(true|false).
-- Saves the player's inventory now (before a sale, seizure, etc.). cb(true|false).
function API.SaveInventory(src, cb)
    local function done(v)
        if type(cb) == "function" then pcall(cb, v == true) end
    end
    if not isOnline(src) then return done(false) end
    local adapter = framezero.Active.inventory
    local fn = (adapter and adapter.saveInventory) or (framework() and framework().saveInventory)
    if not fn then return done(false) end
    local finished = false
    local ok = pcall(fn, tonumber(src), function(saved)
        if finished then return end
        finished = true
        done(saved)
    end)
    if not ok then return done(false) end
    SetTimeout(10000, function()
        if finished then return end
        finished = true
        done(false)
    end)
end

function API.SetMaxWeight(src, grams)
    if not isAllowedResource() then return false end
    grams = tonumber(grams)
    if not isOnline(src) or not grams or grams <= 0 then return false end
    return inv("setMaxWeight", tonumber(src), math.floor(grams)) == true
end

function API.ClearInventory(src)
    if not isAllowedResource() then return false end
    if not isOnline(src) then return false end
    return inv("clearInventory", tonumber(src)) == true
end

-- Jobs, duty e contagens
-- Lista de jobs do jogador: { { name, label, grade, gradeLabel, onDuty } } (o primeiro é o atual)
-- Jobs, duty and counts
-- List of the player's jobs: { { name, label, grade, gradeLabel, onDuty } } (the first is the current one)
function API.GetJobs(src)
    if not isOnline(src) then return {} end
    local list = framework() and framework().getJobs and framezero.Call("framework", "getJobs", tonumber(src))
    if type(list) == "table" and #list > 0 then return list end
    local job = API.GetJob(src)
    return job and { job } or {}
end

function API.GetOnDutyCount(jobName)
    if type(jobName) ~= "string" or jobName == "" then return 0 end
    if framework() and framework().onDutyCount then
        local n = tonumber(framezero.Call("framework", "onDutyCount", jobName))
        if n then return n end
    end
    local count = 0
    for _, src in ipairs(API.GetPlayers()) do
        local job = API.GetJob(src)
        if job and job.name == jobName and job.onDuty ~= false then count = count + 1 end
    end
    return count
end

-- Aviso de mudança na quantidade de um item. Nenhuma base de GTA 6 avisa isso hoje, então
-- ReportsItemCounts devolve false e o script precisa conferir por conta própria.
-- Notice of a change in an item count. No GTA 6 base reports it today, so ReportsItemCounts returns
-- false and the script must check on its own.
local countHandlers = {}

function API.ReportsItemCounts() return false end

function API.OnItemCount(handler)
    if type(handler) ~= "function" then return false end
    countHandlers[#countHandlers + 1] = { cb = handler, res = GetInvokingResource() }
    return true
end

AddEventHandler("onResourceStop", function(res)
    if res == framezero.Resource then return end
    for i = #countHandlers, 1, -1 do
        if countHandlers[i].res == res then table.remove(countHandlers, i) end
    end
    for item, entry in pairs(usableRegistry) do
        if entry.res == res then usableRegistry[item] = nil end
    end
end)

-- Limitador: true quando ainda cabe na janela. Ex.: API.RateLimit(src, "abrirLoja", 3, 10000)
-- Limiter: true while there is still room in the window. E.g.: API.RateLimit(src, "openShop", 3, 10000)
function API.RateLimit(src, key, limit, windowMs)
    return framezero.RateLimit.Allow(src, key, limit, windowMs)
end

-- Segurança (distanceCheck), Aparência, Clima, Médico, Shops, RegisterItems, Versão e Utilitários
-- Security (distanceCheck), Appearance, Weather, Medical, Shops, RegisterItems, Version and Utilities
API.DistanceCheck = function(src, coords, radius, origin) return framezero.Security.DistanceCheck(src, coords, radius, origin) or false end
API.GetAppearance = function(src) return framezero.Appearance.Get(src) or nil end
API.SaveAppearance = function(src, data)
    if not isAllowedResource() then return false end
    return framezero.Appearance.Save(src, data) or false
end
API.SetWeather = function(weatherType, transition)
    if not isAllowedResource() then return false end
    return framezero.Weather.SetWeather(weatherType, transition) or false
end
API.SetTime = function(hour, minute)
    if not isAllowedResource() then return false end
    return framezero.Weather.SetTime(hour, minute) or false
end
API.SetTimeFreeze = function(frozen)
    if not isAllowedResource() then return false end
    return framezero.Weather.SetFreeze(frozen) or false
end
API.Heal = function(src, amount) return framezero.Medical.Heal(src, amount) or false end
API.MedicalRevive = function(src) return framezero.Medical.Revive(src) or false end
API.OnPlayerDeath = function(cb) return framezero.Medical.OnPlayerDeath(cb) or false end
API.OnPlayerRevive = function(cb) return framezero.Medical.OnPlayerRevive(cb) or false end
API.RegisterShop = function(id, def)
    if not isAllowedResource() then return false end
    return framezero.Shops.Register(id, def) or false
end
API.OpenShop = function(src, id) return framezero.Shops.Open(src, id) end
API.BuyFromShop = function(src, shopId, itemName, count, account)
    if not isAllowedResource() then return false, "forbidden" end
    return framezero.Shops.Buy(src, shopId, itemName, count, account)
end
API.RegisterItems = function(items)
    if not isAllowedResource() then return false end
    return framezero.ItemsRegistry.Register(items)
end
API.RequireVersion = framezero.RequireVersion
API.OnSettings = framezero.OnSettings
API.SetSetting = framezero.SetSetting
API.Utils = framezero.Utils
API.Hooks = framezero.Hooks
API.Cooldown = framezero.Cooldown
API.Require = framezero.Require

-- Voz e Som 3D / Voice and 3D Sound
API.SetCallChannel = function(src, ch) return framezero.Voice.SetCallChannel(src, ch) or false end
API.SetRadioChannel = function(src, ch) return framezero.Voice.SetRadioChannel(src, ch) or false end
API.SetVoiceMute = function(src, muted) return framezero.Voice.SetMute(src, muted) or false end
API.PlaySound3D = function(target, name, vol, coords, dist) return framezero.Sound.Play(target, name, vol, coords, dist) or false end
API.PlaySoundWithin = function(coords, radius, name, vol) return framezero.Sound.PlayWithin(coords, radius, name, vol) or false end

-- Coins, Leveling/XP e Prefs / Coins, Leveling/XP and Prefs
API.GetCoins = function(src) return framezero.Coins.Get(src) or 0 end
API.AddCoins = function(src, amt)
    if not isAllowedResource() then return false end
    return framezero.Coins.Add(src, amt) or false
end
API.RemoveCoins = function(src, amt)
    if not isAllowedResource() then return false end
    return framezero.Coins.Remove(src, amt) or false
end
API.GetXP = function(src, skill) return framezero.Leveling.GetXP(src, skill) or 0 end
API.GetLevel = function(src, skill, step) return framezero.Leveling.GetLevel(src, skill, step) or 1 end
API.AddXP = function(src, amt, skill)
    if not isAllowedResource() then return false end
    return framezero.Leveling.AddXP(src, amt, skill) or false
end
API.GetPref = function(src, key, def)
    if not framezero.Prefs then return def end
    return framezero.Prefs.Get(src, key, def) -- preserva valores false / keeps false values
end
API.SetPref = function(src, key, val) return framezero.Prefs.Set(src, key, val) or false end

-- Daily, Payout, Logger extras & Cron / Daily, Payout, Logger providers & Cron
API.CanClaimDaily = function(src, key, cd)
    if not framezero.Daily then return false, 0 end
    return framezero.Daily.CanClaim(src, key, cd) -- pode resgatar, segundos restantes / can claim, seconds remaining
end
API.MarkDailyClaimed = function(src, key) return framezero.Daily.MarkClaimed(src, key) or false end
API.GivePayout = function(src, reward)
    if not isAllowedResource() then return false end
    return framezero.Payout.Give(src, reward) or false
end
API.LogFivemanage = function(event, msg, meta) return framezero.Logger.Fivemanage(event, msg, meta) or false end
API.LogDatadog = function(event, msg, tags) return framezero.Logger.Datadog(event, msg, tags) or false end
API.LogLoki = function(event, msg, labels) return framezero.Logger.Loki(event, msg, labels) or false end
API.Cron = framezero.Cron

-- Licenças & Sorteio de Loot / Licenses & Loot Roller
API.HasLicense = function(src, licenseType) return framezero.License.Has(src, licenseType) or false end
API.AddLicense = function(src, licenseType)
    if not isAllowedResource() then return false end
    return framezero.License.Add(src, licenseType) or false
end
API.RemoveLicense = function(src, licenseType)
    if not isAllowedResource() then return false end
    return framezero.License.Remove(src, licenseType) or false
end
API.RollLoot = function(lootTable, rolls) return framezero.Loot.Roll(lootTable, rolls) or {} end

-- Migrations de SQL e persistência / SQL migrations and persistence
API.ApplyMigration = function(name, statements)
    if not isAllowedResource() then return false end
    return framezero.Migrations.Apply(name, statements) or false
end
API.RegisterMigration = function(name, statements, cb)
    if not isAllowedResource() then return false end
    return framezero.Migrations.Register(name, statements, cb) or false
end
API.FlushProgression = function()
    if not isAllowedResource() then return false end
    return framezero.Progression.Flush() or false
end
API.IsProgressionPersistent = function() return framezero.Progression.IsPersistent() or false end

-- Grupos de jogadores / Player groups
API.GetPlayerGroup = function(src) return framezero.Groups.GetPlayerGroup(src) end
API.GetGroupMembers = function(groupId) return framezero.Groups.GetMembers(groupId) or {} end
API.IsGroupLeader = function(src) return framezero.Groups.IsLeader(src) or false end
API.NotifyGroup = function(src, payload) return framezero.Groups.Notify(src, payload) or false end
API.TriggerGroupEvent = function(eventName, src, ...)
    if not isAllowedResource() then return false end
    return framezero.Groups.TriggerEvent(eventName, src, ...) or false
end
API.SetGroupJobStatus = function(src, status) return framezero.Groups.SetJobStatus(src, status) or false end

-- Ações da plataforma / Platform actions
function API.AllowTeleport(src, x, y, z, durationMs)
    return isAllowedResource() and framezero.AllowTeleport(src, x, y, z, durationMs)
end

function API.TeleportPlayer(src, x, y, z, heading)
    if not isAllowedResource() then return false end
    src, x, y, z, heading = tonumber(src), tonumber(x), tonumber(y), tonumber(z), tonumber(heading)
    if not src or not GetPlayerName(src) or not x or not y or not z then return false end
    framezero.AllowTeleport(src, x, y, z, 10000)
    if type(ZexM) == "table" and type(ZexM.TeleportPlayer) == "function" and pcall(ZexM.TeleportPlayer, src, x + 0.0, y + 0.0, z + 0.0) then
        return true
    end
    if framezero.GetPlatform() == "americasm" and type(SetPlayerCoords) == "function" then
        local ok, moved = pcall(SetPlayerCoords, src, x + 0.0, y + 0.0, z + 0.0, (heading or 0) + 0.0)
        if ok and moved ~= false then return true end
    end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end
    SetEntityCoords(ped, x + 0.0, y + 0.0, z + 0.0, false, false, false, false)
    if heading then SetEntityHeading(ped, heading + 0.0) end
    return true
end

API.SetWorldWeather = API.SetWeather
API.SetWorldTime = API.SetTime

function API.IsHost(src)
    src = tonumber(src)
    if not src or src <= 0 then return false end
    if type(ZexM) == "table" and type(ZexM.IsHost) == "function" then
        local ok, res = pcall(ZexM.IsHost, src)
        if ok and type(res) == "boolean" then return res end
    end
    return false
end

function API.RepairVehicle(netVehId)
    local id = tonumber(netVehId)
    if not id or id <= 0 then return false end
    if type(ZexM) == "table" and type(ZexM.RepairVehicle) == "function" then
        local ok, res = pcall(ZexM.RepairVehicle, math.floor(id))
        if ok and res ~= false then return true end
    end
    return false
end

function API.SetVehicleSpeedMultiplier(netVehId, mult)
    local id = tonumber(netVehId)
    local m = tonumber(mult)
    if not id or id <= 0 or not m then return false end
    m = math.max(0.25, math.min(2.5, m))
    if type(ZexM) == "table" and type(ZexM.SetVehicleSpeedMultiplier) == "function" then
        local ok = pcall(ZexM.SetVehicleSpeedMultiplier, math.floor(id), m)
        return ok == true
    end
    return false
end

function API.SetVehicleDoor(netVehId, doorIndex, open)
    local id = tonumber(netVehId)
    local door = tonumber(doorIndex)
    if not id or id <= 0 or not door then return false end
    if type(ZexM) == "table" and type(ZexM.SetVehicleDoor) == "function" then
        local ok = pcall(ZexM.SetVehicleDoor, math.floor(id), math.floor(door), open == true)
        return ok == true
    end
    return false
end

function API.Info()
    return {
        version = framezero.Version,
        platform = framezero.GetPlatform(),
        framework = framezero.ActiveName("framework"),
        inventory = framezero.ActiveName("inventory") or "framework",
        vehicles = framezero.ActiveName("vehicles") or "framework",
        phone = framezero.ActiveName("phone") or "none",
        dispatch = framezero.Dispatch.GetName(),
        doorlock = framezero.Doorlock.GetName(),
        appearance = framezero.Appearance.GetName(),
        weather = framezero.Weather.GetName(),
        voice = framezero.Voice.GetName(),
        medical = framezero.Medical.GetName(),
        notify = framezero.ActiveName("notify"),
    }
end

framezero.Callback.Register("info", function()
    while not framezero.Ready do Wait(100) end
    return API.Info()
end)

framezero.Callback.Register("framezero_bridge:clientJob", function(src)
    while not framezero.Ready do Wait(50) end
    return API.GetJob(src)
end)

framezero.Callback.Register("framezero_bridge:clientNeeds", function(src)
    while not framezero.Ready do Wait(50) end
    return API.GetNeeds(src)
end)

API.GetLocale = framezero.GetLocale

-- Versão da bridge / Bridge version
function API.GetVersion()
    return framezero.Version
end

-- Publicação: cada função vira export direto (exports.framezero_bridge:NomeDaFuncao), também para JS e C#.
-- Quem chama conta como invocador, então Config.AllowedResources continua valendo.
-- Publishing: each function becomes a direct export (exports.framezero_bridge:FunctionName), for JS and C# too.
-- The caller counts as the invoker, so Config.AllowedResources keeps applying.
for name, value in pairs(API) do
    if type(value) == "function" then framezero.Publish(name, value) else framezero.API[name] = value end
end

-- As funções dos grupos viram GrupoFuncao: CronEvery, HooksRegister, CooldownSet, UtilsFormatCurrency
-- Group functions become GroupFunction: CronEvery, HooksRegister, CooldownSet, UtilsFormatCurrency
for _, group in ipairs({ "Hooks", "Cooldown", "Cron", "Utils" }) do
    for name, fn in pairs(API[group]) do
        if type(fn) == "function" then exports(group .. name, fn) end
    end
end

exports("GetFramezero", function() return framezero.API end)
exports("GetAPI", function() return framezero.API end)
exports("IsReady", function() return framezero.Ready end)

-- Inicialização / Startup
local FRAMEWORKS = { "zexframework", "asx-core", "qbx_core", "qb-core", "es_extended" }
local SQL_DRIVERS = { "oxmysql", "mysql-async", "ghmattimysql" }

local function selectAdapter(kind, forced)
    if forced == "framework" or forced == "none" then return nil end
    local adapter = framezero.SelectAdapter(kind, forced)
    if adapter and adapter.init and not adapter.init() then
        framezero.Log("error", framezero.L("adapter_failed"), kind, adapter.name)
        return nil
    end
    return adapter
end

local function selectNotify()
    if Config.Notify and Config.Notify ~= "auto" then return Config.Notify end
    local forced = framezero.GetProviderOverride("server", "notify")
    if forced then return forced end
    for _, option in ipairs({ { "framezero_notify", "zex_notify" }, { "ox_lib", "ox_lib" } }) do
        if framezero.IsStarted(option[1]) and not framezero.IsProviderDisabled("server", "notify", option[2]) then return option[2] end
    end
    return "framework"
end

local function checkUpdate()
    if not Config.UpdateCheck or Config.UpdateUrl == "" then return end
    PerformHttpRequest(Config.UpdateUrl, function(status, body)
        local data = status == 200 and framezero.DecodeJson(body)
        if data and data.version and framezero.CompareVersions(data.version, framezero.Version) > 0 then
            framezero.Log("warn", framezero.L("update_available"), data.version, framezero.Version)
        end
    end, "GET")
end

local function anyIs(list, state)
    for _, name in ipairs(list) do
        if GetResourceState(name) == state then return name end
    end
    return nil
end

local function start()
    -- Espera o framework terminar de subir, caso a ordem do server.cfg esteja errada
    -- Waits for the framework to finish starting, in case the server.cfg order is wrong
    for _ = 1, 50 do
        if not anyIs(FRAMEWORKS, "starting") then break end
        Wait(200)
    end

    local active = framezero.Active
    active.framework = selectAdapter("framework", Config.Framework)
    if not active.framework then
        active.framework = framezero.Adapters.framework.standalone
        active.framework.init()
    end
    active.inventory = selectAdapter("inventory", Config.Inventory)
    active.vehicles = selectAdapter("vehicles", Config.Vehicles)
    active.phone = selectAdapter("phone", Config.Phone)
    active.notify = selectNotify()

    local stopped = anyIs(FRAMEWORKS, "stopped")
    if stopped then framezero.Log("warn", framezero.L("start_order"), stopped) end
    if not framezero.IsStarted("zex_sql") and anyIs(SQL_DRIVERS, "started") then framezero.DB.WaitReady(2000) end

    framezero.Ready = true
    local info = API.Info()
    framezero.Banner({ framezero.L("started", info.version, info.framework, info.inventory, info.vehicles, info.notify) })
    checkUpdate()
end

CreateThread(function()
    Wait(500)
    local ok, err = xpcall(start, debug.traceback)
    if not ok then framezero.Log("error", "Falha ao iniciar / Startup failed: " .. tostring(err):gsub("%%", "%%%%")) end
end)
