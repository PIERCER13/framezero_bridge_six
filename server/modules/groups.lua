--[[
    FRAMEZERO BRIDGE - GRUPOS DE JOGADORES / PLAYER GROUPS

    [PT] Leitura e avisos de grupo para scripts de assalto e trabalho em equipe. Nenhuma base de GTA 6 tem
         um sistema de grupos, então cada jogador é um grupo de um só. Para ligar o seu sistema, troque
         GetPlayerGroup, GetGroupMembers e IsGroupLeader em custom/server.lua.
    [EN] Group reading and notices for heist and teamwork scripts. No GTA 6 base has a group system, so
         each player is a group of one. To plug in your own system, replace GetPlayerGroup,
         GetGroupMembers and IsGroupLeader in custom/server.lua.
]]
framezero.Groups = {}

local function online(src)
    src = tonumber(src)
    return src and GetPlayerName(src) and src or nil
end

function framezero.Groups.GetName()
    return framezero.Custom.GetPlayerGroup and "custom" or "standalone"
end

function framezero.Groups.GetPlayerGroup(src) return online(src) end

function framezero.Groups.GetMembers(groupId)
    local src = online(groupId)
    return src and { src } or {}
end

function framezero.Groups.IsLeader(src) return online(src) ~= nil end

-- Passa pela API para respeitar o que foi trocado em custom/ / Goes through the API to respect custom/
local function membersOf(src)
    local group = framezero.API.GetPlayerGroup(src)
    local members = group ~= nil and framezero.API.GetGroupMembers(group) or {}
    return #members > 0 and members or { src }
end

-- payload = { title?, description, type? }
function framezero.Groups.Notify(src, payload)
    src = online(src)
    if not src or type(payload) ~= "table" then return false end
    for _, member in ipairs(membersOf(src)) do
        framezero.API.Notify(member, payload.type or "info", tostring(payload.description or payload.title or ""), 5000)
    end
    return true
end

function framezero.Groups.TriggerEvent(eventName, src, ...)
    src = online(src)
    if type(eventName) ~= "string" or not src then return false end
    for _, member in ipairs(membersOf(src)) do TriggerClientEvent(eventName, member, ...) end
    return true
end

-- status = { { name, isDone, id }, ... }: avisa a próxima tarefa / notifies the next task
function framezero.Groups.SetJobStatus(src, status)
    src = online(src)
    if not src or type(status) ~= "table" then return false end
    for _, task in ipairs(status) do
        if not task.isDone then return framezero.Groups.Notify(src, { description = task.name }) end
    end
    return true
end
