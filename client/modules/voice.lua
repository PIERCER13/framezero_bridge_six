--[[
    FRAMEZERO BRIDGE - VOZ (CLIENTE) / VOICE (CLIENT)

    [PT] Canal de ligação, rádio e alcance da voz pelo zex_proximity (ZexM), pma-voice ou mumble-voip.
    [EN] Call and radio channels and voice range through zex_proximity (ZexM), pma-voice or mumble-voip.
]]
framezero.Voice = {}

local function active()
    for _, name in ipairs({ "zex_proximity", "pma-voice", "mumble-voip" }) do
        if framezero.IsStarted(name) then return name end
    end
    return nil
end

local METHODS = {
    call = { default = "setCallChannel", ["mumble-voip"] = "SetCallChannel" },
    radio = { default = "setRadioChannel", ["mumble-voip"] = "SetRadioChannel" },
}

local function join(kind, channel)
    local name = active()
    if not name then return false end
    local method = METHODS[kind][name] or METHODS[kind].default
    return (pcall(function() exports[name][method](exports[name], tonumber(channel) or 0) end))
end

function framezero.Voice.GetName() return active() or "none" end

-- Canal 0 = sai / Channel 0 = leaves
function framezero.Voice.SetCallChannel(channel) return join("call", channel) end
function framezero.Voice.SetRadioChannel(channel) return join("radio", channel) end

-- Alcance em metros, ou nil / Range in meters, or nil
function framezero.Voice.GetVoiceRange()
    if active() == "zex_proximity" then
        local voice = framezero.SafeCall(function() return exports.zex_proximity:GetVoice() end)
        if type(voice) == "table" and tonumber(voice.distance) then return tonumber(voice.distance) end
    end
    local proximity = LocalPlayer.state.proximity
    return type(proximity) == "table" and tonumber(proximity.distance) or nil
end

function framezero.Voice.SetVoiceRange(index)
    index = tonumber(index)
    if not index or active() ~= "zex_proximity" then return false end
    return framezero.SafeCall(function() return exports.zex_proximity:SetRange(index) end, false) == true
end

-- Desliga o próprio microfone / Turns off your own microphone
function framezero.Voice.SetMute(muted)
    return type(MumbleSetActive) == "function" and (pcall(MumbleSetActive, muted ~= true))
end
