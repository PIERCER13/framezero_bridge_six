--[[
    FRAMEZERO BRIDGE - API DO CLIENTE / CLIENT API

    [PT] Funções públicas do cliente. Toda função daqui vira export direto e pode ser trocada em
         custom/client.lua:
             local framezero = exports.framezero_bridge:GetFramezero()
             if framezero.Progress("Fabricando", 5000) then ... end
    [EN] Public client functions. Every function here becomes a direct export and can be replaced in
         custom/client.lua:
             local framezero = exports.framezero_bridge:GetFramezero()
             if framezero.Progress("Crafting", 5000) then ... end
]]
local API = {}

local function useOxLib(setting)
    return setting == "ox_lib" or (setting == "auto" and framezero.IsStarted("ox_lib"))
end

local NOTIFY_KINDS = {
    info = true, inform = true, success = true, ok = true,
    error = true, danger = true, warning = true, warn = true,
    money = true, announce = true, importante = true, aviso = true,
    negado = true, sucesso = true, primary = true,
}

local function normalizeNotifyArgs(kind, message, duration)
    if type(kind) == "table" then
        return kind.type or kind.kind or "info", kind.message or kind.text or kind.description or "", kind.duration or duration
    end
    if type(kind) == "string" and not NOTIFY_KINDS[kind:lower()] then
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
    return kind or "info", tostring(message or ""), duration
end

-- Interface
function API.Notify(kind, message, duration)
    kind, message, duration = normalizeNotifyArgs(kind, message, duration)
    if message == "" or NOTIFY_KINDS[message:lower()] then return end
    framezero.Client.Notify(kind, message, duration)
end

-- Barra de progresso. Retorna true se completou.
-- opts: { canCancel = bool, disableControls = bool }
-- Progress bar. Returns true if it completed.
function API.Progress(label, duration, opts)
    opts = opts or {}
    if useOxLib(Config.Progress) then
        return exports.ox_lib:progressBar({
            label = label,
            duration = duration,
            canCancel = opts.canCancel == true,
            disable = { move = opts.disableMove == true, combat = opts.disableControls ~= false, car = opts.disableCar == true },
        }) == true
    end
    return framezero.UI.Progress(label, duration, opts)
end

function API.ShowText(text, opts) return framezero.UIExtra.ShowTextUI(text, opts) end
function API.HideText() return framezero.UIExtra.HideTextUI() end

-- UI complementar: ContextMenu, InputDialog multi-campo, AlertDialog / Complementary UI: ContextMenu, multi-field InputDialog, AlertDialog
API.ShowTextUI = API.ShowText
API.HideTextUI = API.HideText
API.ContextMenu = function(data) return framezero.UIExtra.ContextMenu(data) or false end
API.InputDialog = function(title, rows, opts) return framezero.UIExtra.InputDialog(title, rows, opts) or nil end
API.AlertDialog = function(data) return framezero.UIExtra.AlertDialog(data) or "cancel" end

-- Callbacks e jogador
-- Chama um callback registrado no servidor com framezero.RegisterCallback
-- Callbacks and player
-- Calls a callback registered on the server with framezero.RegisterCallback
function API.TriggerCallback(name, timeoutMs, ...)
    return framezero.Callback.Await(name, timeoutMs, ...)
end

-- Responde a pedidos do servidor (framezero.AwaitClient). O handler recebe (respond, ...).
-- Answers requests from the server (framezero.AwaitClient). The handler receives (respond, ...).
API.RegisterCallback = framezero.Callback.Register

function API.OnPlayerLoaded(cb)
    framezero.Client.loaded[#framezero.Client.loaded + 1] = cb
    if framezero.Client.isLoaded then CreateThread(cb) end
end

function API.IsLoaded()
    return framezero.Client.isLoaded
end

function API.Info()
    return framezero.Client.Info()
end

-- Minigames e Hacking / Minigames and Hacking
API.Minigame = function(gameType, ...) return framezero.ExecuteMinigame(gameType, ...) end
API.StartHack = API.Minigame

-- Alerta Policial (Dispatch) e Trancas (Doorlock) / Police Alert (Dispatch) and Locks (Doorlock)
API.Dispatch = function(data) return framezero.ClientDispatch(data) end
API.SetDoorState = function(doorId, locked, options) return framezero.Doorlock.SetState(doorId, locked, options) end

-- Streaming & Assets
API.AwaitLoad = function(checkFn, errorMsg, timeoutMs) return framezero.AwaitLoad(checkFn, errorMsg, timeoutMs) end
API.LoadModel = function(model, timeoutMs) return framezero.LoadModel(model, timeoutMs) end
API.LoadAnim = function(dict, timeoutMs) return framezero.LoadAnim(dict, timeoutMs) end
API.LoadPtfx = function(asset, timeoutMs) return framezero.LoadPtfx(asset, timeoutMs) end
API.GetItemImage = function(item) return framezero.GetItemImage(item) end

-- Peds & NPCs
API.CreatePed = function(data) return framezero.CreatePed(data) end
API.CreatePedAtPoint = function(data) return framezero.CreatePedAtPoint(data) end

-- Jogador (Gênero & Estados) / Player (Gender & States)
API.GetGender = function()
    return GetEntityModel(PlayerPedId()) == GetHashKey("mp_f_freemode_01") and "Female" or "Male"
end

function API.IsRestrained()
    local st = LocalPlayer and LocalPlayer.state
    if st then
        for _, k in ipairs({ "isHandcuffed", "isCuffed", "handcuffed", "cuffed", "isZipTied", "isZiptied", "ziptied", "escorted", "isEscorted" }) do
            if st[k] == true then return true end
        end
    end
    local ped = PlayerPedId()
    return ped ~= 0 and IsPedCuffed(ped)
end

function API.IsPlayerDead()
    if type(GetResourceState) == "function" and GetResourceState("zexframework") == "started" then
        local okZ, zDead = pcall(function() return exports.zexframework:IsDead() end)
        if okZ then return zDead == true end
    end
    local st = LocalPlayer and LocalPlayer.state
    if st and (st.isDead or st.dead or st.isLastStand or st.inLastStand) then return true end
    local ped = PlayerPedId()
    if not ped or ped == 0 then return false end
    if type(IsEntityDead) == "function" and IsEntityDead(ped) then return true end
    local hp = type(GetEntityHealth) == "function" and (tonumber(GetEntityHealth(ped)) or 100) or 100
    local maxHp = type(GetEntityMaxHealth) == "function" and (tonumber(GetEntityMaxHealth(ped)) or 100) or 100
    if maxHp >= 150 then
        return hp <= 101
    end
    return hp <= 0
end

local function qbJob(j)
    return {
        name = j.name, label = j.label or j.name, grade = j.grade and j.grade.level or 0,
        gradeLabel = j.grade and j.grade.name, isboss = j.isboss == true, onDuty = j.onduty ~= false,
    }
end

function API.GetJob()
    local info = API.Info()
    local fw = info and info.framework
    if fw == "qbox" and framezero.IsStarted("qbx_core") then
        local ok, pd = pcall(function() return exports.qbx_core:GetPlayerData() end)
        local j = ok and pd and pd.job
        if j then return qbJob(j) end
    elseif fw == "qbcore" and framezero.IsStarted("qb-core") then
        local ok, pd = pcall(function() return exports["qb-core"]:GetCoreObject().Functions.GetPlayerData() end)
        local j = ok and pd and pd.job
        if j then return qbJob(j) end
    elseif fw == "esx" and framezero.IsStarted("es_extended") then
        local ok, pd = pcall(function() return exports["es_extended"]:getSharedObject().GetPlayerData() end)
        local j = ok and pd and pd.job
        if j then
            return {
                name = j.name,
                label = j.label or j.name,
                grade = tonumber(j.grade) or 0,
                gradeLabel = j.grade_label,
                isboss = j.grade_name == "boss",
                onDuty = j.onDuty ~= false,
            }
        end
    end
    return API.TriggerCallback("framezero_bridge:clientJob", 4000)
end

-- Saciedade de 0 a 100 (100 = satisfeito) / Satiety from 0 to 100 (100 = full)
function API.GetNeeds()
    local state, out, missing = LocalPlayer.state, {}, false
    for _, name in ipairs({ "hunger", "thirst", "stress" }) do
        local value = tonumber(state[name])
        out[name] = value and math.max(0, math.min(100, math.floor(value))) or nil
        missing = missing or (out[name] == nil and name ~= "stress")
    end
    if not missing then return out end
    local answer = API.TriggerCallback("framezero_bridge:clientNeeds", 2500)
    for name, value in pairs(type(answer) == "table" and answer or {}) do out[name] = out[name] or value end
    return out
end

-- Fechar Inventário Ativo / Close active inventory
function API.CloseInventory()
    if framezero.IsStarted("ox_inventory") then
        pcall(function() exports.ox_inventory:closeInventory() end)
    elseif framezero.IsStarted("framezero_inventory") then
        pcall(function() exports.framezero_inventory:Close() end)
    elseif framezero.IsStarted("qb-inventory") then
        TriggerEvent("inventory:client:close")
    end
    SetNuiFocus(false, false)
end

-- Impede de abrir o inventário durante uma ação / Blocks opening the inventory during an action
function API.SetInventoryBusy(busy)
    busy = busy == true
    if framezero.IsStarted("ox_inventory") then
        LocalPlayer.state.invBusy = busy
    elseif framezero.IsStarted("qb-inventory") then
        LocalPlayer.state:set("inv_busy", busy, true)
    elseif busy then
        API.CloseInventory()
    end
end

RegisterNetEvent("framezero_bridge:client:closeInventory", function()
    API.CloseInventory()
end)

-- Anticheat (evita falsos positivos de teleporte, godmode, armas, invisibilidade)
-- Anticheat (avoids false positives for teleport, godmode, weapons, invisibility)
API.Anticheat = framezero.Anticheat

-- Chaves de Veículos (Client) / Vehicle Keys (Client)
API.GiveVehicleKeys = function(plate, veh) return framezero.VehicleKeys.Give(plate, veh) end
API.RemoveVehicleKeys = function(plate) return framezero.VehicleKeys.Remove(plate) end
API.HasVehicleKeys = function(plate) return framezero.VehicleKeys.Has(plate) end
API.LockVehicle = function(veh, locked) return framezero.VehicleKeys.Lock(veh, locked) end

-- Combustível (Fuel) / Fuel
API.GetFuel = function(veh) return framezero.Fuel.Get(veh) or 0.0 end
API.SetFuel = function(veh, amount) return framezero.Fuel.Set(veh, amount) or false end
API.GetFuelName = function() return framezero.Fuel.GetName() or "native" end

-- Propriedades e Deformação de Veículos / Vehicle Properties and Deformation
API.GetVehicleProps = function(veh) return framezero.VehicleProps.Get(veh) or nil end
API.SetVehicleProps = function(veh, props) return framezero.VehicleProps.Set(veh, props) or false end
API.SaveVehicleDeformation = function(veh) return framezero.VehicleProps.SaveDeformation(veh) or {} end
API.ApplyVehicleDeformation = function(veh, def) return framezero.VehicleProps.ApplyDeformation(veh, def) or false end

-- Aparência / Roupas
API.GetAppearance = function(ped) return framezero.Appearance.Get(ped) or nil end
API.SetAppearance = function(data, ped) return framezero.Appearance.Set(data, ped) or false end

-- Clima / Tempo local (Client)
API.SetWeatherSync = function(enabled) return framezero.Weather.SetSyncEnabled(enabled) or false end
API.SetLocalWeather = function(weatherType) return framezero.Weather.SetLocalWeather(weatherType) or false end
API.SetLocalTime = function(hour, minute) return framezero.Weather.SetLocalTime(hour, minute) or false end

-- Mundo / Dev tools (Blips, Raycast, Placer, DUI)
API.AddBlipForCoords = function(coords, opts) return framezero.World.AddBlipForCoords(coords, opts) end
API.AddBlipForEntity = function(entity, opts) return framezero.World.AddBlipForEntity(entity, opts) end
API.AddBlipForRadius = function(coords, radius, opts) return framezero.World.AddBlipForRadius(coords, radius, opts) end
API.AddBlipForArea = function(coords, w, h, opts) return framezero.World.AddBlipForArea(coords, w, h, opts) end
API.RemoveBlip = function(blip) return framezero.World.RemoveBlip(blip) end
API.Raycast = function(dist, flags, ignore) return framezero.World.Raycast(dist, flags, ignore) end
API.PlaceObject = function(model, opts) return framezero.World.PlaceObject(model, opts) end
API.CreateDuiSurface = function(url, w, h, txd, txn) return framezero.World.CreateDuiSurface(url, w, h, txd, txn) end

-- Versão, Hot-Reload e Utilitários / Version, Hot-Reload and Utilities
API.RequireVersion = framezero.RequireVersion
API.OnSettings = framezero.OnSettings
API.SetSetting = framezero.SetSetting
API.Utils = framezero.Utils
API.Hooks = framezero.Hooks
API.Cooldown = framezero.Cooldown
API.Require = framezero.Require

-- Voz, Emotes, Som 3D e Menu Radial / Voice, Emotes, 3D Sound and Radial Menu
API.SetCallChannel = function(ch) return framezero.Voice.SetCallChannel(ch) or false end
API.SetRadioChannel = function(ch) return framezero.Voice.SetRadioChannel(ch) or false end
API.GetVoiceRange = function() return framezero.Voice.GetVoiceRange() or nil end
API.SetVoiceMute = function(muted) return framezero.Voice.SetMute(muted) or false end
API.PlayEmote = function(name) return framezero.Emotes.Play(name) or false end
API.CancelEmote = function() return framezero.Emotes.Cancel() or false end
API.PlaySound3D = function(name, vol, coords, dist) return framezero.Sound.Play(name, vol, coords, dist) or false end
API.StopSound3D = function(id) return framezero.Sound.Stop(id) or false end
API.AddRadialItem = function(id, item) return framezero.Radial.Add(id, item) or false end
API.RemoveRadialItem = function(id) return framezero.Radial.Remove(id) or false end

-- Helpers extras & Prefs (KVP) / Extra helpers & client prefs (KVP)
API.GetCamDirection = function() return framezero.Helpers.GetCamDirection() end
API.GetClosestEntity = function(pool, coords, maxDist) return framezero.Helpers.GetClosestEntity(pool, coords, maxDist) end
API.GetClosestVehiclesInfo = function(coords, radius) return framezero.Helpers.GetClosestVehiclesInfo(coords, radius) or {} end
API.ShowScaleformMessage = function(title, sub, dur) return framezero.Helpers.ShowScaleformMessage(title, sub, dur) or false end
API.PlayCutscene = function(name, dur) return framezero.Helpers.PlayCutscene(name, dur) or false end
API.GetPedHeadshot = function(ped, timeout) return framezero.Helpers.GetPedHeadshot(ped, timeout) end
API.DrawKeyHints = function(hints) return framezero.Helpers.DrawKeyHints(hints) end
API.CopyToClipboard = function(text) return framezero.Helpers.CopyToClipboard(text) or false end
API.GetPref = function(key, def) return framezero.Prefs.Get(key, def) or def end
API.SetPref = function(key, val) return framezero.Prefs.Set(key, val) or false end
API.DeletePref = function(key) return framezero.Prefs.Delete(key) or false end

-- Limpeza segura e Câmera de close-up / Safe cleanup & Close-up camera
API.TrackEntity = function(ent, res) return framezero.Cleanup.TrackEntity(ent, res) or false end
API.TrackBlip = function(blip, res) return framezero.Cleanup.TrackBlip(blip, res) or false end
API.ReleaseCleanup = function(res) return framezero.Cleanup.Release(res) end
API.StartCloseup = function(ent, opts) return framezero.Closeup.Start(ent, opts) or false end
API.StopCloseup = function(easeTime) return framezero.Closeup.Stop(easeTime) or false end

-- BossMenu & Attach / BossMenu & Prop Attach
API.OpenBossMenu = function(jobName) return framezero.BossMenu.Open(jobName) or false end
API.AttachProp = function(ped, model, bone, pos, rot, opts) return framezero.Attach.Prop(ped, model, bone, pos, rot, opts) end
API.DetachProp = function(id) return framezero.Attach.Detach(id) or false end
API.ClearAttachedProps = function() return framezero.Attach.ClearAll() end

-- Barras de tempo, Diálogo NPC e Ferramentas de dev / Timer bars, NPC dialogue and Dev tools
API.SetTimerBar = function(id, opts) return framezero.TimerBars.Set(id, opts) or false end
API.RemoveTimerBar = function(id) return framezero.TimerBars.Remove(id) or false end
API.ClearTimerBars = function() return framezero.TimerBars.Clear() or false end
API.OpenDialogue = function(npc, data) return framezero.Dialogue.Open(npc, data) or false end
API.CloseDialogue = function() return framezero.Dialogue.Close() or false end
API.EditGizmo = function(entity, opts) return framezero.Gizmo.Edit(entity, opts) end
API.StartZoneCreator = function(opts) return framezero.ZoneCreator.Start(opts) end
API.SpawnShell = function(model, coords, heading) return framezero.Shells.Spawn(model, coords, heading) end
API.EnterShell = function(shell, offset) return framezero.Shells.Enter(shell, offset) or false end
API.RemoveShell = function(shell) return framezero.Shells.Remove(shell) or false end

-- Celular / Phone
function API.GetActivePhone()
    if Config.Phone == "none" then return nil end
    if Config.Phone ~= "auto" then return framezero.PhoneApps.IsStarted(Config.Phone) and Config.Phone or nil end
    return framezero.PhoneApps.GetStarted()[1]
end

function API.IsPhoneStarted(adapterName) return framezero.PhoneApps.IsStarted(adapterName) end
function API.IsPhoneOpen() return framezero.PhoneApps.IsOpen() end
function API.OpenPhone() return framezero.PhoneApps.SetOpen(true) end
function API.ClosePhone() return framezero.PhoneApps.SetOpen(false) end

-- Nenhum celular de GTA 6 abre direto em um app: abre a tela inicial
-- No GTA 6 phone opens straight into an app: it opens the home screen
function API.OpenPhoneApp(appId)
    return type(appId) == "string" and appId ~= "" and framezero.PhoneApps.SetOpen(true)
end

function API.RegisterPhoneApp(adapterName, spec)
    if type(spec) == "table" and not spec.resource then
        spec.resource = GetInvokingResource() or GetCurrentResourceName()
    end
    return framezero.PhoneApps.Register(adapterName, spec)
end

function API.UnregisterPhoneApp(adapterName, appId)
    return framezero.PhoneApps.Unregister(adapterName, appId, GetInvokingResource() or GetCurrentResourceName())
end

function API.SendPhoneAppMessage(appId, payload)
    return framezero.PhoneApps.SendMessage(appId, payload) or false
end

function API.PhoneAppNotify(appId, title, text)
    return framezero.PhoneApps.Notify(appId, title, text) or false
end

function API.SetPhoneOpen(isOpen)
    return framezero.PhoneApps.SetOpen(isOpen == true) or false
end

function API.GetStartedPhones()
    return framezero.PhoneApps.GetStarted() or {}
end

function API.GetPhoneAppsDebug()
    return framezero.PhoneApps.DebugDump() or {}
end

function API.RegisterPhoneAdapter(name, def)
    return framezero.PhoneApps.RegisterAdapter(name, def)
end

API.GetLocale = framezero.GetLocale

-- Versão da bridge / Bridge version
function API.GetVersion()
    return framezero.Version
end

-- Publicação: cada função vira export direto (exports.framezero_bridge:NomeDaFuncao), também para JS e C#
-- Publishing: each function becomes a direct export (exports.framezero_bridge:FunctionName), for JS and C# too
for name, value in pairs(API) do
    if type(value) == "function" then framezero.Publish(name, value) else framezero.API[name] = value end
end

-- As funções dos grupos viram GrupoFuncao: HooksRegister, CooldownSet, UtilsFormatCurrency
-- Group functions become GroupFunction: HooksRegister, CooldownSet, UtilsFormatCurrency
for _, group in ipairs({ "Hooks", "Cooldown", "Utils" }) do
    for name, fn in pairs(API[group]) do
        if type(fn) == "function" then exports(group .. name, fn) end
    end
end

exports("GetFramezero", function() return framezero.API end)
exports("GetAPI", function() return framezero.API end)
exports("IsReady", function() return true end)
framezero.Ready = true
