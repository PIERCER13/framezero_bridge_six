--[[
    FRAMEZERO BRIDGE - CELULAR ASX (AMERICASM) / ASX PHONE (AMERICASM)

    [PT] Funções de servidor do asx-phone: número, ligação e avisos. No ZexM os celulares só têm funções
         de cliente, que ficam em client/modules/phone_zexm.lua.
    [EN] asx-phone server functions: number, call and notifications. On ZexM the phones only have client
         functions, which live in client/modules/phone_zexm.lua.
]]
local function phone(method, ...) return framezero.Asx("asx-phone", method, ...) end

local function toast(src, app, title, text)
    return (phone("SendNotification", src, tostring(app or "messages"), tostring(title or Config.PhoneSender or "Framezero"), text))
end

local function sourceOf(number)
    local ok, id = phone("GetCitizenIdByNumber", tostring(number))
    return ok and id and framezero.API.GetSource(id) or nil
end

framezero.RegisterAdapter("phone", "asx-phone", {
    priority = 100,

    detect = function() return framezero.IsStarted("asx-phone") end,

    getNumber = function(src)
        local ok, number = phone("GetPhoneNumber", src)
        return ok and number or nil
    end,

    getSourceByNumber = sourceOf,

    isInCall = function(src)
        local ok, call = phone("GetCallState", src)
        return ok and type(call) == "table" and call.callId ~= nil and call.state ~= "idle"
    end,

    notify = function(src, data) return toast(src, data.appId or data.app, data.title, data.content) end,
    emergencyAlert = function(src, data) return toast(src, data.appId or data.app, data.title, data.content) end,

    -- O asx-phone não tem envio de SMS por script: a mensagem chega como aviso
    -- asx-phone has no script SMS: the message arrives as a notification
    sendMessage = function(number, message, sender, src)
        src = src or (number and sourceOf(number))
        return src ~= nil and toast(src, "messages", sender, message)
    end,

    sendMail = function(number, mail)
        local src = number and sourceOf(number)
        return src ~= nil and toast(src, "messages", mail.sender .. " · " .. mail.subject, mail.message)
    end,
})
