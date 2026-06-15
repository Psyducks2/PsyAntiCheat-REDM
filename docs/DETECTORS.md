# Detectores

Cada detector é ligado/desligado por `Config.<Nome>.active`. Detectores marcados
com risco de FP **alto** vêm desativados por padrão. Comece com `observationMode`
ligado para calibrar antes de punir.

| Detector            | Config            | Padrão | Risco FP | O que detecta |
|---------------------|-------------------|--------|----------|----------------|
| AFK                 | `Config.AFK`      | on     | baixo    | Inatividade > `kicktime` |
| Spam de clique      | `Config.SpamClick`| on     | médio    | Cliques < `spamsensitivity` ms |
| Heartbeat/Net       | `Config.Net`      | on     | baixo    | Cliente sem resposta |
| Vida (health hack)  | `Config.PlayerStatus` | on | médio   | HP > `health` |
| Munição infinita    | `Config.InfiniteAmmo` | on | médio   | Munição não decrementa |
| Comandos blacklist  | `Config.Commands` | on     | baixo    | Comandos de cheat conhecidos |
| Teleporte           | `Config.Teleport` | on     | médio    | Salto > `maxDistancePerTick` |
| Noclip              | `Config.Noclip`   | on     | médio    | Abaixo de `undergroundThreshold` |
| Spam de explosão    | `Config.ExplosionSpam` | on | médio  | > `maxPerMinute` |
| XSS no nome         | `Config.XSS`      | on     | baixo    | Injeção no steamname |
| DB role monitor     | `Config.DB`       | on     | baixo    | Mudança de grupo no banco |
| Speed hack          | `Config.Speed`    | **off**| **alto** | Velocidade anômala (lag-sensível) |
| Resource inject     | `Config.ResourceInject` | **off** | **alto** | Recurso injetado |
| Resource stop       | `Config.KickOnResourceStop` | **off** | **alto** | Parada de recurso |
| Anti-FX spam        | `Config.FX`       | **off**| **alto** | ptFx excessivo |
| Teclas blacklist    | `Config.Keys`     | **off**| **alto** | Teclas de menu de cheat |
| Objetos             | `Config.Objects`  | **off**| médio    | Spawn de objetos blacklist |
| Texturas            | `Config.Textures` | **off**| médio    | Texturas de cheat |
| Armas blacklist     | `Config.Weapons`  | **off**| médio    | Armas proibidas |

> **Regra de ouro anti-FP:** ative um detector "alto" por vez, em
> `observationMode`, observe os webhooks `[OBSERVAÇÃO]` por 24–48h, ajuste o
> threshold, e só então desligue o modo observação.
