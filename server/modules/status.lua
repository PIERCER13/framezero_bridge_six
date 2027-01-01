--[[
    FRAMEZERO BRIDGE - DIAGNÓSTICO / DIAGNOSTICS

    [PT] Comando fzstatus, pelo console do servidor ou por admin no jogo com a ACE command.fzstatus.
    [EN] The fzstatus command, from the server console or an in-game admin with ACE command.fzstatus.
]]
local FIELDS = {
    "version", "platform", "framework", "inventory", "vehicles", "notify", "phone",
    "dispatch", "doorlock", "appearance", "weather", "voice", "medical",
}

RegisterCommand("fzstatus", function(src)
    if src ~= 0 and not IsPlayerAceAllowed(src, "command.fzstatus") then return end

    local info = framezero.API.Info()
    local lines = { ("FRAMEZERO BRIDGE - ready: %s"):format(tostring(framezero.Ready)) }
    for _, field in ipairs(FIELDS) do
        lines[#lines + 1] = ("%-12s %s"):format(field, tostring(info[field] or "none"))
    end
    lines[#lines + 1] = ("%-12s %s"):format("locale", framezero.GetLocale())
    lines[#lines + 1] = ("%-12s %s"):format("debug", tostring(framezero.IsDebugEnabled()))

    for _, line in ipairs(lines) do
        print("^3[framezero]^0 " .. line)
        if src ~= 0 then TriggerClientEvent("chat:addMessage", src, { args = { "[fzstatus]", line } }) end
    end
end, true)
