--[[
    FRAMEZERO BRIDGE - MINIGAMES / MINIGAMES

    [PT] Chama um minigame pelo nome, com callback ou esperando o resultado dentro de uma thread:
             local ok = framezero.Minigame("ox-skillcheck", { "easy", "medium" })
             framezero.Minigame("ox-skillcheck", function(ok) end, { "easy", "medium" })
         Para usar o seu, registre em custom/client.lua: framezero.Minigames["nome"] = function(cb, ...) end
    [EN] Calls a minigame by name, with a callback or waiting for the result inside a thread:
             local ok = framezero.Minigame("ox-skillcheck", { "easy", "medium" })
             framezero.Minigame("ox-skillcheck", function(ok) end, { "easy", "medium" })
         To use your own, register it in custom/client.lua: framezero.Minigames["name"] = function(cb, ...) end
]]
framezero.Minigames = {
    -- Sem ox_lib não há teste: conta como sucesso, para o script não travar
    -- Without ox_lib there is no test: it counts as success, so the script does not get stuck
    ["ox-skillcheck"] = function(cb, difficulty, keys)
        if not framezero.IsStarted("ox_lib") then return cb(true) end
        cb(exports.ox_lib:skillCheck(difficulty or { "easy", "easy" }, keys or { "1", "2", "3", "4" }) == true)
    end,
}

function framezero.ExecuteMinigame(name, ...)
    local args = table.pack(...)
    local callback = type(args[1]) == "function" and table.remove(args, 1) or nil
    local game = framezero.Minigames[name]
    if not game then
        framezero.Log("error", "Minigame '%s' não existe / does not exist.", tostring(name))
        if callback then callback(false) end
        return false
    end
    if callback then return game(callback, table.unpack(args)) end

    local done, result = false, false
    local ok, err = pcall(game, function(won) done, result = true, won == true end, table.unpack(args))
    if not ok then
        framezero.Log("error", "Minigame '%s': %s", tostring(name), tostring(err))
        return false
    end
    while not done do Wait(50) end
    return result
end
