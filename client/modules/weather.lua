--[[
    FRAMEZERO BRIDGE - CLIMA E HORA LOCAL / LOCAL WEATHER & TIME

    [PT] Clima e hora só para este jogador, para cenas, interiores e eventos privados. Com o
         framezero_timeweather ligado, passa por ele, para o relógio do servidor não desfazer a mudança.
         SetSyncEnabled(true) volta ao clima de todos.
    [EN] Weather and time for this player only, for scenes, interiors and private events. With
         framezero_timeweather running it goes through it, so the server clock does not undo the change.
         SetSyncEnabled(true) returns to everyone's weather.
]]
framezero.Weather = {}

local RESOURCE = "framezero_timeweather"
local syncPaused = false
local override = {}

local function through()
    return framezero.IsStarted(RESOURCE) and framezero.SafeCall(function()
        return exports[RESOURCE]:SetLocalOverride(override)
    end, false) == true
end

function framezero.Weather.SetSyncEnabled(enabled)
    syncPaused = enabled == false
    if not syncPaused then
        override = {}
        if framezero.IsStarted(RESOURCE) then
            pcall(function() exports[RESOURCE]:ClearLocalOverride() end)
        else
            if type(ClearOverrideWeather) == "function" then pcall(ClearOverrideWeather) end
            if type(NetworkClearClockTimeOverride) == "function" then pcall(NetworkClearClockTimeOverride) end
        end
    end
    if framezero.IsStarted(RESOURCE) then
        pcall(function() exports[RESOURCE]:SetSyncEnabled(not syncPaused) end)
    end
    return true
end

function framezero.Weather.SetLocalWeather(weather)
    if type(weather) ~= "string" or weather == "" then return false end
    override.weather = weather
    if through() then return true end
    return (pcall(SetWeatherTypeOvertimePersist, weather, 2.0))
end

function framezero.Weather.SetLocalTime(hour, minute)
    override.hour = math.max(0, math.min(23, math.floor(tonumber(hour) or 12)))
    override.minute = math.max(0, math.min(59, math.floor(tonumber(minute) or 0)))
    if through() then return true end
    return (pcall(NetworkOverrideClockTime, override.hour, override.minute, 0))
end

function framezero.Weather.IsSyncPaused() return syncPaused end
