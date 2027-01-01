--[[
    FRAMEZERO BRIDGE - CELULARES DO ZEXM / ZEXM PHONES

    [PT] Instala os apps dos scripts no zex_phone e no framezero_phone. No zex_phone o app abre a página
         do script; no framezero_phone ele é um atalho que roda um comando (spec.command) ou, sem ele,
         chama spec.onOpen.
    [EN] Installs the scripts' apps on zex_phone and framezero_phone. On zex_phone the app opens the
         script page; on framezero_phone it is a shortcut that runs a command (spec.command) or, without
         one, calls spec.onOpen.
]]
local PhoneApps = framezero.PhoneApps

local function fileUrl(appResource, path)
    path = tostring(path or "")
    if path == "" or path:find("://", 1, true) then return path end
    return ("https://cfx-nui-%s/%s"):format(appResource, (path:gsub("^/+", "")))
end

PhoneApps.RegisterAdapter("framezero_phone", {
    register = function(phone, appResource, spec)
        local command = spec.command
        if not command and type(spec.onOpen) == "function" then
            command = "fzapp_" .. tostring(spec.id):gsub("[^%w_]", "_")
            RegisterCommand(command, function() spec.onOpen() end, false)
        end
        if not command then return false, "framezero_phone: spec.command ou / or spec.onOpen" end
        return exports[phone]:RegisterApp({
            id = spec.id, label = spec.name, command = command,
            icon = (spec.iconUrl or spec.iconPath) and fileUrl(appResource, spec.iconUrl or spec.iconPath) or nil,
        }) == true
    end,
    unregister = function(phone, appId) exports[phone]:UnregisterApp(appId) end,
    setOpen = function(phone, open)
        if not open then error("framezero_phone: sem export para fechar / no export to close") end
        exports[phone]:OpenPhone()
    end,
})

PhoneApps.RegisterAdapter("zex_phone", {
    register = function(phone, appResource, spec)
        return exports[phone]:addApp({
            id = spec.id, label = spec.name, icon = spec.icon or "grid", color = spec.color or "#8b5cf6",
            page = fileUrl(appResource, spec.nuiUrl or spec.uiPath or spec.ui or "web/index.html"),
        }) == true
    end,
    unregister = function(phone, appId) exports[phone]:removeApp(appId) end,
    sendMessage = function(phone, appId, payload) exports[phone]:tellApp(appId, payload) end,
    setOpen = function(phone, open)
        if open then exports[phone]:open() else exports[phone]:close() end
    end,
    isOpen = function(phone) return exports[phone]:isOpen() == true end,
})
