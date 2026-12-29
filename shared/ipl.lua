--[[
    FRAMEZERO BRIDGE — IPL & INTERIORES NATIVOS GTA VI
    Integra diretamente com zex_ipl (LoadInterior, UnloadInterior, IsInteriorLoaded, GetInteriors)
    e faz fallback nativo (RequestIpl / RemoveIpl) em VI:MP, AmericasM e FasterMP.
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

    RegisterCommand("ipl", function(_, args)
        local sub = tostring(args and args[1] or ""):lower()
        local name = tostring(args and args[2] or "")
        if sub == "abrir" or sub == "load" then
            framezero.IPL.Load(name)
            pcall(function() exports.framezero_bridge:Notify("Interior/IPL carregado: " .. name, "success") end)
        elseif sub == "fechar" or sub == "unload" then
            framezero.IPL.Unload(name)
            pcall(function() exports.framezero_bridge:Notify("Interior/IPL descarregado: " .. name, "info") end)
        else
            local list = framezero.IPL.GetInteriors()
            local cnt = 0
            for _ in pairs(list) do cnt = cnt + 1 end
            pcall(function() exports.framezero_bridge:Notify(("IPLs nativos disponíveis: %d · Use /ipl abrir <nome> | /ipl fechar <nome>"):format(cnt), "info") end)
        end
    end, false)
end

exports("RequestIPL", framezero.IPL.Load)
exports("RemoveIPL", framezero.IPL.Unload)
exports("IsIPLActive", framezero.IPL.IsLoaded)
exports("GetInteriors", framezero.IPL.GetInteriors)
