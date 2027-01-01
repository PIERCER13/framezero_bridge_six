--[[
    FRAMEZERO BRIDGE - ÚLTIMA POSIÇÃO (SERVIDOR) / LAST POSITION (SERVER)

    [PT] Guarda posição, direção, vida, colete e modelo de cada jogador em data/player_persist.json, para
         a opção "Última localização" da escolha de spawn.
    [EN] Keeps each player's position, heading, health, armor and model in data/player_persist.json, for
         the "Last location" option of the spawn choice.
]]
framezero.Persist = {}

local PERSIST_FILE = "data/player_persist.json"
local store = {}
local dirty = false

local function loadStore()
    local raw = LoadResourceFile(GetCurrentResourceName(), PERSIST_FILE)
    if raw and raw ~= "" then
        local ok, dec = pcall(json.decode, raw)
        if ok and type(dec) == "table" then store = dec end
    end
end

local function flushStore()
    if not dirty then return end
    dirty = false
    pcall(SaveResourceFile, GetCurrentResourceName(), PERSIST_FILE, json.encode(store), -1)
end

loadStore()

local function licenseOf(src)
    for _, id in ipairs(GetPlayerIdentifiers(src) or {}) do
        if id:sub(1, 8) == "license:" then return id end
    end
    return "src:" .. tostring(src)
end

RegisterNetEvent("framezero_bridge:persist:save", function(snapshot)
    local src = tonumber(source)
    if not src or type(snapshot) ~= "table" or not snapshot.x or not snapshot.y then return end
    local key = licenseOf(src)
    store[key] = {
        x = tonumber(snapshot.x) or -2283.9,
        y = tonumber(snapshot.y) or -5936.5,
        z = tonumber(snapshot.z) or 2.9,
        heading = tonumber(snapshot.heading) or 0.0,
        health = tonumber(snapshot.health) or 200,
        armor = tonumber(snapshot.armor) or 0,
        model = tonumber(snapshot.model) or 0,
        updatedAt = os.time(),
    }
    dirty = true
end)

function framezero.Persist.GetLastState(src)
    local key = licenseOf(tonumber(src))
    return store[key] or framezero.OfficialSpawn
end

RegisterNetEvent("framezero_bridge:persist:request", function()
    local src = tonumber(source)
    TriggerClientEvent("framezero_bridge:persist:loaded", src, framezero.Persist.GetLastState(src))
end)

CreateThread(function()
    while true do
        Wait(30000)
        flushStore()
    end
end)

AddEventHandler("playerDropped", function()
    local src = tonumber(source)
    local ped = GetPlayerPed(src)
    if ped and ped ~= 0 and DoesEntityExist(ped) then
        local c = GetEntityCoords(ped)
        if c and (math.abs(c.x) > 1 or math.abs(c.y) > 1) then
            local key = licenseOf(src)
            store[key] = store[key] or {}
            store[key].x, store[key].y, store[key].z = c.x, c.y, c.z
            store[key].updatedAt = os.time()
            dirty = true
            flushStore()
        end
    end
end)

exports("GetLastPosition", framezero.Persist.GetLastState)
