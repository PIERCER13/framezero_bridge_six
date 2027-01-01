--[[
    FRAMEZERO BRIDGE - MENU DE CHEFIA / BOSS MENU

    [PT] Abre o menu de chefia do emprego: framezero_society (ZexM), qbx_management, qb-management ou
         esx_society.
    [EN] Opens the job boss menu: framezero_society (ZexM), qbx_management, qb-management or esx_society.
]]
framezero.BossMenu = {}

function framezero.BossMenu.Open(jobName)
    if not jobName or jobName == "" then
        local job = framezero.API.GetJob()
        jobName = job and job.name
    end
    if not jobName or jobName == "" then return false end

    if framezero.IsStarted("framezero_society") then
        TriggerServerEvent("framezero_society:open")
        return true
    elseif framezero.IsStarted("qbx_management") then
        return (pcall(function() exports.qbx_management:OpenBossMenu("job") end))
    elseif framezero.IsStarted("qb-management") then
        TriggerEvent("qb-bossmenu:client:OpenMenu")
        return true
    elseif framezero.IsStarted("esx_society") then
        TriggerEvent("esx_society:openBossMenu", jobName, function(_, menu)
            if menu and menu.close then menu.close() end
        end, { wash = false })
        return true
    end
    return false
end
