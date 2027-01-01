--[[
    FRAMEZERO BRIDGE - INTERIORES E IPL / INTERIORS & IPL

    [PT] Carrega e descarrega interiores pelo zex_ipl no ZexM. Nas outras plataformas usa as funções do
         jogo.
    [EN] Loads and unloads interiors through zex_ipl on ZexM. On the other platforms it uses the game
         functions.
]]
framezero = framezero or {}
framezero.IPL = framezero.IPL or {}

local loadedLocal = {}

local function hasZexIpl()
    return GetResourceState("zex_ipl") == "started"
end

function framezero.IPL.Load(name)
    name = tostring(name or "")
    if name == "" then return false end
    if framezero.IsServer then
        TriggerClientEvent("framezero_bridge:ipl:set", -1, name, true)
        loadedLocal[name] = true
        return true
    end
    if hasZexIpl() then
        local ok, res = pcall(function() return exports.zex_ipl:LoadInterior(name) end)
        if ok and res ~= false then loadedLocal[name] = true return true end
    end
    if type(RequestIpl) == "function" then
        pcall(RequestIpl, name)
        loadedLocal[name] = true
        return true
    end
    return false
end

function framezero.IPL.Unload(name)
    name = tostring(name or "")
    if name == "" then return false end
    if framezero.IsServer then
        TriggerClientEvent("framezero_bridge:ipl:set", -1, name, false)
        loadedLocal[name] = nil
        return true
    end
    if hasZexIpl() then
        local ok, res = pcall(function() return exports.zex_ipl:UnloadInterior(name) end)
        if ok and res ~= false then loadedLocal[name] = nil return true end
    end
    if type(RemoveIpl) == "function" then
        pcall(RemoveIpl, name)
        loadedLocal[name] = nil
        return true
    end
    return false
end

function framezero.IPL.IsLoaded(name)
    name = tostring(name or "")
    if name == "" then return false end
    if not framezero.IsServer and hasZexIpl() then
        local ok, res = pcall(function() return exports.zex_ipl:IsInteriorLoaded(name) end)
        if ok then return res == true end
    end
    if not framezero.IsServer and type(IsIplActive) == "function" then
        local ok, res = pcall(IsIplActive, name)
        if ok then return res == true end
    end
    return loadedLocal[name] == true
end

function framezero.IPL.GetInteriors()
    if not framezero.IsServer and hasZexIpl() then
        local ok, list = pcall(function() return exports.zex_ipl:GetInteriors() end)
        if ok and type(list) == "table" then return list end
    end
    return {}
end

if not framezero.IsServer then
    RegisterNetEvent("framezero_bridge:ipl:set", function(name, state)
        if state then framezero.IPL.Load(name) else framezero.IPL.Unload(name) end
    end)

    local function say(message, kind) framezero.API.Notify(message, kind) end

    -- Só para a equipe, como os comandos de teste / Staff only, like the test commands
    RegisterCommand("ipl", function(_, args)
        CreateThread(function()
            if framezero.Callback.Await("devAllowed", 5000) ~= true then
                return say("Sem permissão para /ipl. / No permission for /ipl.", "error")
            end
            local action, name = tostring(args and args[1] or ""):lower(), tostring(args and args[2] or "")
            if name ~= "" and (action == "abrir" or action == "load") then
                framezero.IPL.Load(name)
                say("Interior carregado / loaded: " .. name, "success")
            elseif name ~= "" and (action == "fechar" or action == "unload") then
                framezero.IPL.Unload(name)
                say("Interior descarregado / unloaded: " .. name, "info")
            else
                local count = 0
                for _ in pairs(framezero.IPL.GetInteriors()) do count = count + 1 end
                say(("%d interiores / interiors · /ipl abrir|load <nome> · /ipl fechar|unload <nome>"):format(count), "info")
            end
        end)
    end, false)
end

exports("RequestIPL", framezero.IPL.Load)
exports("RemoveIPL", framezero.IPL.Unload)
exports("IsIPLActive", framezero.IPL.IsLoaded)
exports("GetInteriors", framezero.IPL.GetInteriors)
