--[[
    FRAMEZERO BRIDGE - MENU RADIAL / RADIAL MENU

    [PT] Coloca e tira itens do menu radial do ox_lib. Sem ele, devolve false.
    [EN] Adds and removes items on the ox_lib radial menu. Without it, returns false.
]]
framezero.Radial = {}

function framezero.Radial.Add(id, item)
    if type(id) ~= "string" or type(item) ~= "table" or not framezero.IsStarted("ox_lib") then return false end
    return (pcall(function()
        exports.ox_lib:addRadialItem({
            id = id, label = item.label or id, icon = item.icon or "circle", onSelect = item.onSelect, menu = item.menu,
        })
    end))
end

function framezero.Radial.Remove(id)
    return framezero.IsStarted("ox_lib") and (pcall(function() exports.ox_lib:removeRadialItem(id) end))
end
