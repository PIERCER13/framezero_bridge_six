--[[
    FRAMEZERO BRIDGE - PORTAS / DOORS

    [PT] Portas simples, duplas, de correr e de garagem com o mesmo formato no VI:MP (0.4 ou mais novo)
         e no ZexM. Usado pelo framezero_doors.
    [EN] Single, double, sliding and garage doors in the same format on VI:MP (0.4 or newer) and ZexM.
         Used by framezero_doors.
]]
framezero = framezero or {}
framezero.VimpDoors = framezero.VimpDoors or {}

local registeredDoors = {}

function framezero.VimpDoors.Register(id, def)
    if not id or type(def) ~= "table" then return false end
    registeredDoors[id] = {
        id = id,
        kind = tostring(def.kind or "single"), -- single | double | sliding | rolling
        model = def.model,
        coords = def.coords,
        secondLeaf = def.secondLeaf,
        locked = def.locked ~= false,
        ratio = def.locked ~= false and 0.0 or 1.0,
    }
    return true
end

function framezero.VimpDoors.SetLocked(id, locked)
    local d = registeredDoors[id]
    if not d then return false end
    d.locked = locked == true
    d.ratio = d.locked and 0.0 or 1.0

    -- VI:MP 0.4 native VimpBuildingDoor API
    if type(VimpBuildingDoor) == "table" and type(VimpBuildingDoor.SetLocked) == "function" then
        pcall(VimpBuildingDoor.SetLocked, d.model or id, d.coords, d.locked)
        if d.kind == "double" and d.secondLeaf then
            pcall(VimpBuildingDoor.SetLocked, d.secondLeaf.model or d.model or id, d.secondLeaf.coords, d.locked)
        end
    elseif type(DoorSystemSetDoorState) == "function" then
        local hash = type(id) == "number" and id or GetHashKey(tostring(id))
        local state = d.locked and 1 or 0
        pcall(DoorSystemSetDoorState, hash, state, false, false)
        if (d.kind == "sliding" or d.kind == "rolling") and type(DoorSystemSetOpenRatio) == "function" then
            pcall(DoorSystemSetOpenRatio, hash, d.ratio, false, false)
        end
    end
    return true
end

function framezero.VimpDoors.GetAll()
    return registeredDoors
end

exports("RegisterVimpDoor", framezero.VimpDoors.Register)
exports("SetVimpDoorLocked", framezero.VimpDoors.SetLocked)
