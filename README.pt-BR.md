<div align="center">

# Framezero Bridge

**Ponte entre os scripts Framezero e as plataformas e bases de GTA 6.**

ZexM (`zexframework`) · AmericasM (`asx-core`) · VI:MP · FasterMP/XEL · Standalone

[Read in English](README.md)

</div>

---

## O que faz

O script chama uma função (dinheiro, item, emprego, aviso) e a bridge usa a base que estiver rodando no servidor. Trocar de base não exige mexer no script.

A bridge é só código. A interface, as fontes e as imagens ficam dentro de cada script.

| Área | O que você recebe |
|---|---|
| **Detecção automática** | Plataforma, base, inventário, veículos, celular, target e avisos |
| **API única** | Dinheiro, banco, itens, empregos, permissões, veículos, chaves, faturas, voz e clima |
| **Dados de Leonida** | 112 pontos do mapa, 6 hospitais, 45 climas, 327 veículos e 88 armas |
| **Idiomas** | Inglês, português, polonês, francês e espanhol |

## Bases e scripts reconhecidos

| Sistema | Reconhecidos |
|---|---|
| Base | `zexframework` · `asx-core` · `es_extended` · `qb-core` · `qbx_core` · standalone |
| Inventário | `framezero_inventory` · `zexframework` · `asx-inventory` · `ox_inventory` · `qb-inventory` |
| Celular | `framezero_phone` · `zex_phone` · `asx-phone` |
| Target | `framezero_target` · `ox_target` · `qb-target` · `qtarget` |
| Aviso e texto | `framezero_notify` · `zex_interact` · `ox_lib` |
| Combustível | `framezero_fuel` · `asx-fuel` |
| Voz | `zex_proximity` · `pma-voice` · `mumble-voip` |
| Banco de dados | `zex_sql` · `oxmysql` · `mysql-async` · `ghmattimysql` |

`es_extended`, `qb-core`, `qbx_core` e os `ox_*` entram pela compatibilidade do AmericasM. Para outro script, use `custom/client.lua` e `custom/server.lua`.

## Requisitos

| Requisito | Observação |
|---|---|
| Servidor de GTA 6 | ZexM (`0.9+`), VI:MP (`0.4+`), AmericasM (`6.4+`), FasterMP |
| Banco de dados | Opcional. Sem ele, moedas, XP e preferências duram só até o reinício |

## Instalação

1. Coloque a pasta `framezero_bridge` em `resources/[framezero]/`.
2. No `server.cfg`, inicie a bridge depois da base e antes dos outros scripts Framezero:

```cfg
ensure framezero_bridge
```

3. Reinicie o servidor.

### AmericasM com ASX

O `asx-core` só aceita mudanças de dinheiro, emprego e itens vindas de scripts confiáveis. Coloque `framezero_bridge` em `ASXConfig.trustedResources`, no arquivo `asx-core/shared/config.lua`. Para entregar veículos, escreva a garagem em `Config.VehicleDefaults.AsxGarage`; o `asx-vehicles` pode recusar a entrega feita por scripts que não são `asx-*`.

## Comandos

| Comando | Quem usa | Descrição |
|---|---|---|
| `/fzinfo` | Todos | Mostra seu id, emprego, dinheiro e posição |
| `/fixped` | Todos | Conserta o personagem invisível ou preso |
| `/fzcoords` | Equipe | Escreve a posição no console |
| `/fzcar [modelo]` · `/fzdv` | Equipe | Cria e apaga um veículo |
| `/fztp x y z` | Equipe | Teleporta |
| `/ipl abrir nome` · `/ipl fechar nome` | Equipe | Carrega e descarrega um interior |
| `/fzstatus` | ACE `command.fzstatus` | Mostra o que a bridge detectou |
| `/fzselftest` | ACE `command.fzselftest` | Testa as partes principais |

Equipe é quem tem `group.admin` ou `group.owner`, no ACE ou no grupo da base.

## Pastas

| Pasta ou arquivo | Conteúdo |
|---|---|
| `config/config.lua` | Configuração, com cada opção explicada |
| `custom/` | Seu target, celular, aviso ou barra de progresso |
| `server/frameworks/` | Uma base por arquivo |
| `server/inventory/` · `vehicles/` · `phone/` | Um sistema por arquivo |
| `server/modules/` · `client/modules/` | Uma função por arquivo |
| `server/api.lua` · `client/api.lua` | Funções públicas |
| `shared/` | Núcleo, plataformas, zonas, portas e dados de Leonida |
| `web/` | Página simples de pergunta, texto e progresso, usada sem `ox_lib` |
| `types.lua` · `types/` | Autocompletar no editor (Lua e TypeScript) |

## Uso

Toda função também funciona como export direto: `exports.framezero_bridge:GetMoney(src, "bank")`. A lista completa, com os parâmetros, está em `types.lua`.

### Cliente

```lua
local framezero = exports.framezero_bridge:GetFramezero()

framezero.Notify("success", "Mensagem", 5000)
if framezero.Progress("Fabricando", 5000) then end
framezero.AddSphere("loja", vector3(0.0, 0.0, 0.0), 2.0, { { label = "Abrir", onSelect = function() end } })
framezero.RemoveTarget("loja")
framezero.RegisterPhoneApp("auto", { id = "loja", name = "Loja", uiPath = "web/index.html" })
framezero.Dispatch({ code = "10-90", title = "Assalto a loja" })
framezero.GetJob()  framezero.GetNeeds()  framezero.IsPlayerDead()
framezero.GetVehicleProps(veh)  framezero.SetVehicleProps(veh, props)
```

### Servidor

```lua
local framezero = exports.framezero_bridge:GetFramezero()

framezero.GetMoney(src, "bank")
framezero.AddMoney(src, 500, "cash", "motivo")
framezero.RemoveMoney(src, 500, "bank", "motivo")
framezero.AddItem(src, "agua", 1)  framezero.HasItem(src, "agua", 1)  framezero.RemoveItem(src, "agua", 1)
framezero.GetJob(src)  framezero.SetJob(src, "police", 2)  framezero.IsAdmin(src)
framezero.TransferMoney({ source = a, account = "bank" }, { source = b, account = "bank" }, 100, "motivo")
framezero.GetOwnedVehicles(src)  framezero.GiveVehicle(src, "phoenix")
framezero.AllowTeleport(src, x, y, z, 5000)
framezero.SetWorldWeather("CLEAR")  framezero.SetWorldTime(12, 0)
framezero.DBQuery("SELECT 1")
```

## Problemas comuns

| Problema | Solução |
|---|---|
| `framezero_bridge is not started` | Coloque `ensure framezero_bridge` **antes** dos outros scripts Framezero no `server.cfg` |
| Detectou a base errada | Veja com `/fzstatus` e escreva o nome certo em `config/config.lua` |
| No ASX, dinheiro e emprego não mudam | Coloque `framezero_bridge` em `ASXConfig.trustedResources` |
| Sem permissão para o comando | Verifique o grupo ACE (`group.admin` ou `group.owner`) ou o grupo na base |

## Suporte

Discord: **[discord.gg/framezerodevelopment](https://discord.gg/framezerodevelopment)** · Loja: [framezero.store](https://framezero.store/) · [YouTube](https://www.youtube.com/@framezerodevelopment) · [Instagram](https://www.instagram.com/framezerodevelopment) · [TikTok](https://www.tiktok.com/@framezerodevelopment)

## Licença

Veja [LICENSE.md](LICENSE.md). © Framezero. Todos os direitos reservados.
