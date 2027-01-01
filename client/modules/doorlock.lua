--[[
    FRAMEZERO BRIDGE - PORTAS (CLIENTE) / DOORLOCK (CLIENT)

    [PT] Pede ao servidor para trancar ou destrancar uma porta. Só vale para os empregos de
         Config.DoorlockClientJobs; quem decide é o servidor.
    [EN] Asks the server to lock or unlock a door. It only works for the jobs in
         Config.DoorlockClientJobs; the server decides.
]]
framezero.Doorlock = {}

function framezero.Doorlock.SetState(doorId, locked)
    TriggerServerEvent("framezero_bridge:server:setDoorState", doorId, locked == true or locked == 1)
    return true
end
