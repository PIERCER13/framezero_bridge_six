local SixM, ZexM = ZexM or SixM, ZexM or SixM
-- Framezero Unified Dev Helpers & Compat Layer (consolidado do antigo framezero_core)

FZConfig = FZConfig or {
    ServerName = 'Framezero Leonida RP',
    DevMode = true,
    LogLicenseOnJoin = true,
    DefaultVehicle = 'phoenix',
    Discord = 'https://discord.gg/framezerodevelopment',
}

FZ = FZ or {}
FZ.Version = '2.0.0-gtavi'
FZ.Framework = 'zex'

function FZ.IsServer()
    return IsDuplicityVersion and IsDuplicityVersion() == true
end

function FZ.HasZex()
    return GetResourceState('zexframework') == 'started'
end

function FZ.FormatMoney(amount)
    local n = math.floor(tonumber(amount) or 0)
    local formatted = tostring(n):reverse():gsub('(%d%d%d)', '%1.'):reverse():gsub('^%.', '')
    return '$ ' .. formatted
end

function FZ.Round(num, decimals)
    local mult = 10 ^ (decimals or 2)
    return math.floor((tonumber(num) or 0) * mult + 0.5) / mult
end

exports('GetBridge', function()
    return FZ
end)
