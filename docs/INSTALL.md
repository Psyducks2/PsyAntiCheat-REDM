# Instalação

## 1. Dependências
Instale e garanta que iniciam **antes** do anticheat:
- `vorp_core` (e suas deps — ver README do VORP)
- `oxmysql`

## 2. Banco de dados
Nenhum import manual: as tabelas (`anticheat_penalties`, bans, whitelist) são
criadas automaticamente no primeiro start via `CREATE TABLE IF NOT EXISTS`.

## 3. server.cfg
```cfg
ensure vorp_core
ensure oxmysql
ensure imperium_anticheat
```

## 4. Primeiro boot
Confira o banner no console:
```
============================================================
  ImperiumAnticheat v2.1.0 — boot check
  Status: OK
   • MODO OBSERVAÇÃO ATIVO — detectores registram mas NÃO punem.
============================================================
```
Se aparecer `Dependência ausente`, ajuste a ordem no `server.cfg`.

## 5. Permissões de admin (painel)
- **Sem Discord:** em `config.lua` defina `Config.Framework.useAceFallback = true`
  e no `server.cfg`: `add_ace group.admin imperiumanticheat.staff allow`.
- **Com Discord:** preencha `guildId`/`botToken`, defina `active = true` e
  mapeie cargos em `Config.Discord.roles`.

## 6. Calibração
Deixe `observationMode = true` por 24–48h. Veja [FALSE_POSITIVES.md](FALSE_POSITIVES.md).
