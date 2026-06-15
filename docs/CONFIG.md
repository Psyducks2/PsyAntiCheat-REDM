# Referência de Configuração

> Fonte da verdade: `config.example.lua`. Cada bloco abaixo resume os campos.

## Config.General
| Campo | Tipo | Descrição |
|-------|------|-----------|
| `locale` | string | Idioma de logs (`pt-BR`/`en`). |
| `observationMode` | bool | Log-only: registra sem punir. **Comece com `true`.** |
| `debug` | bool | Logs verbosos. |
| `checkForUpdates` | bool | Checa releases no GitHub no boot. |
| `repository` | string | `usuario/repo` para o update checker. |

## Config.Discord
| Campo | Descrição |
|-------|-----------|
| `active` | Liga integração Discord (cargos + webhooks). |
| `guildId` / `botToken` | Credenciais do bot (NÃO commitar). |
| `roles` | `['roleId'] = { permissões }`. |
| `webhooks` | URL por tipo de evento (`''` = off). |

## Config.Compat
| Campo | Descrição |
|-------|-----------|
| `autoDetect` | Detecta recursos VORP/conhecidos e os isenta. |
| `knownResources` / `knownPrefixes` | Sementes da whitelist de compatibilidade. |

## Config.PunishmentLevels
Escalonamento por contagem de penalidades (`threshold` → `action`/`duration`).

## Detectores
Cada detector tem `active` e thresholds próprios — ver [DETECTORS.md](DETECTORS.md).
