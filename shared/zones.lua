--[[
    FRAMEZERO BRIDGE - ZONAS / ZONES

    [PT] Zonas em polígono ou círculo, com aviso de entrada e saída, para garagens, farm, lojas e
         assaltos.
    [EN] Polygon or circle zones, with enter and leave notices, for garages, farming, shops and
         robberies.
]]
framezero = framezero or {}
framezero.PolyZone = framezero.PolyZone or {}

local zones = {}
local insideMap = {}

local function pointInPolygon(px, py, pts)
    local inside = false
    local j = #pts
    for i = 1, #pts do
        local xi, yi = pts[i].x or pts[i][1], pts[i].y or pts[i][2]
        local xj, yj = pts[j].x or pts[j][1], pts[j].y or pts[j][2]
        local intersect = ((yi > py) ~= (yj > py))
            and (px < (xj - xi) * (py - yi) / ((yj - yi) ~= 0 and (yj - yi) or 0.00001) + xi)
        if intersect then inside = not inside end
        j = i
    end
    return inside
end

function framezero.PolyZone.CreatePolyZone(id, points, opts)
    if type(id) ~= "string" or id == "" or type(points) ~= "table" or #points < 3 then return false end
    opts = type(opts) == "table" and opts or {}
    zones[id] = {
        id = id,
        kind = "poly",
        points = points,
        minZ = tonumber(opts.minZ),
        maxZ = tonumber(opts.maxZ),
        data = opts.data or {},
        onEnter = opts.onEnter,
        onExit = opts.onExit,
    }
    return true
end

function framezero.PolyZone.CreateCircleZone(id, center, radius, opts)
    if type(id) ~= "string" or id == "" or type(center) ~= "table" and type(center) ~= "vector3" then return false end
    opts = type(opts) == "table" and opts or {}
    zones[id] = {
        id = id,
        kind = "circle",
        cx = center.x or center[1] or 0.0,
        cy = center.y or center[2] or 0.0,
        cz = center.z or center[3],
        radius = math.max(0.5, tonumber(radius) or 5.0),
        minZ = tonumber(opts.minZ),
        maxZ = tonumber(opts.maxZ),
        data = opts.data or {},
        onEnter = opts.onEnter,
        onExit = opts.onExit,
    }
    return true
end

function framezero.PolyZone.RemoveZone(id)
    zones[id] = nil
    insideMap[id] = nil
    return true
end

function framezero.PolyZone.IsPointInZone(id, x, y, z)
    local zone = zones[id]
    if not zone then return false end
    if type(x) == "vector3" or type(x) == "table" then
        z = x.z or x[3]
        y = x.y or x[2]
        x = x.x or x[1]
    end
    if z then
        if zone.minZ and z < zone.minZ then return false end
        if zone.maxZ and z > zone.maxZ then return false end
    end
    if zone.kind == "circle" then
        local dx, dy = (x - zone.cx), (y - zone.cy)
        return (dx * dx + dy * dy) <= (zone.radius * zone.radius)
    end
    return pointInPolygon(x, y, zone.points)
end

function framezero.PolyZone.GetZonesAtPoint(x, y, z)
    local hit = {}
    for id in pairs(zones) do
        if framezero.PolyZone.IsPointInZone(id, x, y, z) then
            hit[#hit + 1] = id
        end
    end
    return hit
end

if not framezero.IsServer then
    CreateThread(function()
        while true do
            if next(zones) then
                local ped = PlayerPedId()
                if ped and ped ~= 0 then
                    local c = GetEntityCoords(ped)
                    for id, zone in pairs(zones) do
                        local nowIn = framezero.PolyZone.IsPointInZone(id, c.x, c.y, c.z)
                        local wasIn = insideMap[id] == true
                        if nowIn and not wasIn then
                            insideMap[id] = true
                            if type(zone.onEnter) == "function" then pcall(zone.onEnter, id, zone.data) end
                            TriggerEvent("framezero_bridge:zoneEnter", id, zone.data)
                        elseif not nowIn and wasIn then
                            insideMap[id] = false
                            if type(zone.onExit) == "function" then pcall(zone.onExit, id, zone.data) end
                            TriggerEvent("framezero_bridge:zoneExit", id, zone.data)
                        end
                    end
                end
                Wait(350)
            else
                Wait(1200)
            end
        end
    end)
end

exports("CreatePolyZone", framezero.PolyZone.CreatePolyZone)
exports("CreateCircleZone", framezero.PolyZone.CreateCircleZone)
exports("RemoveZone", framezero.PolyZone.RemoveZone)
exports("IsPointInZone", framezero.PolyZone.IsPointInZone)
exports("GetZonesAtPoint", framezero.PolyZone.GetZonesAtPoint)
