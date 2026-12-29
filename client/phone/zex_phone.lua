--[[
    FRAMEZERO BRIDGE - ZEX_PHONE ADAPTER (GTA VI / ZEXM)

    [PT] Registra o celular nativo zex_phone no sistema de PhoneApps da Framezero Bridge.
]]

CreateThread(function()
    local deadline = GetGameTimer() + 5000
    while (not framezero or not framezero.PhoneApps or not framezero.PhoneApps.RegisterAdapter) and GetGameTimer() < deadline do
        Wait(100)
    end
    if not framezero or not framezero.PhoneApps or not framezero.PhoneApps.RegisterAdapter then return end

    framezero.PhoneApps.RegisterAdapter("zex_phone", {
        resources = { "zex_phone" },
        register = function(targetRes, appId, spec, appResource)
            local url = spec.uiPath or "web/index.html"
            if not url:find("://", 1, true) then
                url = ("https://cfx-nui-%s/%s"):format(appResource, url:gsub("^/+", ""))
            end
            local ok = pcall(function()
                exports[targetRes]:addApp({
                    id = appId,
                    name = spec.name or appId,
                    icon = spec.icon or "grid",
                    color = spec.color or "#8b5cf6",
                    url = url,
                    page = url,
                })
            end)
            return ok
        end,
        unregister = function(targetRes, appId)
            return pcall(function() exports[targetRes]:removeApp(appId) end)
        end,
        sendMessage = function(targetRes, appId, payload)
            return pcall(function() exports[targetRes]:tellApp(appId, payload) end)
        end,
        open = function(targetRes)
            return pcall(function() exports[targetRes]:open() end)
        end,
        close = function(targetRes)
            return pcall(function() exports[targetRes]:close() end)
        end,
        isOpen = function(targetRes)
            local ok, res = pcall(function() return exports[targetRes]:isOpen() end)
            return ok and res == true
        end,
    })
end)
