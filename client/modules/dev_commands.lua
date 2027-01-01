--[[
    FRAMEZERO BRIDGE - COMANDOS DE TESTE (CLIENTE) / TEST COMMANDS (CLIENT)

    [PT] /fzinfo mostra seus dados e /fixped conserta o personagem invisível ou preso; são para todos.
         /fzcoords, /fzcar, /fzdv e /fztp são só da equipe, ou de todos com DevMode ligado em
         shared/legacy_core.lua.
    [EN] /fzinfo shows your data and /fixped repairs an invisible or stuck character; both are for everyone.
         /fzcoords, /fzcar, /fzdv and /fztp are staff only, or for everyone with DevMode on in
         shared/legacy_core.lua.
]]
local SixM = ZexM or SixM

local function notifyLocal(msg, kind)
    if GetResourceState('framezero_notify') == 'started' then
        local ok = pcall(function()
            exports.framezero_notify:Show(msg, kind or 'info')
        end)
        if ok then return end
    end
    if TriggerEvent then
        TriggerEvent('chat:addMessage', {
            color = kind == 'error' and { 239, 68, 68 } or { 255, 255, 255 },
            multiline = true,
            args = { '[Framezero]', tostring(msg) },
        })
    end
    print('[Framezero] ' .. tostring(msg))
end

RegisterNetEvent('framezero_core:notify', function(msg, kind)
    notifyLocal(msg, kind)
end)

RegisterNetEvent('framezero_core:resInfo', function(info)
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local h = GetEntityHeading(ped)
    local line = ('ID: %d | Job: %s | Dinheiro: %s | ZEX: %s | SQL: %s | Pos: vector4(%.2f, %.2f, %.2f, %.2f)'):format(
        info.id or 0, tostring(info.job), FZ.FormatMoney(info.money), tostring(info.zex), tostring(info.sql),
        c.x, c.y, c.z, h
    )
    print('[Framezero Info] ' .. line .. ' | License: ' .. tostring(info.license))
    notifyLocal(line, 'info')
end)

RegisterNetEvent('framezero_core:spawnVehicleClient', function(model)
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local h = GetEntityHeading(ped)
    local veh = 0

    if SixM and SixM.CreateVehicle then
        local ok, v = pcall(SixM.CreateVehicle, model, c.x + 2.5, c.y + 2.5, c.z + 0.5, h)
        if ok and v and v ~= 0 then veh = v end
    end

    if veh == 0 and CreateVehicle then
        local hash = type(model) == 'string' and GetHashKey(model) or model
        if RequestModel and HasModelLoaded then
            RequestModel(hash)
            local limit = 0
            while not HasModelLoaded(hash) and limit < 60 do
                Wait(50)
                limit = limit + 1
            end
        end
        veh = CreateVehicle(hash, c.x + 2.5, c.y + 2.5, c.z + 0.5, h, true, false)
    end

    if veh and veh ~= 0 then
        if type(SetEntityVisible) == 'function' then pcall(SetEntityVisible, veh, true, false) end
        Wait(60)
        if DoesEntityExist(veh) then
            if type(SetEntityVisible) == 'function' then pcall(SetEntityVisible, ped, true, false) end
            if type(ResetEntityAlpha) == 'function' then pcall(ResetEntityAlpha, ped) end
            if type(SetEntityCollision) == 'function' then pcall(SetEntityCollision, ped, true, true) end
            if type(FreezeEntityPosition) == 'function' then pcall(FreezeEntityPosition, ped, false) end
            if SetPedIntoVehicle then SetPedIntoVehicle(ped, veh, -1) end
            SetTimeout(140, function()
                local p2 = PlayerPedId()
                if p2 and p2 ~= 0 and DoesEntityExist(p2) then
                    if type(SetEntityVisible) == 'function' then pcall(SetEntityVisible, p2, true, false) end
                    if type(ResetEntityAlpha) == 'function' then pcall(ResetEntityAlpha, p2) end
                end
            end)
        end
        notifyLocal(('Veículo "%s" spawnado!'):format(model), 'success')
    else
        notifyLocal(('Não foi possível carregar o modelo "%s".'):format(model), 'error')
    end
end)

-- Comando só para a equipe; o servidor responde quem pode / Staff-only command; the server answers who can
local function devCommand(name, run)
    RegisterCommand(name, function(_, args)
        CreateThread(function()
            if framezero.Callback.Await("devAllowed", 5000) ~= true then
                notifyLocal(('Sem permissão para /%s. / No permission for /%s.'):format(name, name), 'error')
                return
            end
            run(args or {})
        end)
    end, false)
end

RegisterCommand('fzinfo', function()
    TriggerServerEvent('framezero_core:reqInfo')
end, false)

devCommand('fzcoords', function()
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    local h = GetEntityHeading(ped)
    local v4 = ('vector4(%.2f, %.2f, %.2f, %.2f)'):format(c.x, c.y, c.z, h)
    print('=== FRAMEZERO COORDS ===\n  ' .. v4)
    notifyLocal('Coords no console F8: ' .. v4, 'info')
end)

RegisterCommand('fzcar', function(_, args)
    TriggerServerEvent('framezero_core:reqSpawnVehicle', args and args[1] or ((FZConfig and FZConfig.DefaultVehicle) or 'phoenix'))
end, false)

devCommand('fzdv', function()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn and GetVehiclePedIsIn(ped, false) or 0
    if veh ~= 0 and DeleteEntity then
        local c = GetEntityCoords(ped)
        if type(ClearPedTasksImmediately) == 'function' then pcall(ClearPedTasksImmediately, ped) end
        SetEntityCoords(ped, c.x + 2.2, c.y, c.z + 0.5, false, false, false, false)
        Wait(80)
        if DoesEntityExist(veh) then DeleteEntity(veh) end
        if type(SetEntityVisible) == 'function' then pcall(SetEntityVisible, ped, true, false) end
        if type(ResetEntityAlpha) == 'function' then pcall(ResetEntityAlpha, ped) end
        if type(SetEntityCollision) == 'function' then pcall(SetEntityCollision, ped, true, true) end
        if type(FreezeEntityPosition) == 'function' then pcall(FreezeEntityPosition, ped, false) end
        notifyLocal('Veículo removido.', 'info')
    else
        notifyLocal('Entre em um veículo para usar /fzdv.', 'error')
    end
end)

RegisterCommand('fixped', function()
    local ped = PlayerPedId()
    if type(ClearPedTasksImmediately) == 'function' then pcall(ClearPedTasksImmediately, ped) end
    if type(SetEntityVisible) == 'function' then pcall(SetEntityVisible, ped, true, false) end
    if type(ResetEntityAlpha) == 'function' then pcall(ResetEntityAlpha, ped) end
    if type(SetEntityCollision) == 'function' then pcall(SetEntityCollision, ped, true, true) end
    if type(FreezeEntityPosition) == 'function' then pcall(FreezeEntityPosition, ped, false) end
    notifyLocal('Visibilidade e física do personagem restauradas.', 'success')
end, false)

devCommand('fztp', function(args)
    local x, y, z = tonumber(args and args[1]), tonumber(args and args[2]), tonumber(args and args[3])
    if not x or not y or not z then
        notifyLocal('Uso: /fztp <x> <y> <z>', 'error')
        return
    end
    local ped = PlayerPedId()
    if SetEntityCoords then
        SetEntityCoords(ped, x, y, z, false, false, false, false)
        notifyLocal(('Teleportado para %.1f, %.1f, %.1f'):format(x, y, z), 'success')
    end
end)
