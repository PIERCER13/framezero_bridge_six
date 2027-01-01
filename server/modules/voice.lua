--[[
    FRAMEZERO BRIDGE - VOZ (SERVIDOR) / VOICE (SERVER)

    [PT] Canal de ligação e de rádio. Usa o zex_proximity (ZexM), o pma-voice ou o mumble-voip, que têm
         as mesmas funções.
    [EN] Call and radio channels. Uses zex_proximity (ZexM), pma-voice or mumble-voip, which share the
         same functions.
]]
framezero.Voice = {}

local function active()
    for _, name in ipairs({ "zex_proximity", "pma-voice", "mumble-voip" }) do
        if framezero.IsStarted(name) then return name end
    end
    return nil
end

local METHODS = {
    call = { default = "setPlayerCall", ["mumble-voip"] = "SetCallChannel" },
    radio = { default = "setPlayerRadio", ["mumble-voip"] = "SetRadioChannel" },
}

local function join(kind, src, channel)
    src, channel = tonumber(src), tonumber(channel) or 0
    local name = active()
    if not name or not src or not GetPlayerName(src) then return false end
    local method = METHODS[kind][name] or METHODS[kind].default
    local ok, accepted = pcall(function() return exports[name][method](exports[name], src, channel) end)
    return ok and accepted ~= false
end

function framezero.Voice.GetName() return active() or "none" end

-- Canal 0 = sai da ligação ou do rádio / Channel 0 = leaves the call or the radio
function framezero.Voice.SetCallChannel(src, channel) return join("call", src, channel) end
function framezero.Voice.SetRadioChannel(src, channel) return join("radio", src, channel) end

function framezero.Voice.SetMute(src, muted)
    src = tonumber(src)
    if not src or not GetPlayerName(src) or type(MumbleSetPlayerMuted) ~= "function" then return false end
    return pcall(MumbleSetPlayerMuted, src, muted == true)
end
