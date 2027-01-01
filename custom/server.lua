--[[
    FRAMEZERO BRIDGE - PERSONALIZAÇÃO (SERVIDOR) / CUSTOMIZATION (SERVER)

    [PT] Base modificada? Sobrescreva aqui qualquer função da API. Este arquivo nunca é substituído
         pelas atualizações da bridge.
    [EN] Modified base? Override any API function here. This file is never replaced by bridge updates.
]]
-- Qualquer função de server/api.lua pode ser trocada: crie framezero.Custom.<Nome>.
-- Para usar a original dentro da sua, chame framezero.Call("framework", ...); framezero.API chamaria a sua de novo.
-- Any function in server/api.lua can be replaced: create framezero.Custom.<Name>.
-- To use the original inside yours, call framezero.Call("framework", ...); framezero.API would call yours again.

-- Exemplo: entregar veículo numa garagem própria / Example: deliver a vehicle to your own garage
--
-- framezero.Custom.GiveVehicle = function(target, model, opts)
--     local id = framezero.API.GetPlayerId(target) or tostring(target)
--     local plate = (opts and opts.plate) or framezero.API.GeneratePlate()
--     exports["minha_garagem"]:AddVehicle(id, model, plate)
--     return plate
-- end

-- Exemplo: dinheiro sujo como item com outro nome / Example: dirty money as an item with another name
--
-- framezero.Custom.GetMoney = function(src, account)
--     if account == "dirty" then return framezero.API.GetItemCount(src, "dinheiro_sujo") end
--     return framezero.Call("framework", "getMoney", src, account or "cash")
-- end

-- Exemplo: notificação própria / Example: own notification
--
-- framezero.Custom.Notify = function(src, kind, message, duration)
--     TriggerClientEvent("minha_notify:show", src, kind, message, duration)
-- end
