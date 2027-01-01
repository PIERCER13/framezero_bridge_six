<div align="center">

# Framezero Bridge

**Bridge between Framezero scripts and the GTA 6 platforms and bases.**

ZexM (`zexframework`) · AmericasM (`asx-core`) · VI:MP · FasterMP/XEL · Standalone

[Ler em Português](README.pt-BR.md)

</div>

---

## What it does

A script calls one function (money, item, job, notification) and the bridge uses whichever base is running on the server. Changing bases does not require touching the script.

The bridge is code only. The interface, fonts and images live inside each script.

| Area | What you get |
|---|---|
| **Automatic detection** | Platform, base, inventory, vehicles, phone, target and notifications |
| **Single API** | Money, bank, items, jobs, permissions, vehicles, keys, invoices, voice and weather |
| **Leonida data** | 112 map landmarks, 6 hospitals, 45 weathers, 327 vehicles and 88 weapons |
| **Languages** | English, Portuguese, Polish, French and Spanish |

## Recognized bases and scripts

| System | Recognized |
|---|---|
| Base | `zexframework` · `asx-core` · `es_extended` · `qb-core` · `qbx_core` · standalone |
| Inventory | `framezero_inventory` · `zexframework` · `asx-inventory` · `ox_inventory` · `qb-inventory` |
| Phone | `framezero_phone` · `zex_phone` · `asx-phone` |
| Target | `framezero_target` · `ox_target` · `qb-target` · `qtarget` |
| Notification and text | `framezero_notify` · `zex_interact` · `ox_lib` |
| Fuel | `framezero_fuel` · `asx-fuel` |
| Voice | `zex_proximity` · `pma-voice` · `mumble-voip` |
| Database | `zex_sql` · `oxmysql` · `mysql-async` · `ghmattimysql` |

`es_extended`, `qb-core`, `qbx_core` and the `ox_*` ones come in through AmericasM compatibility. For any other script, use `custom/client.lua` and `custom/server.lua`.

## Requirements

| Requirement | Note |
|---|---|
| GTA 6 server | ZexM (`0.9+`), VI:MP (`0.4+`), AmericasM (`6.4+`), FasterMP |
| Database | Optional. Without it, coins, XP and preferences last only until the restart |

## Installation

1. Put the `framezero_bridge` folder in `resources/[framezero]/`.
2. In `server.cfg`, start the bridge after the base and before the other Framezero scripts:

```cfg
ensure framezero_bridge
```

3. Restart the server.

### AmericasM with ASX

`asx-core` only accepts money, job and item changes from trusted scripts. Add `framezero_bridge` to `ASXConfig.trustedResources`, in the file `asx-core/shared/config.lua`. To deliver vehicles, set the garage in `Config.VehicleDefaults.AsxGarage`; `asx-vehicles` may refuse deliveries made by scripts that are not `asx-*`.

## Commands

| Command | Who | Description |
|---|---|---|
| `/fzinfo` | Everyone | Shows your id, job, money and position |
| `/fixped` | Everyone | Repairs an invisible or stuck character |
| `/fzcoords` | Staff | Writes the position to the console |
| `/fzcar [model]` · `/fzdv` | Staff | Creates and deletes a vehicle |
| `/fztp x y z` | Staff | Teleports |
| `/ipl load name` · `/ipl unload name` | Staff | Loads and unloads an interior |
| `/fzstatus` | ACE `command.fzstatus` | Shows what the bridge detected |
| `/fzselftest` | ACE `command.fzselftest` | Tests the main parts |

Staff means whoever has `group.admin` or `group.owner`, through ACE or the base group.

## Folders

| Folder or file | Contents |
|---|---|
| `config/config.lua` | Settings, with every option explained |
| `custom/` | Your own target, phone, notification or progress bar |
| `server/frameworks/` | One base per file |
| `server/inventory/` · `vehicles/` · `phone/` | One system per file |
| `server/modules/` · `client/modules/` | One feature per file |
| `server/api.lua` · `client/api.lua` | Public functions |
| `shared/` | Core, platforms, zones, doors and Leonida data |
| `web/` | Simple page for prompt, text and progress, used without `ox_lib` |
| `types.lua` · `types/` | Editor autocomplete (Lua and TypeScript) |

## Usage

Every function also works as a direct export: `exports.framezero_bridge:GetMoney(src, "bank")`. The full list, with parameters, is in `types.lua`.

### Client

```lua
local framezero = exports.framezero_bridge:GetFramezero()

framezero.Notify("success", "Message", 5000)
if framezero.Progress("Crafting", 5000) then end
framezero.AddSphere("shop", vector3(0.0, 0.0, 0.0), 2.0, { { label = "Open", onSelect = function() end } })
framezero.RemoveTarget("shop")
framezero.RegisterPhoneApp("auto", { id = "shop", name = "Shop", uiPath = "web/index.html" })
framezero.Dispatch({ code = "10-90", title = "Store robbery" })
framezero.GetJob()  framezero.GetNeeds()  framezero.IsPlayerDead()
framezero.GetVehicleProps(veh)  framezero.SetVehicleProps(veh, props)
```

### Server

```lua
local framezero = exports.framezero_bridge:GetFramezero()

framezero.GetMoney(src, "bank")
framezero.AddMoney(src, 500, "cash", "reason")
framezero.RemoveMoney(src, 500, "bank", "reason")
framezero.AddItem(src, "water", 1)  framezero.HasItem(src, "water", 1)  framezero.RemoveItem(src, "water", 1)
framezero.GetJob(src)  framezero.SetJob(src, "police", 2)  framezero.IsAdmin(src)
framezero.TransferMoney({ source = a, account = "bank" }, { source = b, account = "bank" }, 100, "reason")
framezero.GetOwnedVehicles(src)  framezero.GiveVehicle(src, "phoenix")
framezero.AllowTeleport(src, x, y, z, 5000)
framezero.SetWorldWeather("CLEAR")  framezero.SetWorldTime(12, 0)
framezero.DBQuery("SELECT 1")
```

## Troubleshooting

| Problem | Solution |
|---|---|
| `framezero_bridge is not started` | Put `ensure framezero_bridge` **before** the other Framezero scripts in `server.cfg` |
| Wrong base detected | Check with `/fzstatus` and write the right name in `config/config.lua` |
| On ASX, money and job do not change | Add `framezero_bridge` to `ASXConfig.trustedResources` |
| No permission for the command | Check the ACE group (`group.admin` or `group.owner`) or the group in the base |

## Support

Discord: **[discord.gg/framezerodevelopment](https://discord.gg/framezerodevelopment)** · Store: [framezero.store](https://framezero.store/) · [YouTube](https://www.youtube.com/@framezerodevelopment) · [Instagram](https://www.instagram.com/framezerodevelopment) · [TikTok](https://www.tiktok.com/@framezerodevelopment)

## License

See [LICENSE.md](LICENSE.md). © Framezero. All rights reserved.
