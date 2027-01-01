--[[
    FRAMEZERO BRIDGE - BANCO PESSOAL / PERSONAL BANKING

    [PT] Saldo do banco do jogador. Em todas as bases suportadas ele fica na conta "bank" do framework;
         é lá que a bridge lê e grava.
    [EN] The player's bank balance. On every supported base it lives in the framework "bank" account;
         that is where the bridge reads and writes.
]]
framezero.Banking = {}

function framezero.Banking.GetBalance(src)
    return framezero.API.GetMoney(src, "bank")
end

function framezero.Banking.AddMoney(src, amount, reason)
    return framezero.API.AddMoney(src, amount, "bank", reason) == true
end

function framezero.Banking.RemoveMoney(src, amount, reason)
    return framezero.API.RemoveMoney(src, amount, "bank", reason) == true
end
