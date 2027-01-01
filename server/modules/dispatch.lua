--[[
    FRAMEZERO BRIDGE - DISPATCH (SERVIDOR) / DISPATCH (SERVER)

    [PT] Chamados de polícia. Com o asx-dispatch ligado, vai para a central dele; sem ele, avisa quem está
         em um dos empregos do chamado e marca o local no mapa.
    [EN] Police calls. With asx-dispatch running it goes to its call center; without it, it notifies
         whoever has one of the call's jobs and marks the place on the map.
]]
framezero.Dispatch = {}

local DEFAULT_JOBS = { "police", "policia", "sheriff" }

local function wanted()
    return framezero.GetProviderOverride("server", "dispatch") or Config.Dispatch or "auto"
end

local function active()
    local forced = wanted()
    if forced == "none" then return "none" end
    if (forced == "auto" or forced == "asx-dispatch") and framezero.IsStarted("asx-dispatch")
        and not framezero.IsProviderDisabled("server", "dispatch", "asx-dispatch") then return "asx-dispatch" end
    return "framezero"
end

function framezero.Dispatch.GetName() return active() end

local function notifyJobs(data)
    local jobs = type(data.jobs) == "table" and #data.jobs > 0 and data.jobs or DEFAULT_JOBS
    local text = ("%s · %s %s"):format(data.code or "10-90", data.title or "Chamado / Call", data.message or "")
    if data.street and data.street ~= "" then text = ("%s (%s)"):format(text, data.street) end

    for _, src in ipairs(framezero.API.GetPlayers()) do
        for _, job in ipairs(jobs) do
            if framezero.API.HasPermission(src, job) then
                framezero.API.Notify(src, "warning", text, 10000)
                TriggerClientEvent("framezero_bridge:client:dispatchBlip", src, data)
                break
            end
        end
    end
end

-- data = { code, title, message, street, coords, jobs, priority }
function framezero.Dispatch.Send(data)
    if type(data) ~= "table" then return false end
    local name = active()
    if name == "none" then return false end
    if name == "asx-dispatch" then
        local sent = framezero.Asx("asx-dispatch", "SendAlert", {
            service = type(data.jobs) == "table" and data.jobs[1] or "police",
            priority = data.priority, category = data.code or "10-90", source = data.source, street = data.street,
            message = framezero.Trim(("%s %s"):format(data.title or "", data.message or "")), coords = data.coords,
        })
        if sent then return true end
    end
    notifyJobs(data)
    return true
end

local function cleanText(value, max)
    return type(value) == "string" and value:sub(1, max) or nil
end

-- Entrada do jogador: limita a frequência e só repassa campos conhecidos, com tipo e tamanho validados.
-- Player input: limits the frequency and only forwards known fields, with validated type and size.
RegisterNetEvent("framezero_bridge:server:dispatch", function(data)
    local src = source
    if type(data) ~= "table" then return end
    if not framezero.RateLimit.Allow(src, "dispatch", 1, 5000) then return end

    local clean = {
        code = cleanText(data.code, 16),
        title = cleanText(data.title, 64),
        message = cleanText(data.message, 200),
        street = cleanText(data.street, 96),
        source = src,
    }
    if type(data.coords) == "table" or type(data.coords) == "vector3" then
        local x, y, z = tonumber(data.coords.x), tonumber(data.coords.y), tonumber(data.coords.z)
        if x and y then clean.coords = { x = x, y = y, z = z or 0.0 } end
    end
    framezero.Dispatch.Send(clean)
end)
