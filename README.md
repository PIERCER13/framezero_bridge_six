<div align="center">

# Framezero Bridge

**Unified multi-platform bridge layer for GTA VI servers (ZexM, VI:MP, AmericasM ASX, FasterMP/XEL and Standalone).**

ZexM (`zexframework`) · AmericasM 6.4 (`asx-core`) · VI:MP 0.4+ · FasterMP/XEL · Standalone

[Ler em Português](README.pt-BR.md)

</div>

---

## What it does

Every Framezero resource communicates with your server through one single API instead of locking into a specific framework or multiplayer client. Also bundles 112 verified Leonida landmarks, 6 named hospitals, 45 official GTA VI weathers, official GTA VI UI icons and the shared [F1] Help guide system.

| Area | What you get |
|---|---|
| **Multi-platform detection** | Auto-detects ZexM (zexframework), AmericasM 6.4 (asx-core), VI:MP 0.4+, FasterMP/XEL and Standalone |
| **Unified Economy & Jobs** | Single API for cash, bank, items, inventory, jobs, permissions and vehicles |
| **Leonida World Data** | 112 real Leonida landmarks, 6 hospitals and 45 verified GTA VI weathers via exports |
| **Unified UI Kit** | Shared [F1] HELP interactive guide and 24 GTA VI HUD icons |
| **Zero config** | Works out of the box with automatic detection — override only when needed |
| **Languages** | English (`en`), Portuguese (`pt`), Polish (`pl`), French (`fr`) and Spanish (`es`) synced via `framezero_bridge` |

## Requirements

| Requirement | Note |
|---|---|
| GTA VI Multiplayer Server | ZexM (`0.9+`), VI:MP (`0.4+`), AmericasM (`6.4+`) or FasterMP |
| Database | No external database required |

## Installation

1. Put `framezero_bridge` inside `resources/[framezero]/`.
2. In `server.cfg`, start it before every other Framezero resource:

```cfg
ensure framezero_bridge
```

3. Restart your server (or run `refresh` and `ensure framezero_bridge` in the console).

## Commands

| Command | Description |
|---|---|
| `/ipl` | Trigger `framezero_bridge` action / interface |

## Configuration & Files

| File | Purpose |
|---|---|
| `config/shared.lua` | Configuration file |
| `vimp-resource.json` | VI:MP 0.4+ resource manifest |

## Interface kit

Every Framezero interface shares the look served by the bridge. In your own page:

```html
<link rel="stylesheet" href="https://cfx-nui-framezero_bridge/web/fz_kit.css">
<main id="panel" class="fzk" hidden></main>
<script src="https://cfx-nui-framezero_bridge/web/fz_kit.js"></script>
<script defer src="https://cfx-nui-framezero_bridge/web/fz_guide.js"></script>
```

| File | Purpose |
|---|---|
| `web/fz_kit.css` | Fonts, colours and components. Drawn at 1600×900 and scaled to any resolution |
| `web/fz_kit.js` | `window.FZK`: windows, lists, buttons, fields, icons, clicks and calls to the client |
| `web/fz_guide.js` | F1 help and the `<select>` menu. Help texts are in `GUIDES` |

`framezero_template` shows a small, complete page.

## Exports

### Client
```lua
exports.framezero_bridge:GetFramezero(...)
exports.framezero_bridge:IsReady(...)
exports.framezero_bridge:GetCachedLastPosition(...)
exports.framezero_bridge:StartSpectate(...)
exports.framezero_bridge:StopSpectate(...)
exports.framezero_bridge:IsSpectating(...)
exports.framezero_bridge:GetBridge(...)
exports.framezero_bridge:GetLocale(...)
exports.framezero_bridge:SetLocale(...)
exports.framezero_bridge:GetSupportedLocales(...)
exports.framezero_bridge:L(...)
exports.framezero_bridge:GetInputs(...)
exports.framezero_bridge:GetInputControl(...)
exports.framezero_bridge:IsInputJustPressed(...)
exports.framezero_bridge:RequestIPL(...)
exports.framezero_bridge:RemoveIPL(...)
exports.framezero_bridge:IsIPLActive(...)
exports.framezero_bridge:GetInteriors(...)
exports.framezero_bridge:GetLeonidaData(...)
exports.framezero_bridge:GetWeathers(...)
exports.framezero_bridge:GetHospitals(...)
exports.framezero_bridge:GetLandmarks(...)
exports.framezero_bridge:GetPlatform(...)
exports.framezero_bridge:GetOfficialSpawn(...)
exports.framezero_bridge:SetPvP(...)
exports.framezero_bridge:CreatePolyZone(...)
exports.framezero_bridge:CreateCircleZone(...)
exports.framezero_bridge:RemoveZone(...)
exports.framezero_bridge:IsPointInZone(...)
exports.framezero_bridge:GetZonesAtPoint(...)
exports.framezero_bridge:RegisterVimpDoor(...)
exports.framezero_bridge:SetVimpDoorLocked(...)
```

### Server
```lua
exports.framezero_bridge:GetFramezero(...)
exports.framezero_bridge:IsReady(...)
exports.framezero_bridge:Notify(...)
exports.framezero_bridge:GetPlayerSummary(...)
exports.framezero_bridge:GetLastPosition(...)
exports.framezero_bridge:StartSpectate(...)
exports.framezero_bridge:StopSpectate(...)
exports.framezero_bridge:UseRegisteredItem(...)
```

## Troubleshooting

| Issue | Solution |
|---|---|
| `framezero_bridge is not started` | Add `ensure framezero_bridge` **before** `ensure framezero_bridge` in `server.cfg` |
| UI does not open or stays hidden | Check F8 console for errors and verify the folder name is exactly `framezero_bridge` |
| Permissions denied | Check your ACE group (`group.admin` / `group.owner`) or framework job in `framezero_bridge` |

## Support

Discord: **[discord.gg/framezerodevelopment](https://discord.gg/framezerodevelopment)** · Store: [framezero.store](https://framezero.store/) · [YouTube](https://www.youtube.com/@framezerodevelopment) · [Instagram](https://www.instagram.com/framezerodevelopment) · [TikTok](https://www.tiktok.com/@framezerodevelopment)

## License

See [LICENSE.md](LICENSE.md). © Framezero. All rights reserved.
