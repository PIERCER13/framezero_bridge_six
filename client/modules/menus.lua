--[[
    FRAMEZERO BRIDGE - MENUS E TEXTO NA TELA / MENUS & ON-SCREEN TEXT

    [PT] Texto de interação, menu de opções, formulário e confirmação. O texto usa zex_interact, ox_lib ou
         a página da bridge. Menu e formulário precisam do ox_lib; sem ele, a confirmação usa as
         teclas de aceitar e recusar da bridge.
    [EN] Interaction text, options menu, form and confirmation. The text uses zex_interact, ox_lib or the
         bridge page. Menu and form need ox_lib; without it, the confirmation uses the bridge accept
         and decline keys.
]]
framezero.UIExtra = {}

local function activeTextUI()
    local forced = framezero.GetProviderOverride("client", "textui") or Config.TextUI or "auto"
    for _, name in ipairs({ "zex_interact", "ox_lib" }) do
        if (forced == "auto" or forced == name) and framezero.IsStarted(name)
            and not framezero.IsProviderDisabled("client", "textui", name) then return name end
    end
    return "framezero"
end

function framezero.UIExtra.ShowTextUI(text, opts)
    opts = type(opts) == "table" and opts or {}
    local mode = activeTextUI()
    if mode == "zex_interact" and pcall(function() exports.zex_interact:ShowPrompt(opts.key or 38, tostring(text or "")) end) then return true end
    if mode == "ox_lib" and pcall(function() exports.ox_lib:showTextUI(text, opts) end) then return true end
    framezero.UI.ShowText(text)
    return true
end

function framezero.UIExtra.HideTextUI()
    local mode = activeTextUI()
    if mode == "zex_interact" then pcall(function() exports.zex_interact:HidePrompt() end) end
    if mode == "ox_lib" then pcall(function() exports.ox_lib:hideTextUI() end) end
    framezero.UI.HideText()
    return true
end

local function oxLib(what)
    local forced = framezero.GetProviderOverride("client", "menu") or Config.Menu or "auto"
    if (forced == "auto" or forced == "ox_lib") and framezero.IsStarted("ox_lib") then return true end
    framezero.Log("warn", "%s precisa do ox_lib / needs ox_lib.", what)
    return false
end

-- { id, title, options = { { title, description?, icon?, disabled?, onSelect? } }, onExit? }
function framezero.UIExtra.ContextMenu(data)
    if type(data) ~= "table" or not oxLib("ContextMenu") then return false end
    local id = data.id or ("fz_menu_" .. math.random(10000, 99999))
    exports.ox_lib:registerContext({ id = id, title = data.title or "Menu", options = data.options or {}, onExit = data.onExit })
    exports.ox_lib:showContext(id)
    return true
end

-- Devolve a lista de respostas, ou nil se cancelou / Returns the list of answers, or nil if canceled
function framezero.UIExtra.InputDialog(title, rows, opts)
    if not oxLib("InputDialog") then return nil end
    return exports.ox_lib:inputDialog(title or "Input", rows or {}, opts)
end

-- Devolve "confirm" ou "cancel" / Returns "confirm" or "cancel"
function framezero.UIExtra.AlertDialog(data)
    data = type(data) == "table" and data or {}
    local title, text = data.header or data.title or "Framezero", data.content or data.message or ""
    if framezero.IsStarted("ox_lib") then
        return exports.ox_lib:alertDialog({
            header = title, content = text, centered = data.centered ~= false, cancel = data.cancel ~= false,
            labels = { confirm = data.confirmText or "Confirmar", cancel = data.cancelText or "Cancelar" },
        })
    end
    return framezero.UI.Request(title ~= "" and text ~= "" and (title .. " - " .. text) or (title .. text)) and "confirm" or "cancel"
end
