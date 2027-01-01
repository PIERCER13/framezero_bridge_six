--[[
    FRAMEZERO BRIDGE - APPS DE CELULAR / PHONE APPS

    [PT] Um script registra o app uma vez e ele aparece em todos os celulares em uso. Se o celular
         reiniciar, o app é instalado de novo; se o script parar, o app sai.
             framezero.RegisterPhoneApp("auto", { id = "loja", name = "Loja", uiPath = "web/index.html" })
             framezero.RegisterPhoneApp("zex_phone", spec)   só em um celular
             framezero.RegisterPhoneAdapter(nome, def)       ensina um celular novo (custom/client.lua)
         spec.onRegistered(celular, resource) é chamado a cada instalação. spec.overrides["zex_phone"] muda
         campos só para aquele celular. Os celulares prontos ficam em phone_zexm.lua.
    [EN] A script registers the app once and it shows on every phone in use. If the phone restarts, the
         app is installed again; if the script stops, the app goes away.
             framezero.RegisterPhoneApp("auto", { id = "shop", name = "Shop", uiPath = "web/index.html" })
             framezero.RegisterPhoneApp("zex_phone", spec)   on a single phone
             framezero.RegisterPhoneAdapter(name, def)       teaches a new phone (custom/client.lua)
         spec.onRegistered(phone, resource) is called on every install. spec.overrides["zex_phone"] changes
         fields for that phone only. The ready-made phones are in phone_zexm.lua.
]]
framezero.PhoneApps = {}

local PhoneApps = framezero.PhoneApps

local ADAPTERS = {}              -- nome → definição do celular / name → phone definition
local ADAPTER_ORDER = {}         -- ordem de cadastro / registration order
local registeredByResource = {}  -- resource do app → { [celular] = { [appId] = { id, spec, targetRes } } } / app resource → ...
local autoApps = {}              -- resource do app → { [appId] = spec }, registrados com "auto" / registered with "auto"
local keepAliveStarted = {}

local function resolveStartedResource(adapterName)
    local def = ADAPTERS[adapterName]
    for _, res in ipairs(def and def.resources or { adapterName }) do
        if GetResourceState(res) == "started" then return res end
    end
    return nil
end

-- Spec do app + ajustes específicos de um celular (spec.overrides["zex_phone"] = { color = "#ff0000" }).
-- App spec + phone-specific tweaks (spec.overrides["zex_phone"] = { color = "#ff0000" }).
local function specFor(adapterName, spec)
    local override = spec.overrides and spec.overrides[adapterName]
    local merged = {}
    for k, v in pairs(spec) do merged[k] = v end
    if override then
        for k, v in pairs(override) do merged[k] = v end
    end
    return merged
end

local activeAppsByAdapter = {}

local function sendLifecycleToAdapter(adapterName, appId, action)
    local def = ADAPTERS[adapterName]
    local targetRes = def and def.sendMessage and resolveStartedResource(adapterName)
    if targetRes and appId then
        pcall(def.sendMessage, targetRes, appId, {
            __framezeroLifecycle = true,
            action = action,
        })
    end
end

local function attachLifecycleHooks(adapterName, spec)
    local appId = spec.id
    local origOpen = spec.onOpen
    local origClose = spec.onClose

    spec.onOpen = function(...)
        activeAppsByAdapter[adapterName] = appId
        sendLifecycleToAdapter(adapterName, appId, "open")
        if origOpen then
            return origOpen(...)
        end
    end

    spec.onClose = function(...)
        if activeAppsByAdapter[adapterName] == appId then
            activeAppsByAdapter[adapterName] = nil
        end
        sendLifecycleToAdapter(adapterName, appId, "close")
        if origClose then
            return origClose(...)
        end
    end
    return spec
end

local registerOn

-- Reenvia os registros de um celular: apps registrados só nele e apps registrados com "auto".
-- Resends a phone's registrations: apps registered only on it and apps registered with "auto".
local function refreshAdapter(adapterName)
    for appResource, adapters in pairs(registeredByResource) do
        local byId = adapters[adapterName]
        local autoMap = autoApps[appResource]
        if byId and GetResourceState(appResource) == "started" then
            for appId, entry in pairs(byId) do
                if not (autoMap and autoMap[appId]) then
                    registerOn(adapterName, appResource, entry.spec)
                end
            end
        end
    end
    for appResource, specMap in pairs(autoApps) do
        if GetResourceState(appResource) == "started" then
            if resolveStartedResource(adapterName) then
                for _, spec in pairs(specMap) do
                    registerOn(adapterName, appResource, spec)
                end
            end
        end
    end
end

local function ensureKeepAlive(adapterName)
    if keepAliveStarted[adapterName] then return end
    keepAliveStarted[adapterName] = true
    CreateThread(function()
        while true do
            local def = ADAPTERS[adapterName]
            Wait((def and def.keepAlive) or 120000)
            if resolveStartedResource(adapterName) then
                refreshAdapter(adapterName)
            end
        end
    end)
end

registerOn = function(adapterName, appResource, spec)
    local def = ADAPTERS[adapterName]
    if not def then
        return false, "unknown adapter: " .. tostring(adapterName)
    end

    local finalSpec = attachLifecycleHooks(adapterName, specFor(adapterName, spec))
    local targetRes = resolveStartedResource(adapterName)

    -- Fica guardado mesmo com o celular parado: quando ele iniciar, o registro é refeito.
    -- Kept even while the phone is stopped: when it starts, the registration is redone.
    registeredByResource[appResource] = registeredByResource[appResource] or {}
    registeredByResource[appResource][adapterName] = registeredByResource[appResource][adapterName] or {}
    registeredByResource[appResource][adapterName][finalSpec.id] = {
        id        = finalSpec.id,
        spec      = finalSpec,
        targetRes = targetRes,
    }

    if not targetRes then
        return false, adapterName .. " not started"
    end

    if def.keepAlive then
        ensureKeepAlive(adapterName)
    end

    local ok, registered, err = pcall(def.register, targetRes, appResource, finalSpec)
    if not ok then
        return false, registered
    end

    -- Aviso opcional ao app: roda a cada registro bem-sucedido (inclusive quando o celular reinicia).
    -- Optional notice to the app: runs on every successful registration (including when the phone restarts).
    if registered and type(finalSpec.onRegistered) == "function" then
        pcall(finalSpec.onRegistered, adapterName, targetRes)
    end
    return registered, err
end

-- Alguns celulares só aceitam apps alguns instantes depois de iniciar. Se recusar de primeira,
-- tenta de novo algumas vezes (1.5s, 3.5s, 6s) antes de avisar no console.
-- Some phones only accept apps a few moments after starting. If it refuses at first,
-- it retries a few times (1.5s, 3.5s, 6s) before warning in the console.
local RETRY_DELAYS = { 1500, 3500, 6000 }

local function stillWanted(appResource, adapterName, spec)
    local autoMap = autoApps[appResource]
    if autoMap and autoMap[spec.id] == spec then return true end
    local byId = registeredByResource[appResource] and registeredByResource[appResource][adapterName]
    return byId ~= nil and byId[spec.id] ~= nil
end

local function registerWithRetry(adapterName, appResource, spec, attempt)
    attempt = attempt or 1
    local ok, err = registerOn(adapterName, appResource, spec)
    if ok or not resolveStartedResource(adapterName) then
        return ok, err
    end

    local delay = RETRY_DELAYS[attempt]
    if not delay then
        print(("^1[framezero_bridge] %s recusou o app %s: %s^0"):format(adapterName, tostring(spec.id), tostring(err)))
        return false, err
    end

    SetTimeout(delay, function()
        if GetResourceState(appResource) ~= "started" or not stillWanted(appResource, adapterName, spec) then
            return
        end
        registerWithRetry(adapterName, appResource, spec, attempt + 1)
    end)
    return ok, err
end

local registeredToggleEvents = {}

function PhoneApps.RegisterAdapter(name, def)
    if type(name) ~= "string" or name == "" or name == "auto" then
        return false, "invalid adapter name"
    end
    if type(def) ~= "table" or type(def.register) ~= "function" then
        return false, "adapter needs a register function"
    end

    local copy = {}
    for k, v in pairs(def) do copy[k] = v end
    copy.resources = (type(def.resources) == "table" and #def.resources > 0) and def.resources or { name }

    if not ADAPTERS[name] then
        ADAPTER_ORDER[#ADAPTER_ORDER + 1] = name
    end
    ADAPTERS[name] = copy

    if type(copy.toggleEvent) == "string" and copy.toggleEvent ~= "" then
        local evKey = copy.toggleEvent .. "::" .. name
        if not registeredToggleEvents[evKey] then
            registeredToggleEvents[evKey] = true
            AddEventHandler(copy.toggleEvent, function(isOpen)
                local appId = activeAppsByAdapter[name]
                if appId then
                    sendLifecycleToAdapter(name, appId, isOpen and "open" or "close")
                end
            end)
        end
    end

    -- Apps registrados com "auto" antes do celular ser cadastrado entram agora.
    -- Apps registered with "auto" before the phone was registered are added now.
    if resolveStartedResource(name) then
        refreshAdapter(name)
    end
    return true
end

function PhoneApps.IsStarted(adapterName)
    if adapterName == nil or adapterName == "auto" then
        return #PhoneApps.GetStarted() > 0
    end
    return resolveStartedResource(adapterName) ~= nil
end

function PhoneApps.GetStarted()
    local list = {}
    for _, name in ipairs(ADAPTER_ORDER) do
        if resolveStartedResource(name) then
            list[#list + 1] = name
        end
    end
    return list
end

function PhoneApps.DebugDump()
    local autoList = {}
    for appRes, specMap in pairs(autoApps) do
        local ids = {}
        for id in pairs(specMap) do
            ids[#ids + 1] = tostring(id)
        end
        table.sort(ids)
        autoList[#autoList + 1] = ("%s:[%s]"):format(tostring(appRes), table.concat(ids, ","))
    end
    table.sort(autoList)
    return {
        startedPhones = PhoneApps.GetStarted(),
        autoApps = autoList,
    }
end

function PhoneApps.Register(adapterName, spec)
    if type(spec) ~= "table" or not spec.id or not spec.name then
        return false, "invalid spec"
    end

    local appResource = spec.resource or GetInvokingResource() or GetCurrentResourceName()

    if adapterName == nil or adapterName == "auto" then
        autoApps[appResource] = autoApps[appResource] or {}
        autoApps[appResource][spec.id] = spec

        local registered = {}
        for _, name in ipairs(ADAPTER_ORDER) do
            if resolveStartedResource(name) then
                local ok = registerWithRetry(name, appResource, spec)
                if ok then
                    registered[#registered + 1] = name
                end
            end
        end
        -- Sem celular iniciado ainda não é erro: o app entra quando o celular iniciar.
        -- No started phone yet is not an error: the app is added when the phone starts.
        return true, registered
    end

    return registerWithRetry(adapterName, appResource, spec)
end

function PhoneApps.Unregister(adapterName, appId, appResource)
    appResource = appResource or GetInvokingResource() or GetCurrentResourceName()
    local entries = registeredByResource[appResource]

    if adapterName == "all" or adapterName == "auto" or not adapterName then
        if appId then
            if autoApps[appResource] then
                autoApps[appResource][appId] = nil
                if not next(autoApps[appResource]) then
                    autoApps[appResource] = nil
                end
            end
            if entries then
                for name, byId in pairs(entries) do
                    local entry = byId[appId]
                    local targetRes = resolveStartedResource(name) or (entry and entry.targetRes)
                    local def = ADAPTERS[name]
                    if targetRes and def and def.unregister then
                        pcall(def.unregister, targetRes, appId)
                    end
                    byId[appId] = nil
                end
            end
        else
            autoApps[appResource] = nil
            if entries then
                for name, byId in pairs(entries) do
                    local targetRes = resolveStartedResource(name)
                    local def = ADAPTERS[name]
                    if def and def.unregister then
                        for id, entry in pairs(byId) do
                            local res = targetRes or entry.targetRes
                            if res then
                                pcall(def.unregister, res, id)
                            end
                        end
                    end
                end
                registeredByResource[appResource] = nil
            end
        end
        return true
    end

    local byId = entries and entries[adapterName]
    local targetRes = resolveStartedResource(adapterName)
    local def = ADAPTERS[adapterName]
    if byId then
        if appId then
            local entry = byId[appId]
            local res = targetRes or (entry and entry.targetRes)
            if res and def and def.unregister then
                pcall(def.unregister, res, appId)
            end
            byId[appId] = nil
        else
            for id, entry in pairs(byId) do
                local res = targetRes or entry.targetRes
                if res and def and def.unregister then
                    pcall(def.unregister, res, id)
                end
            end
            entries[adapterName] = nil
        end
    elseif targetRes and appId and def and def.unregister then
        pcall(def.unregister, targetRes, appId)
    end
    return true
end

function PhoneApps.SendMessage(appId, payload)
    if not appId then return false end
    local sent = false
    for _, name in ipairs(ADAPTER_ORDER) do
        local def = ADAPTERS[name]
        local targetRes = def and def.sendMessage and resolveStartedResource(name)
        if targetRes and pcall(def.sendMessage, targetRes, appId, payload) then
            sent = true
        end
    end
    return sent
end

-- Notificação do app pelo próprio celular. Retorna true se algum celular mostrou o banner.
-- App notification through the phone itself. Returns true if any phone showed the banner.
function PhoneApps.Notify(appId, title, text)
    if not appId then return false end
    local shown = false
    for _, name in ipairs(ADAPTER_ORDER) do
        local def = ADAPTERS[name]
        local targetRes = def and def.notify and resolveStartedResource(name)
        if targetRes and pcall(def.notify, targetRes, appId, title, text) then
            shown = true
        end
    end
    return shown
end

-- Abre ou fecha o primeiro celular que aceitar / Opens or closes the first phone that accepts
function PhoneApps.SetOpen(isOpen)
    for _, name in ipairs(ADAPTER_ORDER) do
        local def, phone = ADAPTERS[name], resolveStartedResource(name)
        if phone and def.setOpen and pcall(def.setOpen, phone, isOpen == true) then return true end
    end
    return false
end

function PhoneApps.IsOpen()
    for _, name in ipairs(ADAPTER_ORDER) do
        local def, phone = ADAPTERS[name], resolveStartedResource(name)
        if phone and def.isOpen then
            local ok, open = pcall(def.isOpen, phone)
            if ok and open == true then return true end
        end
    end
    return false
end

-- Celular iniciado (ou reiniciado) depois do app: registra de novo (em 300ms e 2500ms para cobrir ordem de start).
-- Phone started (or restarted) after the app: registers again (at 300ms and 2500ms to cover the start order).
AddEventHandler("onClientResourceStart", function(startedRes)
    for _, adapterName in ipairs(ADAPTER_ORDER) do
        for _, candidate in ipairs(ADAPTERS[adapterName].resources) do
            if startedRes == candidate then
                for _, delay in ipairs({ 300, 2500 }) do
                    SetTimeout(delay, function()
                        if GetResourceState(startedRes) == "started" then
                            refreshAdapter(adapterName)
                        end
                    end)
                end
                break
            end
        end
    end
end)

-- Permite que um celular solicite reenvio imediato de todos os apps registrados (ex.: ao terminar login ou carregar NUI).
-- Lets a phone request an immediate resend of all registered apps (e.g. after login or NUI load).
AddEventHandler("framezero_bridge:phoneApps:refresh", function(adapterName)
    if type(adapterName) == "string" and ADAPTERS[adapterName] then
        if resolveStartedResource(adapterName) then
            refreshAdapter(adapterName)
        end
        return
    end
    for _, name in ipairs(ADAPTER_ORDER) do
        if resolveStartedResource(name) then
            refreshAdapter(name)
        end
    end
end)

AddEventHandler("onClientResourceStop", function(stoppedRes)
    if registeredByResource[stoppedRes] or autoApps[stoppedRes] then
        PhoneApps.Unregister("all", nil, stoppedRes)
    end
end)
