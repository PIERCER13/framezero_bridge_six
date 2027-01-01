--[[
    FRAMEZERO BRIDGE - MANIFESTO / MANIFEST

    [PT] Ponte entre os scripts e as bases de GTA 6. Só código: a interface e as imagens ficam em cada
         script. Inicie antes dos scripts que a usam.
    [EN] Bridge between the scripts and the GTA 6 bases. Code only: the interface and images live in each
         script. Start it before the scripts that use it.
]]
fx_version "cerulean"
game "gta6"
lua54 "yes"

name "framezero_bridge"
author "Framezero"
version "2.4.0-gtavi"
zex_version "0.9"
description "Framezero Bridge para GTA 6: ZexM, AmericasM ASX, VI:MP e FasterMP"

-- Nome antigo, ainda usado por alguns scripts / Old name, still used by some scripts
provide "framezero_core"

-- Página dos componentes simples: pergunta, texto, progresso / Page for simple components: prompt, text, progress
ui_page "web/index.html"

shared_scripts {
    "config/config.lua",
    "locales/en.lua",
    "locales/pt.lua",
    "locales/pl.lua",
    "locales/fr.lua",
    "locales/es.lua",
    "shared/core.lua",
    "shared/platform.lua",
    "shared/utils.lua",
    "shared/hooks.lua",
    "shared/legacy_core.lua",
    "shared/leonida_data.lua",
    "shared/zones.lua",
    "shared/doors.lua",
    "shared/interiors.lua",
    "shared/controls.lua",
    "shared/catalog.lua",
}

server_scripts {
    "server/modules/anticheat.lua",
    "server/modules/appearance.lua",
    "server/modules/banking.lua",
    "server/modules/billing.lua",
    "server/modules/callbacks.lua",
    "server/modules/cron.lua",
    "server/modules/daily_payout.lua",
    "server/modules/db.lua",
    "server/modules/dev_commands.lua",
    "server/modules/dispatch.lua",
    "server/modules/doorlock.lua",
    "server/modules/groups.lua",
    "server/modules/housing.lua",
    "server/modules/items_registry.lua",
    "server/modules/jail.lua",
    "server/modules/ledger.lua",
    "server/modules/license.lua",
    "server/modules/logger.lua",
    "server/modules/logger_providers.lua",
    "server/modules/loot.lua",
    "server/modules/medical.lua",
    "server/modules/migrations.lua",
    "server/modules/persist.lua",
    "server/modules/progression.lua",
    "server/modules/ratelimit.lua",
    "server/modules/security.lua",
    "server/modules/selftest.lua",
    "server/modules/shops.lua",
    "server/modules/society.lua",
    "server/modules/sound.lua",
    "server/modules/spectate.lua",
    "server/modules/status.lua",
    "server/modules/transfer.lua",
    "server/modules/voice.lua",
    "server/modules/weather.lua",
    "server/frameworks/americasm.lua",
    "server/frameworks/asx.lua",
    "server/frameworks/esx.lua",
    "server/frameworks/qbcore.lua",
    "server/frameworks/standalone.lua",
    "server/frameworks/vimp.lua",
    "server/frameworks/zexm.lua",
    "server/inventory/asx.lua",
    "server/inventory/ox.lua",
    "server/inventory/qb.lua",
    "server/inventory/stashes.lua",
    "server/inventory/zexm.lua",
    "server/vehicles/asx.lua",
    "server/vehicles/keys.lua",
    "server/vehicles/zexm.lua",
    "server/phone/asx.lua",
    "server/api.lua",
    "server/inventory/slots.lua",
    "custom/server.lua",
}

client_scripts {
    "client/modules/anticheat.lua",
    "client/modules/appearance.lua",
    "client/modules/attach.lua",
    "client/modules/bossmenu.lua",
    "client/modules/callbacks.lua",
    "client/modules/cleanup.lua",
    "client/modules/closeup.lua",
    "client/modules/dev_commands.lua",
    "client/modules/devtools.lua",
    "client/modules/dialogue.lua",
    "client/modules/dispatch.lua",
    "client/modules/doorlock.lua",
    "client/modules/emotes.lua",
    "client/modules/helpers.lua",
    "client/modules/medical.lua",
    "client/modules/menus.lua",
    "client/modules/minigames.lua",
    "client/modules/persist.lua",
    "client/modules/prefs.lua",
    "client/modules/radial.lua",
    "client/modules/sound.lua",
    "client/modules/spectate.lua",
    "client/modules/streaming.lua",
    "client/modules/timerbars.lua",
    "client/modules/ui.lua",
    "client/modules/vehicle_fuel.lua",
    "client/modules/vehicle_keys.lua",
    "client/modules/vehicle_props.lua",
    "client/modules/voice.lua",
    "client/modules/weather.lua",
    "client/modules/world.lua",
    "client/framework.lua",
    "client/modules/phone_apps.lua",
    "client/modules/phone_zexm.lua",
    "client/api.lua",
    "client/modules/target.lua",
    "custom/client.lua",
}

files {
    "import.lua",
    "web/index.html",
    "web/app.js",
    "web/fonts/*",
}
