--[[
    FRAMEZERO BRIDGE - EMOTES / EMOTES

    [PT] Toca e cancela animações pelo framezero_emotes. Sem ele, só o cancelamento funciona.
    [EN] Plays and cancels animations through framezero_emotes. Without it, only canceling works.
]]
framezero.Emotes = {}

local RESOURCE = "framezero_emotes"

function framezero.Emotes.GetName()
    return framezero.IsStarted(RESOURCE) and RESOURCE or "none"
end

function framezero.Emotes.Play(name)
    if type(name) ~= "string" or name == "" or not framezero.IsStarted(RESOURCE) then return false end
    return framezero.SafeCall(function() return exports[RESOURCE]:PlayEmote(name) ~= false end, false)
end

function framezero.Emotes.Cancel()
    if framezero.IsStarted(RESOURCE) and pcall(function() exports[RESOURCE]:StopEmote() end) then return true end
    ClearPedTasks(PlayerPedId())
    return true
end
