--[[
    FRAMEZERO BRIDGE - COMPATIBILIDADE COM O ANTIGO FRAMEZERO_CORE / OLD FRAMEZERO_CORE COMPATIBILITY

    [PT] Mantém as tabelas FZ e FZConfig para scripts escritos para o antigo framezero_core.
         DevMode libera os comandos de teste (/fzcar, /fztp...) para todo mundo: deixe false em servidor
         aberto. Com false, só dono e admin usam.
    [EN] Keeps the FZ and FZConfig tables for scripts written for the old framezero_core.
         DevMode opens the test commands (/fzcar, /fztp...) to everyone: keep it false on a public server.
         With false, only owner and admin can use them.
]]
FZConfig = FZConfig or {
    ServerName = "Framezero",
    DevMode = false,
    LogLicenseOnJoin = true,
    DefaultVehicle = "phoenix",
    Discord = "https://discord.gg/framezerodevelopment",
}

FZ = FZ or {}
FZ.Version = framezero.Version
FZ.Framework = "zex"

function FZ.IsServer()
    return framezero.IsServer
end

function FZ.HasZex()
    return GetResourceState("zexframework") == "started"
end

function FZ.FormatMoney(amount)
    local n = math.floor(tonumber(amount) or 0)
    local formatted = tostring(n):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
    return "$ " .. formatted
end

function FZ.Round(num, decimals)
    local mult = 10 ^ (decimals or 2)
    return math.floor((tonumber(num) or 0) * mult + 0.5) / mult
end

exports("GetBridge", function() return FZ end)
