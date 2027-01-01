--[[
    FRAMEZERO BRIDGE - LICENÇAS / LICENSES

    [PT] Habilitação, porte de arma e outras licenças. Usa o zexframework, o asx-licenses, o esx_license
         ou os metadados do QBCore/Qbox.
    [EN] Driving, weapon and other licenses. Uses zexframework, asx-licenses, esx_license or the
         QBCore/Qbox metadata.
]]
framezero.License = {}

local safe = framezero.SafeCall

local function qbPlayer(src)
    return safe(function() return exports["qb-core"]:GetCoreObject().Functions.GetPlayer(src) end)
end

local function qbSet(src, kind, value)
    local p = qbPlayer(src)
    if not p then return false end
    local licences = p.PlayerData.metadata.licences or {}
    licences[kind] = value
    p.Functions.SetMetaData("licences", licences)
    return true
end

local QB = {
    has = function(src, kind)
        local p = qbPlayer(src)
        local licences = p and p.PlayerData.metadata and p.PlayerData.metadata.licences
        return type(licences) == "table" and licences[kind] == true
    end,
    add = function(src, kind) return qbSet(src, kind, true) end,
    remove = function(src, kind) return qbSet(src, kind, false) end,
}

local SYSTEMS = {
    zexframework = {
        has = function(src, kind) return exports.zexframework:HasLicense(src, kind) == true end,
        add = function(src, kind) return (exports.zexframework:AddLicense(src, kind)) == true end,
        remove = function(src, kind) return (exports.zexframework:RemoveLicense(src, kind)) == true end,
    },
    ["asx-core"] = {
        has = function(src, kind) return (framezero.Asx("asx-licenses", "HasLicense", src, kind)) end,
        add = function(src, kind) return (framezero.Asx("asx-licenses", "GrantLicense", src, kind, "Framezero")) end,
        remove = function(src, kind) return (framezero.Asx("asx-licenses", "RevokeLicense", src, kind, "Framezero")) end,
    },
    esx = {
        has = function(src, kind)
            if not framezero.IsStarted("esx_license") then return false end
            local p = promise.new()
            TriggerEvent("esx_license:checkLicense", src, kind, function(has) p:resolve(has == true) end)
            return Citizen.Await(p) == true
        end,
        add = function(src, kind)
            if not framezero.IsStarted("esx_license") then return false end
            TriggerEvent("esx_license:addLicense", src, kind)
            return true
        end,
        remove = function(src, kind)
            if not framezero.IsStarted("esx_license") then return false end
            TriggerEvent("esx_license:removeLicense", src, kind)
            return true
        end,
    },
    qbcore = QB,
    qbox = QB,
}

local function run(action, src, kind)
    src = tonumber(src)
    if not src or not GetPlayerName(src) or type(kind) ~= "string" then return false end
    local system = SYSTEMS[framezero.ActiveName("framework") or ""]
    return system ~= nil and safe(function() return system[action](src, kind) end, false) == true
end

function framezero.License.Has(src, kind) return run("has", src, kind) end
function framezero.License.Add(src, kind) return run("add", src, kind) end
function framezero.License.Remove(src, kind) return run("remove", src, kind) end
