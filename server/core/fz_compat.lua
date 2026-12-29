local SixM, ZexM = ZexM or SixM, ZexM or SixM
-- Framezero Bridge Server Compat (consolidado do antigo framezero_core)

local function getLicense(src)
    if GetPlayerIdentifiers then
        for _, id in ipairs(GetPlayerIdentifiers(src) or {}) do
            if type(id) == 'string' and id:sub(1, 8) == 'license:' then
                return id
            end
        end
    end
    return 'license:desconhecida'
end

local function isDevAllowed(src)
    if src == 0 then return true end
    if FZConfig and FZConfig.DevMode then return true end
    if FZ and FZ.HasZex() then
        local ok, isOwner = pcall(function()
            return exports.zexframework:HasGroup(src, 'owner') or exports.zexframework:HasGroup(src, 'admin')
        end)
        if ok and isOwner then return true end
    end
    return false
end

function FZ.Notify(src, msg, kind)
    TriggerClientEvent('framezero_core:notify', src, tostring(msg), kind or 'info')
end

exports('Notify', function(src, msg, kind)
    FZ.Notify(src, msg, kind)
end)

exports('GetPlayerSummary', function(src)
    if not (FZ and FZ.HasZex()) then return nil end
    local ok, data = pcall(function()
        return exports.zexframework:GetPlayerData(src)
    end)
    return ok and data or nil
end)

AddEventHandler('playerConnecting', function(name)
    local src = source
    if FZConfig and FZConfig.LogLicenseOnJoin then
        local lic = getLicense(src)
        print(('^5[Framezero Bridge]^7 Jogador conectando: ^2%s^7 | ^3%s^7'):format(tostring(name), lic))
    end
end)

RegisterNetEvent('framezero_core:reqInfo', function()
    local src = source
    local lic = getLicense(src)
    local money, job = 0, 'desempregado'
    if FZ and FZ.HasZex() then
        local okM, m = pcall(function() return exports.zexframework:GetMoney(src) end)
        if okM and m then money = m end
        local okJ, j = pcall(function() return exports.zexframework:GetJob(src) end)
        if okJ and type(j) == 'table' then
            job = tostring(j.label or j.name or job)
        elseif okJ and type(j) == 'string' then
            job = j
        end
    end
    TriggerClientEvent('framezero_core:resInfo', src, {
        id = src,
        license = lic,
        money = money,
        job = job,
        sql = GetResourceState('zex_sql'),
        zex = GetResourceState('zexframework'),
    })
end)

RegisterNetEvent('framezero_core:reqSpawnVehicle', function(modelName)
    local src = source
    if not isDevAllowed(src) then
        FZ.Notify(src, 'Sem permissao para /fzcar.', 'error')
        return
    end
    local defVeh = (FZConfig and FZConfig.DefaultVehicle) or 'phoenix'
    local model = tostring(modelName or defVeh):lower():gsub('[^a-z0-9_]', '')
    if model == '' then model = defVeh end
    TriggerClientEvent('framezero_core:spawnVehicleClient', src, model)
end)
