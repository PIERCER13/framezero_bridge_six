--[[
    FRAMEZERO BRIDGE - PLATAFORMAS DE GTA VI / GTA VI PLATFORMS

    [PT] Descobre em qual plataforma o servidor roda (ZexM, AmericasM, VI:MP, FasterMP ou standalone) e
         usa a função nativa certa para teleporte, clima, hora e PvP.
    [EN] Finds out which platform the server runs on (ZexM, AmericasM, VI:MP, FasterMP or standalone) and
         uses the right native function for teleport, weather, time and PvP.
]]
framezero = framezero or {}

local cachedPlatform

framezero.OfficialSpawn = { x = -2283.9, y = -5936.5, z = 2.9, heading = 0.0, label = "Vice Beach" }

function framezero.GetPlatform()
    if cachedPlatform then return cachedPlatform end
    if type(ZexM) == "table" or type(SixM) == "table" or framezero.IsStarted("zexframework") or framezero.IsStarted("zex_sql") then
        cachedPlatform = "zexm"
    elseif type(XEL) == "table" or framezero.IsStarted("americasm-compat-fastermp") or GetConvar("fastermp_version", "") ~= "" then
        cachedPlatform = "fastermp"
    elseif type(VimpDbQuery) == "function" or type(VimpAllowTeleport) == "function" or type(GetPlayerModelChangeState) == "function" or GetConvar("vimp_range", "") ~= "" then
        cachedPlatform = "vimp"
    elseif framezero.IsStarted("asx-core") or type(NotifyPlayer) == "function" or type(SetNetEventRateLimit) == "function" or GetConvar("americasm_version", "") ~= "" then
        cachedPlatform = "americasm"
    else
        cachedPlatform = "standalone"
    end
    return cachedPlatform
end

function framezero.GetOfficialSpawn()
    return framezero.OfficialSpawn
end

function framezero.SetPvP(enabled)
    local on = enabled ~= false
    if framezero.IsServer then
        if framezero.GetPlatform() == "vimp" and type(SetConvar) == "function" then
            pcall(SetConvar, "vimp_pvp", on and "1" or "0")
        end
        TriggerClientEvent("framezero_bridge:client:setPvP", -1, on)
        return true
    else
        pcall(function()
            if type(SetCanAttackFriendly) == "function" then
                SetCanAttackFriendly(PlayerPedId(), on, false)
            end
            if type(NetworkSetFriendlyFireOption) == "function" then
                NetworkSetFriendlyFireOption(on)
            end
        end)
        return true
    end
end

if not framezero.IsServer then
    RegisterNetEvent("framezero_bridge:client:setPvP", function(on)
        framezero.SetPvP(on)
    end)
end

-- Avisa o anticheat da plataforma (e o framezero_shield) que este teleporte é do servidor.
-- Tells the platform anticheat (and framezero_shield) that this teleport comes from the server.
function framezero.AllowTeleport(src, x, y, z, durationMs)
    if not framezero.IsServer then return false end
    local ms = math.max(1000, math.min(60000, tonumber(durationMs) or 10000))
    src, x, y, z = tonumber(src), tonumber(x), tonumber(y), tonumber(z)
    if not src or not x or not y or not z then return false end

    local platform = framezero.GetPlatform()
    local ok, accepted = true, true
    if platform == "zexm" then
        local zex = ZexM or SixM
        if type(zex) ~= "table" or type(zex.AllowPlayerTeleport) ~= "function" then return false end
        ok, accepted = pcall(zex.AllowPlayerTeleport, src, x, y, z)
    elseif platform == "vimp" and type(VimpAllowTeleport) == "function" then
        ok, accepted = pcall(VimpAllowTeleport, src, ms)
    end
    if not ok or accepted == false then return false end

    if GetResourceState("framezero_shield") == "started" then
        local worked, granted = pcall(function()
            return exports.framezero_shield:AllowTemporary(src, math.ceil(ms / 1000), "move", { x = x, y = y, z = z })
        end)
        return worked and granted == true
    end
    return true
end

function framezero.SetWorldWeather(weather, transitionSec)
    if not framezero.IsServer then return false end
    local plat = framezero.GetPlatform()
    weather = tostring(weather or "am_sunny")
    if plat == "zexm" then
        local zex = ZexM or SixM
        if type(zex) == "table" and type(zex.SetWorldWeather) == "function" then
            return pcall(zex.SetWorldWeather, weather, tonumber(transitionSec) or 10)
        end
    elseif plat == "americasm" and type(SetWorldWeather) == "function" then
        return pcall(SetWorldWeather, weather, tonumber(transitionSec) or 10)
    elseif plat == "vimp" and type(SetConvar) == "function" then
        return pcall(SetConvar, "vimp_weather", weather)
    end
    return false
end

function framezero.SetWorldTime(hour, minute)
    if not framezero.IsServer then return false end
    local plat = framezero.GetPlatform()
    local h = math.max(0, math.min(23, math.floor(tonumber(hour) or 12)))
    local m = math.max(0, math.min(59, math.floor(tonumber(minute) or 0)))
    if plat == "zexm" then
        local zex = ZexM or SixM
        if type(zex) == "table" and type(zex.SetWorldTime) == "function" then
            return pcall(zex.SetWorldTime, h, m)
        end
    elseif plat == "americasm" and type(SetWorldTime) == "function" then
        return pcall(SetWorldTime, h, m)
    elseif plat == "vimp" and type(SetConvar) == "function" then
        return pcall(SetConvar, "vimp_time", ("%02d:%02d"):format(h, m))
    end
    return false
end

exports("GetPlatform", framezero.GetPlatform)
exports("GetOfficialSpawn", framezero.GetOfficialSpawn)
exports("SetPvP", framezero.SetPvP)
