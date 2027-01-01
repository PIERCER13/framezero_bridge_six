--[[
    FRAMEZERO BRIDGE - FRAMEWORK (CLIENTE) / FRAMEWORK (CLIENT)

    [PT] O servidor decide o framework; o cliente pergunta uma vez e usa a resposta. Também mostra os
         avisos e diz quando o personagem entrou no mundo.
    [EN] The server decides the framework; the client asks once and uses the answer. It also shows the
         notifications and tells when the character entered the world.
]]
framezero.Client = { info = nil, loaded = {}, isLoaded = false }

function framezero.Client.Info()
    if not framezero.Client.info then
        framezero.Client.info = framezero.Callback.Await("info", 10000) or { framework = "standalone", notify = "framework" }
    end
    return framezero.Client.info
end

-- Notificação / Notification
local function zexNotify(kind, message, duration)
    local seconds = duration > 60 and math.floor((duration + 500) / 1000) or math.floor(duration)
    seconds = math.max(1, math.min(20, seconds))
    kind = (kind == "success" or kind == "error") and kind or "info"
    if framezero.IsStarted("framezero_notify") and pcall(function()
        exports.framezero_notify:Notify({ text = message, kind = kind, seconds = seconds })
    end) then return true end
    return framezero.IsStarted("zexframework") and pcall(function() exports.zexframework:Notify(message, kind, seconds) end)
end

local function nativeNotify(kind, message, duration)
    return type(Notify) == "function" and pcall(Notify, {
        title = "Framezero", description = message, type = kind, duration = math.max(1000, math.min(30000, duration)),
    })
end

-- Cada uma devolve true quando mostrou o aviso / Each one returns true when it showed the notification
local NOTIFY = {
    zex_notify = zexNotify,
    zexframework = zexNotify,
    ox_lib = function(kind, message, duration)
        return pcall(function()
            exports.ox_lib:notify({ description = message, type = kind == "info" and "inform" or kind, duration = duration })
        end)
    end,
    ["asx-core"] = nativeNotify,
    americasm = nativeNotify,
    vimp = function(_, message) return type(ShowNotification) == "function" and pcall(ShowNotification, message) end,
    esx = function(kind, message, duration)
        TriggerEvent("esx:showNotification", message, kind == "warning" and "info" or kind, duration)
        return true
    end,
    qbcore = function(kind, message, duration)
        TriggerEvent("QBCore:Notify", message, kind == "info" and "primary" or kind, duration)
        return true
    end,
}
NOTIFY.qbox = NOTIFY.qbcore

function framezero.Client.Notify(kind, message, duration)
    kind, message, duration = framezero.NotifyType(kind), tostring(message or ""), tonumber(duration) or 5000
    local info = framezero.Client.Info()
    local show = NOTIFY[info.notify] or NOTIFY[info.framework]
    if not show or not show(kind, message, duration) then framezero.UI.Notify(kind, message, duration) end
end

RegisterNetEvent("framezero_bridge:client:notify", function(kind, message, duration)
    framezero.Client.Notify(kind, message, duration)
end)

-- O servidor escolheu quem mostra / The server chose who shows it
RegisterNetEvent("framezero_bridge:client:notifyProvider", function(name, kind, message, duration)
    if type(message) ~= "string" then return end
    local show = NOTIFY[name]
    if show then show(framezero.NotifyType(kind), message, tonumber(duration) or 5000) end
end)

-- Personagem no mundo / Character in the world
local function playerLoaded()
    if framezero.Client.isLoaded then return end
    framezero.Client.isLoaded = true
    for _, cb in ipairs(framezero.Client.loaded) do
        local ok, err = pcall(cb)
        if not ok then framezero.Log("error", "OnPlayerLoaded: %s", tostring(err)) end
    end
end

for _, event in ipairs({
    "zex:onPlayerLoaded", "zex:onArrive",               -- ZexM
    "esx:playerLoaded", "QBCore:Client:OnPlayerLoaded", -- ESX · QBCore · Qbox
    "playerSpawned",                                    -- AmericasM · VI:MP · standalone
}) do
    AddEventHandler(event, playerLoaded)
end

-- Bridge reiniciada com o jogador já no servidor / Bridge restarted with the player already in the server
CreateThread(function()
    Wait(2000)
    if NetworkIsPlayerActive(PlayerId()) and DoesEntityExist(PlayerPedId()) then playerLoaded() end
end)
