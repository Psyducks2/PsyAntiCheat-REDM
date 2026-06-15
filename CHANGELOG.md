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

### Corrigido (NUI)
- `client/panel.lua`: adicionado `onResourceStop` que libera o foco/cursor — evita mouse preso ao reiniciar o resource com o painel aberto (Regra 5 NUI RedM).
- CSS: adicionado `.hidden` genérico — o formulário "Adicionar whitelist" não era ocultado (ficava sempre visível).
- JS: `escapeHtml` passa a escapar aspas e os botões de ação (kick/ban/unban/remover-whitelist) usam delegação por `data-*` — nomes de Steam com `'`/`"` não quebram mais os handlers nem permitem injeção.

### Segurança
- Removidos token/guild/webhooks reais hardcoded do `config.lua`.

## [2.0.0] - anterior
- Base original (migração para oxmysql, painel NUI, sistema de penalidades em níveis).
