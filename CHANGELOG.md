# Changelog

Todas as mudanças notáveis deste projeto são documentadas aqui.
Formato baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/),
versionamento [SemVer](https://semver.org/lang/pt-BR/).

## [Não lançado]

## [2.1.0] - 2026-06-15
### Adicionado
- Modo observação global (`Config.General.observationMode`): registra sem punir.
- Auto-detecção de dependências VORP/conhecidas (`server/compat.lua`).
- Boot check com diagnóstico de deps e config (`server/bootcheck.lua`).
- `config.example.lua`, documentação (`docs/`), `LICENSE` (MIT), `SECURITY.md`.

### Alterado
- Projeto renomeado para **PsyAntiCheat-REDM** (marca, resource id, ACE `psyanticheat.staff`).
- Bridge tolerante a credenciais Discord vazias/placeholder.
- Detector de resource-stop isenta recursos de framework confiáveis.

### Segurança
- Removidos token/guild/webhooks reais hardcoded do `config.lua`.

## [2.0.0] - anterior
- Base original (migração para oxmysql, painel NUI, sistema de penalidades em níveis).
