<div align="center">

# Framezero Bridge

**Camada unificada multi-plataforma para servidores de GTA VI (ZexM, VI:MP, AmericasM ASX, FasterMP/XEL e Standalone).**

ZexM (`zexframework`) · AmericasM 6.4 (`asx-core`) · VI:MP 0.4+ · FasterMP/XEL · Standalone

[Read in English](README.md)

</div>

---

## O que faz

Todos os scripts da Framezero conversam com o servidor por meio de uma única API, sem prender você a uma framework ou plataforma específica. Também inclui 112 coordenadas reais de Leonida, 6 hospitais nomeados, 45 climas oficiais do GTA VI, ícones oficiais de UI e o sistema unificado [F1] Ajuda.

| Área | O que você recebe |
|---|---|
| **Detecção multi-plataforma** | Detecta automaticamente ZexM (zexframework), AmericasM 6.4 (asx-core), VI:MP 0.4+, FasterMP/XEL e Standalone |
| **Economia e Empregos Unificados** | API única para dinheiro, banco, itens, inventário, empregos, permissões e veículos |
| **Base Real de Leonida** | 112 pontos reais de Leonida, 6 hospitais nomeados e 45 climas oficiais via exports |
| **Kit Visual Unificado** | Guia interativo [F1] AJUDA e 24 ícones oficiais do GTA VI |
| **Zero configuração** | Funciona automaticamente na instalação — altere apenas se quiser forçar um adaptador |
| **Idiomas** | Inglês (`en`), Português (`pt`), Polonês (`pl`), Francês (`fr`) e Espanhol (`es`) sincronizados via `framezero_bridge` |

## Requisitos

| Requisito | Observação |
|---|---|
| Servidor GTA VI Multiplayer | ZexM (`0.9+`), VI:MP (`0.4+`), AmericasM (`6.4+`) ou FasterMP |
| Banco de dados | Não requer banco de dados externo |

## Instalação

1. Coloque a pasta `framezero_bridge` dentro de `resources/[framezero]/`.
2. No `server.cfg`, inicie antes de todos os outros scripts Framezero:

```cfg
ensure framezero_bridge
```

3. Reinicie o servidor (ou execute `refresh` e `ensure framezero_bridge` no console).

## Comandos

| Comando | Descrição |
|---|---|
| `/ipl` | Aciona a interface ou função do `framezero_bridge` |

## Configuração e arquivos

| Arquivo | Finalidade |
|---|---|
| `config/shared.lua` | Arquivo de configuração |
| `vimp-resource.json` | Manifesto oficial para VI:MP 0.4+ |

## Kit de interface

Todas as interfaces Framezero usam o mesmo visual, servido pela bridge. Na sua página:

```html
<link rel="stylesheet" href="https://cfx-nui-framezero_bridge/web/fz_kit.css">
<main id="painel" class="fzk" hidden></main>
<script src="https://cfx-nui-framezero_bridge/web/fz_kit.js"></script>
<script defer src="https://cfx-nui-framezero_bridge/web/fz_guide.js"></script>
```

| Arquivo | Finalidade |
|---|---|
| `web/fz_kit.css` | Fontes, cores e componentes. Desenhado em 1600×900 e ajustado a qualquer resolução |
| `web/fz_kit.js` | `window.FZK`: janelas, listas, botões, campos, ícones, cliques e chamadas ao client |
| `web/fz_guide.js` | Ajuda do F1 e menu das caixas de seleção (`<select>`). Os textos ficam em `GUIDES` |

A `framezero_template` traz uma página pequena e completa.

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

## Problemas comuns

| Problema | Solução |
|---|---|
| `framezero_bridge is not started` | Coloque `ensure framezero_bridge` **antes** de `ensure framezero_bridge` no `server.cfg` |
| A interface não abre ou não aparece | Confira o console F8 e verifique se o nome da pasta é exatamente `framezero_bridge` |
| Sem permissão para o comando | Verifique seu grupo ACE (`group.admin` / `group.owner`) ou cargo na framework pelo `framezero_bridge` |

## Suporte

Discord: **[discord.gg/framezerodevelopment](https://discord.gg/framezerodevelopment)** · Loja: [framezero.store](https://framezero.store/) · [YouTube](https://www.youtube.com/@framezerodevelopment) · [Instagram](https://www.instagram.com/framezerodevelopment) · [TikTok](https://www.tiktok.com/@framezerodevelopment)

## Licença

Veja [LICENSE.md](LICENSE.md). © Framezero. Todos os direitos reservados.
