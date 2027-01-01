--[[
    FRAMEZERO BRIDGE - INTERFACE NATIVA / NATIVE UI

    [PT] Prompt, pedido (Sim/Não), barra de progresso, texto de ajuda e notificação. Usada quando o
         servidor não tem ox_lib.
    [EN] Prompt, request (Yes/No), progress bar, help text and notification. Used when the server has no
         ox_lib.
]]
framezero.UI = {}

local function strings()
    return {
        promptTitle = framezero.L("prompt_title"),
        confirm = framezero.L("prompt_confirm"),
        cancel = framezero.L("prompt_cancel"),
        requestTitle = framezero.L("request_title"),
        accept = framezero.L("accept"),
        decline = framezero.L("decline"),
        acceptKey = Config.Keys.Accept,
        declineKey = Config.Keys.Decline,
    }
end

-- Prompt (caixa de texto) / Prompt (text box)
local promptRespond

framezero.Callback.Register("prompt", function(respond, title, placeholder)
    if promptRespond then promptRespond(nil) end
    promptRespond = respond
    SendNUIMessage({ action = "prompt:open", title = title, placeholder = placeholder or "", strings = strings() })
    SetNuiFocus(true, true)
end)

local function closePrompt(value)
    if not promptRespond then return end
    local respond = promptRespond
    promptRespond = nil
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "prompt:close" })
    respond(value)
end

RegisterNUICallback("prompt:submit", function(data, cb) closePrompt(data and data.value) cb({}) end)
RegisterNUICallback("prompt:cancel", function(_, cb) closePrompt(nil) cb({}) end)

-- Request (Sim/Não com teclas) / Request (Yes/No with keys)
local requestRespond

local function closeRequest(accepted)
    if not requestRespond then return end
    local respond = requestRespond
    requestRespond = nil
    SendNUIMessage({ action = "request:close" })
    respond(accepted == true)
end

local function openRequest(respond, message, timeoutMs)
    if requestRespond then closeRequest(false) end
    requestRespond = respond
    SendNUIMessage({ action = "request:open", message = message, timeout = timeoutMs, strings = strings() })
    SetTimeout(timeoutMs or 30000, function()
        if requestRespond == respond then closeRequest(false) end
    end)
end

framezero.Callback.Register("request", openRequest)

-- Espera a resposta; use dentro de uma thread / Waits for the answer; use inside a thread
function framezero.UI.Request(message, timeoutMs)
    local done, accepted = false, false
    openRequest(function(value) done, accepted = true, value end, message, timeoutMs or 30000)
    while not done do Wait(50) end
    return accepted
end

-- Nomes de comando únicos por sessão para não colidir com outros resources
-- Command names unique per session so they do not collide with other resources
local suffix = tostring(math.random(10000, 99999))
RegisterCommand("+fz_accept_" .. suffix, function() closeRequest(true) end, false)
RegisterCommand("+fz_decline_" .. suffix, function() closeRequest(false) end, false)
RegisterKeyMapping("+fz_accept_" .. suffix, framezero.L("keymap_accept"), "keyboard", Config.Keys.Accept)
RegisterKeyMapping("+fz_decline_" .. suffix, framezero.L("keymap_decline"), "keyboard", Config.Keys.Decline)

-- Progresso / Progress
local progressActive = false

-- Retorna true se completou, false se cancelou (X ou morte)
-- Returns true if it completed, false if it was cancelled (X or death)
function framezero.UI.Progress(label, duration, opts)
    if progressActive then return false end
    opts = opts or {}
    progressActive = true
    SendNUIMessage({ action = "progress:start", label = label, duration = duration })

    local finished, cancelled = false, false
    SetTimeout(duration, function() finished = true end)
    while not finished and not cancelled do
        if opts.disableControls ~= false then
            DisableControlAction(0, 24, true)  -- atacar / attack
            DisableControlAction(0, 25, true)  -- mirar / aim
            DisableControlAction(0, 21, true)  -- correr / run
        end
        if opts.canCancel and IsControlJustPressed(0, 73) then cancelled = true end   -- X
        if IsEntityDead(PlayerPedId()) then cancelled = true end
        Wait(0)
    end

    SendNUIMessage({ action = "progress:stop", cancelled = cancelled })
    progressActive = false
    return not cancelled
end

-- Texto de ajuda e notificação / Help text and notification
function framezero.UI.ShowText(text)
    SendNUIMessage({ action = "text:show", text = text })
end

function framezero.UI.HideText()
    SendNUIMessage({ action = "text:hide" })
end

function framezero.UI.Notify(kind, message, duration)
    SendNUIMessage({ action = "notify", kind = kind, message = message, duration = duration or 5000 })
end

RegisterNetEvent(framezero.Resource .. ":notify", function(kind, message, duration)
    framezero.UI.Notify(framezero.NotifyType(kind), message, duration)
end)

-- F1 abre o guia do script que estiver na tela, mesmo quando a página não recebe a tecla
-- F1 opens the guide of the script on screen, even when the page does not receive the key
RegisterCommand("fzguide", function()
    TriggerEvent("framezero:toggleGuide")
end, false)
pcall(RegisterKeyMapping, "fzguide", "Framezero: Ajuda / Help", "keyboard", "F1")

CreateThread(function()
    local lastF1 = 0
    while true do
        if type(IsNuiFocused) == "function" and IsNuiFocused() then
            if (type(IsDisabledControlJustPressed) == "function" and IsDisabledControlJustPressed(0, 288))
                or (type(IsControlJustPressed) == "function" and IsControlJustPressed(0, 288)) then
                local now = GetGameTimer()
                if now - lastF1 > 300 then
                    lastF1 = now
                    TriggerEvent("framezero:toggleGuide")
                end
            end
            Wait(0)
        else
            Wait(250)
        end
    end
end)
