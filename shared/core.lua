--[[
    FRAMEZERO BRIDGE - NÚCLEO COMPARTILHADO / SHARED CORE

    [PT] Cria o objeto framezero, o registro de adaptadores, logs e utilitários básicos usados por
         cliente e servidor.
    [EN] Creates the framezero object, the adapter registry, logs and basic utilities used by both
         client and server.
]]
framezero = framezero or {}

framezero.Resource = GetCurrentResourceName()
framezero.Version  = GetResourceMetadata(framezero.Resource, "version", 0) or "0.0.0"
framezero.IsServer = IsDuplicityVersion()
framezero.Ready    = false
framezero.Adapters = { framework = {}, inventory = {}, vehicles = {}, notify = {}, target = {}, progress = {}, phone = {}, dispatch = {}, doorlock = {}, fuel = {}, appearance = {}, weather = {}, medical = {} }
framezero.Active   = {}
framezero.Custom = framezero.Custom or {}
-- Tabela pública, preenchida por framezero.Publish / Public table, filled by framezero.Publish
framezero.API = framezero.API or {}
framezero.Modules = framezero.Modules or {}
local loadedModules = {}

-- Comparação de versões semver (ex.: "1.8.0" >= "1.7.2")
-- Semver version comparison (e.g. "1.8.0" >= "1.7.2")
function framezero.CompareVersions(a, b)
    local function parse(v)
        local parts = {}
        for num in tostring(v or "0.0.0"):gmatch("%d+") do
            parts[#parts + 1] = tonumber(num) or 0
        end
        return parts
    end
    local pa, pb = parse(a), parse(b)
    for i = 1, math.max(#pa, #pb) do
        local na, nb = pa[i] or 0, pb[i] or 0
        if na ~= nb then return na < nb and -1 or 1 end
    end
    return 0
end

function framezero.RequireVersion(minVersion)
    if framezero.CompareVersions(framezero.Version, minVersion) < 0 then
        local inv = GetInvokingResource() or "unknown"
        local msg = ("framezero_bridge >= %s é exigida por '%s' (atual: %s)"):format(tostring(minVersion), inv, tostring(framezero.Version))
        framezero.Log("error", msg)
        error(msg, 2)
    end
    return true
end

-- Lazy loading de módulos opcionais
-- Lazy loading of optional modules
function framezero.RegisterModule(name, loader)
    if type(name) == "string" and type(loader) == "function" then
        framezero.Modules[name] = loader
    end
end

function framezero.Require(name)
    if loadedModules[name] ~= nil then return loadedModules[name] end
    local loader = framezero.Modules[name]
    if not loader then return nil end
    local ok, mod = pcall(loader)
    if not ok then
        framezero.Log("error", "Falha ao carregar módulo '%s': %s", tostring(name), tostring(mod))
        return nil
    end
    loadedModules[name] = mod
    return mod
end

-- Convars de override e blacklist por lado/módulo / Override and blacklist convars per side/module
-- Ex.: setr framezero_bridge:provider:client:notify:force ox_lib
--      setr framezero_bridge:provider:client:notify:disabled qbcore,esx
--      setr framezero_bridge:<resource>:debug true
function framezero.GetProviderOverride(side, kind)
    side = side or (framezero.IsServer and "server" or "client")
    local v = GetConvar(("framezero_bridge:provider:%s:%s:force"):format(side, kind), "")
    if v == "" then
        v = GetConvar(("framezero_bridge:provider:%s:force"):format(kind), "")
    end
    return v ~= "" and v or nil
end

function framezero.IsProviderDisabled(side, kind, name)
    if not name or name == "" then return false end
    side = side or (framezero.IsServer and "server" or "client")
    local raw = GetConvar(("framezero_bridge:provider:%s:%s:disabled"):format(side, kind), "")
    if raw == "" then
        raw = GetConvar(("framezero_bridge:provider:%s:disabled"):format(kind), "")
    end
    if raw == "" then return false end
    local low = tostring(name):lower()
    for entry in raw:gmatch("[^,%s]+") do
        if entry:lower() == low then return true end
    end
    return false
end

function framezero.IsDebugEnabled(resName)
    local res = resName or GetInvokingResource() or framezero.Resource
    local indiv = GetConvar(("framezero_bridge:%s:debug"):format(res), "")
    if indiv == "true" or indiv == "1" then return true end
    if indiv == "false" or indiv == "0" then return false end
    local glob = GetConvar("framezero_bridge:debug", "")
    if glob == "true" or glob == "1" then return true end
    if glob == "false" or glob == "0" then return false end
    return Config.Debug == true
end

-- Hot-reload de configurações (OnSettings) / Settings hot-reload (OnSettings)
local settingsListeners = {}

function framezero.OnSettings(keys, cb, opts)
    if type(cb) ~= "function" then return false end
    local list = type(keys) == "table" and keys or { keys }
    settingsListeners[#settingsListeners + 1] = {
        keys = list,
        cb = cb,
        res = GetInvokingResource() or framezero.Resource,
    }
    if opts and opts.immediate then
        pcall(cb, Config, Config)
    end
    return true
end

function framezero.SetSetting(key, value)
    if type(key) ~= "string" then return false end
    local oldVal = Config[key]
    local oldSnap = { [key] = oldVal }
    Config[key] = value
    for _, listener in ipairs(settingsListeners) do
        local match = false
        for _, k in ipairs(listener.keys) do
            if k == key or k == "*" then match = true break end
        end
        if match then
            pcall(listener.cb, Config, oldSnap)
        end
    end
    if framezero.IsServer then
        TriggerClientEvent("framezero_bridge:client:settingChanged", -1, key, value)
    end
    return true
end

if not framezero.IsServer then
    RegisterNetEvent("framezero_bridge:client:settingChanged", function(key, value)
        if type(key) ~= "string" then return end
        local oldSnap = { [key] = Config[key] }
        Config[key] = value
        for _, listener in ipairs(settingsListeners) do
            local match = false
            for _, k in ipairs(listener.keys) do
                if k == key or k == "*" then match = true break end
            end
            if match then
                pcall(listener.cb, Config, oldSnap)
            end
        end
    end)
end

AddEventHandler("onResourceStop", function(res)
    for i = #settingsListeners, 1, -1 do
        if settingsListeners[i].res == res then table.remove(settingsListeners, i) end
    end
end)

-- Idioma / Language (padrão oficial: en · pt · pl · fr · es)
framezero.SupportedLocales = { "en", "pt", "pl", "fr", "es" }
local LOCALE_ALIASES = {
    en = "en", eng = "en", ["en-us"] = "en", ["en-gb"] = "en",
    pt = "pt", ptbr = "pt", ["pt-br"] = "pt", ["pt_br"] = "pt",
    pl = "pl", pol = "pl", ["pl-pl"] = "pl",
    fr = "fr", fra = "fr", ["fr-fr"] = "fr",
    es = "es", esp = "es", ["es-es"] = "es", ["es-mx"] = "es",
}

function framezero.NormalizeLocale(code)
    local raw = tostring(code or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    return LOCALE_ALIASES[raw] or "en"
end

function framezero.GetLocale()
    local cv = GetConvar("framezero_locale", "")
    if cv ~= "" then return framezero.NormalizeLocale(cv) end
    return framezero.NormalizeLocale(Config.Locale or "pt")
end

function framezero.GetSupportedLocales()
    return { "en", "pt", "pl", "fr", "es" }
end

function framezero.SetLocale(code)
    local norm = framezero.NormalizeLocale(code)
    Config.Locale = norm
    if framezero.IsServer and GlobalState then
        pcall(function() GlobalState.framezero_locale = norm end)
    end
    framezero.SetSetting("Locale", norm)
    return norm
end

if framezero.IsServer and GlobalState then
    pcall(function() GlobalState.framezero_locale = framezero.GetLocale() end)
end

local function lang()
    local code = framezero.GetLocale()
    return Locales[code] or Locales["en"] or Locales["pt"] or {}
end

function framezero.L(key, ...)
    local text = lang()[key] or (Locales["en"] and Locales["en"][key]) or key
    if select("#", ...) > 0 then return text:format(...) end
    return text
end

exports("SetLocale", framezero.SetLocale)
exports("GetSupportedLocales", framezero.GetSupportedLocales)
exports("L", framezero.L)

local TAG = "^3[framezero]^0 "
local LEVEL_COLOR = { info = "^2", warn = "^3", error = "^1", debug = "^5" }

function framezero.Log(level, message, ...)
    if level == "debug" and not framezero.IsDebugEnabled() then return end
    if select("#", ...) > 0 then message = message:format(...) end
    print(TAG .. (LEVEL_COLOR[level] or "") .. message .. "^0")
end

function framezero.Banner(lines)
    print("^3[framezero]^0 Framezero Bridge")
    for _, line in ipairs(lines) do
        print("^3[framezero]^0 " .. line)
    end
end

function framezero.RegisterAdapter(kind, name, def)
    def.name = name
    def.priority = def.priority or 0
    framezero.Adapters[kind][name] = def
end

function framezero.IsStarted(resource)
    local state = GetResourceState(resource)
    return state == "started" or state == "starting"
end

function framezero.IsRealResource(resource)
    if type(resource) ~= "string" or resource == "" then return false end
    for i = 0, GetNumResources() - 1 do
        if GetResourceByFindIndex(i) == resource then return true end
    end
    return false
end

function framezero.IsRealStarted(resource, shadowProviders)
    if not framezero.IsStarted(resource) then return false end
    if framezero.IsRealResource(resource) then return true end
    if type(shadowProviders) == "string" then
        shadowProviders = { shadowProviders }
    end
    if type(shadowProviders) == "table" then
        for _, provider in ipairs(shadowProviders) do
            if resource ~= provider and framezero.IsStarted(provider) then
                return false
            end
        end
    end
    return true
end

function framezero.SafeCall(fn, fallback)
    local ok, res = pcall(fn)
    if ok and res ~= nil then return res end
    return fallback
end

-- Forçado no convar/config, ou o detectado com maior prioridade (respeitando blacklist).
-- Forced in the convar/config, or the detected one with the highest priority (respecting the blacklist).
function framezero.SelectAdapter(kind, forced)
    local list = framezero.Adapters[kind]
    if not list then return nil end
    local side = framezero.IsServer and "server" or "client"
    local convarForce = framezero.GetProviderOverride(side, kind)
    if convarForce then
        if convarForce == "none" then return nil end
        if not list[convarForce] then framezero.Log("error", framezero.L("adapter_unknown"), convarForce, kind) end
        return list[convarForce]
    end
    if forced and forced ~= "auto" then
        if forced == "none" then return nil end
        if not list[forced] then framezero.Log("error", framezero.L("adapter_unknown"), forced, kind) end
        return list[forced]
    end
    local best
    for name, def in pairs(list) do
        if not framezero.IsProviderDisabled(side, kind, name) then
            if def.detect and def.detect() and (not best or def.priority > best.priority) then
                best = def
            end
        end
    end
    return best
end

-- Chama um método do adaptador ativo, avisando uma única vez quando ele não existe.
-- Calls a method of the active adapter, warning only once when it does not exist.
local warned = {}
function framezero.Call(kind, method, ...)
    local adapter = framezero.Active[kind]
    local fn = adapter and adapter[method]
    if not fn then
        local key = kind .. "." .. method
        if not warned[key] then
            warned[key] = true
            framezero.Log("warn", framezero.L("not_supported"), method, adapter and adapter.name or kind)
        end
        return nil
    end
    framezero.Log("debug", "%s.%s → %s", kind, method, adapter.name)
    return fn(...)
end

-- Nome do adaptador ativo de um tipo, ou nil / Name of the active adapter of a kind, or nil
function framezero.ActiveName(kind)
    local active = framezero.Active[kind]
    if type(active) == "table" then return active.name end
    return active
end

-- Publica uma função: entra na API, vira export direto e pode ser trocada em custom/.
-- Nomes reservados não viram export porque já existem com outro papel.
-- Publishes a function: it joins the API, becomes a direct export and can be replaced in custom/.
-- Reserved names do not become exports because they already exist with another role.
local RESERVED = { GetFramezero = true, GetAPI = true, IsReady = true, UseRegisteredItem = true }

function framezero.Publish(name, fn)
    local wrapped = function(...)
        local custom = framezero.Custom[name]
        if custom then return custom(...) end
        return fn(...)
    end
    framezero.API[name] = wrapped
    if not RESERVED[name] then exports(name, wrapped) end
end

local NOTIFY_ALIASES = {
    success = "success", sucesso = "success", verde = "success",
    error = "error", erro = "error", negado = "error", vermelho = "error",
    warning = "warning", warn = "warning", aviso = "warning", amarelo = "warning",
    info = "info", inform = "info", primary = "info", importante = "info", azul = "info",
}

function framezero.NotifyType(value)
    return NOTIFY_ALIASES[string.lower(tostring(value or "info"))] or "info"
end

function framezero.PositiveInt(value)
    local n = math.floor(tonumber(value) or 0)
    return n > 0 and n or nil
end

function framezero.Trim(text)
    return (tostring(text or ""):gsub("^%s*(.-)%s*$", "%1"))
end

-- Lê um JSON sem quebrar o script quando o texto vem vazio ou inválido
-- Reads a JSON without breaking the script when the text is empty or invalid
function framezero.DecodeJson(text)
    if type(text) == "table" then return text end
    if type(text) ~= "string" or text == "" then return nil end
    local ok, data = pcall(json.decode, text)
    return ok and type(data) == "table" and data or nil
end
