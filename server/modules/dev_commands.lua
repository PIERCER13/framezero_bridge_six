--[[
    FRAMEZERO BRIDGE - COMANDOS DE TESTE (SERVIDOR) / TEST COMMANDS (SERVER)

    [PT] Parte do servidor dos comandos /fzinfo e /fzcar e dos eventos framezero_core:*. Criar veículo só
         é permitido para a equipe, ou para todos com DevMode ligado em shared/legacy_core.lua.
    [EN] Server side of the /fzinfo and /fzcar commands and of the framezero_core:* events. Spawning a
         vehicle is only allowed for staff, or for everyone with DevMode on in shared/legacy_core.lua.
]]
local function licenseOf(src)
    for _, id in ipairs(GetPlayerIdentifiers(src) or {}) do
        if type(id) == "string" and id:sub(1, 8) == "license:" then return id end
    end
    return "-"
end

function FZ.Notify(src, msg, kind)
    TriggerClientEvent("framezero_core:notify", src, tostring(msg), kind or "info")
end

exports("GetPlayerSummary", function(src)
    if not FZ.HasZex() then return nil end
    return framezero.SafeCall(function() return exports.zexframework:GetPlayerData(src) end)
end)

AddEventHandler("playerConnecting", function(name)
    if FZConfig.LogLicenseOnJoin then
        framezero.Log("info", "Conectando / Connecting: %s | %s", tostring(name), licenseOf(source))
    end
end)

-- Cada jogador só recebe os próprios dados / Each player only receives their own data
RegisterNetEvent("framezero_core:reqInfo", function()
    local src = source
    if not framezero.RateLimit.Allow(src, "reqInfo", 2, 2000) then return end
    local job = framezero.API.GetJob(src)
    TriggerClientEvent("framezero_core:resInfo", src, {
        id = src,
        license = licenseOf(src),
        money = framezero.API.GetMoney(src) or 0,
        job = job and (job.label or job.name) or "-",
        sql = GetResourceState("zex_sql"),
        zex = GetResourceState("zexframework"),
    })
end)

RegisterNetEvent("framezero_core:reqSpawnVehicle", function(name)
    local src = source
    if not framezero.RateLimit.Allow(src, "fzcar", 2, 3000) then return end
    if not FZConfig.DevMode and not framezero.API.IsAdmin(src) then
        FZ.Notify(src, "Sem permissão para /fzcar. / No permission for /fzcar.", "error")
        return
    end
    local default = FZConfig.DefaultVehicle or "phoenix"
    local model = tostring(name or default):lower():gsub("[^a-z0-9_]", "")
    TriggerClientEvent("framezero_core:spawnVehicleClient", src, model ~= "" and model or default)
end)

-- O cliente pergunta antes de /fztp, /fzdv e /fzcoords / The client asks before /fztp, /fzdv and /fzcoords
framezero.Callback.Register("devAllowed", function(src)
    return FZConfig.DevMode == true or framezero.API.IsAdmin(src) == true
end)
