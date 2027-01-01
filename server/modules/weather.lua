--[[
    FRAMEZERO BRIDGE - CLIMA E HORA (SERVIDOR) / WEATHER & TIME (SERVER)

    [PT] Muda o clima e a hora para todos. Com o framezero_timeweather ligado, passa por ele, que mantém
         todos iguais; sem ele, usa a função nativa da plataforma.
    [EN] Changes the weather and time for everyone. With framezero_timeweather running it goes through
         it, which keeps everyone in sync; without it, it uses the platform native function.
]]
framezero.Weather = {}

local RESOURCE = "framezero_timeweather"

local function active()
    local forced = framezero.GetProviderOverride("server", "weather") or Config.Weather or "auto"
    if forced == "none" then return nil end
    if forced ~= "native" and framezero.IsStarted(RESOURCE) and not framezero.IsProviderDisabled("server", "weather", RESOURCE) then
        return RESOURCE
    end
    return framezero.GetPlatform() ~= "standalone" and "native" or nil
end

local function through(method, ...)
    local args = table.pack(...)
    return framezero.SafeCall(function()
        return (exports[RESOURCE][method](exports[RESOURCE], table.unpack(args, 1, args.n)))
    end, false) ~= false
end

function framezero.Weather.GetName()
    return active() or "none"
end

function framezero.Weather.SetWeather(weather, transition)
    if type(weather) ~= "string" or weather == "" then return false end
    local name = active()
    if name == RESOURCE then return through("SetWeather", weather) end
    return name == "native" and framezero.SetWorldWeather(weather, transition) == true
end

function framezero.Weather.SetTime(hour, minute)
    hour = math.max(0, math.min(23, math.floor(tonumber(hour) or 12)))
    minute = math.max(0, math.min(59, math.floor(tonumber(minute) or 0)))
    local name = active()
    if name == RESOURCE then return through("SetTime", hour, minute) end
    return name == "native" and framezero.SetWorldTime(hour, minute) == true
end

-- Só o framezero_timeweather sabe parar o relógio / Only framezero_timeweather can stop the clock
function framezero.Weather.SetFreeze(frozen)
    return active() == RESOURCE and through("Freeze", frozen == true)
end
