--[[
    FRAMEZERO BRIDGE - PRISÃO / JAIL

    [PT] Prende um jogador pelo asx-prison. No ZexM o framezero_jail tem comandos próprios e ainda não
         oferece exports: CanJail devolve false, e o script sabe que precisa usar outro caminho.
    [EN] Jails a player through asx-prison. On ZexM framezero_jail has its own commands and offers no
         exports yet: CanJail returns false, so the script knows it needs another way.
]]
framezero.Jail = {}

function framezero.Jail.IsAvailable()
    return framezero.IsStarted("asx-prison")
end

function framezero.Jail.SendToJail(target, minutes, reason, officer)
    target = tonumber(target)
    minutes = framezero.PositiveInt(minutes)
    if not target or not minutes or not GetPlayerName(target) or not framezero.Jail.IsAvailable() then return false end
    local by = tonumber(officer) and framezero.API.GetName(officer) or nil
    return (framezero.Asx("asx-prison", "JailPlayer", target, minutes * 60, reason and tostring(reason) or nil, by))
end
