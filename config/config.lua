--[[
    FRAMEZERO BRIDGE - CONFIGURAÇÃO COMPARTILHADA / SHARED SETTINGS

    [PT] Na maioria dos servidores nada aqui precisa ser alterado: a bridge detecta framework,
         inventário e garagem sozinha. Reinicie o resource após editar.
    [EN] On most servers nothing here needs to change: the bridge auto-detects framework, inventory and
         garage. Restart the resource after editing.
]]
Config = {}

Config.Locale = "pt"            -- en · pt · pl · fr · es (ou / or: setr framezero_locale no server.cfg)
Config.Debug  = false           -- Mostra no console qual adaptador atendeu / Logs which adapter handled each call

-- Atualizações / Updates
-- Endereço que responde {"version":"1.0.0"}. Vazio = não verifica / URL that answers {"version":"1.0.0"}. Empty = disabled
Config.UpdateCheck = true
Config.UpdateUrl   = ""

-- Detecção / Detection
-- "auto" usa o que estiver rodando no servidor. Escreva um nome da lista para forçar; "none" desliga.
-- "auto" uses what is running on the server. Write a name from the list to force it; "none" turns it off.
--
-- Base do servidor / Server base
--   zexframework (ZexM) · asx-core (AmericasM ASX) · qbox · qbcore · esx (AmericasM com compatibilidade / with compatibility)
--   americasm · vimp · standalone (sem framework / without a framework)
Config.Framework  = "auto"
Config.Inventory  = "auto"      -- auto · framework · zex_inventory · asx-inventory · ox_inventory · qb-inventory
Config.Vehicles   = "auto"      -- auto · framework · zex_vehicles · asx-vehicles

-- Tela / Screen
Config.Notify     = "auto"      -- auto · framework · zex_notify (framezero_notify) · ox_lib
Config.TextUI     = "auto"      -- auto · zex_interact · ox_lib · framezero
Config.Menu       = "auto"      -- auto · ox_lib · framezero · none
Config.Target     = "auto"      -- auto · zex_target (framezero_target) · ox_target · qb-target · qtarget · custom (custom/client.lua) · none
Config.Progress   = "auto"      -- auto · ox_lib · framezero

-- Sistemas / Systems
Config.Dispatch   = "auto"      -- auto · asx-dispatch · framework (avisa os empregos / notifies the jobs) · none
Config.Doorlock   = "auto"      -- auto · framezero_doors · framezero_doorlock · asx-doorlock · none
Config.Anticheat  = "auto"      -- auto (framezero_shield) · none
Config.Fuel       = "auto"      -- auto · framezero_fuel · asx-fuel · native
Config.Appearance = "auto"      -- auto · asx-clothing · illenium-appearance · fivem-appearance · none
Config.Weather    = "auto"      -- auto · framezero_timeweather · native · none

-- Celular / Phone: auto · framezero_phone · zex_phone · asx-phone · none
Config.Phone       = "auto"
Config.PhoneSender = "Framezero" -- Remetente padrão dos avisos / Default sender of the notifications

-- Auditoria e Webhooks (Discord) / Audit & Webhooks
Config.Logger = {
    discord = {
        webhook       = "",     -- URL do webhook do Discord (vazio = desativado) / Discord webhook URL (empty = disabled)
        name          = "Framezero Logs",
        avatar        = "",
        color         = 3447003,
        flushInterval = 15,     -- Agrupa e envia a cada 15s (anti-rate limit) / Batch flush interval in seconds
    }
}

-- Dinheiro sujo / Dirty money
-- Conta ou item que guarda o valor em cada base. No ZexM é a conta "dirty" do zexframework, sem nada aqui.
-- Account or item that holds the amount on each base. On ZexM it is the zexframework "dirty" account, nothing here.
Config.DirtyMoney = {
    esx    = { account = "black_money" },
    qbcore = { item = "markedbills" },
    qbox   = { item = "markedbills" },
}

-- Veículos entregues pela bridge / Vehicles delivered by the bridge
Config.VehicleDefaults = {
    Garage      = "pillboxgarage",  -- Garagem no QBCore e Qbox / Garage on QBCore and Qbox
    AsxGarage   = "",               -- Id da garagem no asx-vehicles. Vazio = não entrega / asx-vehicles garage id. Empty = no delivery
    Type        = "car",            -- Tipo no ESX / Type on ESX
    PlatePrefix = "",               -- Ex.: "FZ" -> FZ123456 / e.g.: "FZ" -> FZ123456
    PlateLength = 8,
}

-- Interface / Keybinds
Config.Keys = {
    Accept   = "Y",
    Decline  = "N",
    Interact = 38,              -- E (target sem ox_target/qb-target / target without ox_target/qb-target)
}

-- Segurança / Security
-- Chamadas cliente -> servidor por jogador, por segundo / Client -> server calls per player, per second
Config.CallbackRateLimit = 20

-- Jobs que podem trancar/destrancar porta pelo evento de rede da bridge (fallback do cliente).
-- Vazio = o evento fica desligado; scripts do servidor continuam usando SetDoorState normalmente.
-- Jobs allowed to lock/unlock doors through the bridge net event. Empty = event disabled.
Config.DoorlockClientJobs = {}  -- ex.: { "police", "sheriff" } / e.g.: { "police", "sheriff" }

-- Limites máximos por chamada da API / Max limits per API call (prevents exploit abuse)
Config.MaxMoneyPerCall = 10000000 -- Máx. 10.000.000 por chamada (nil ou 0 para desativar / nil or 0 to disable)
Config.MaxItemPerCall  = 10000    -- Máx. 10.000 unidades por chamada (nil ou 0 para desativar / nil or 0 to disable)

-- Lista de resources autorizados a chamar a bridge (nil ou {} permite qualquer resource).
-- Vale para dinheiro, itens, jobs, duty, sociedade, banco, faturas, veículos, prisão, stash e SQL (API.DB).
-- Whitelist of resources allowed to call the bridge (nil or {} allows any resource).
-- Covers money, items, jobs, duty, society, bank, invoices, vehicles, jail, stashes and SQL (API.DB).
Config.AllowedResources = nil

-- Coins, XP, preferências e resgate diário, em tabelas framezero_* criadas sozinhas. Sem banco, só em memória.
-- Coins, XP, preferences and daily claim, in framezero_* tables created automatically. Without a database, memory only.
Config.Persistence = {
    Enabled      = true,   -- false = só memória / false = memory only
    FlushSeconds = 30,     -- intervalo de gravação / write interval
}

-- Extrato das transferências e do dinheiro compartilhado / Statement of transfers and shared money
Config.Ledger = {
    enabled  = true,   -- grava em framezero_ledger (tabela criada sozinha) / writes to framezero_ledger (auto-created)
    keepDays = 90,     -- apaga linhas mais antigas; 0 = nunca / prune older rows; 0 = never
}
