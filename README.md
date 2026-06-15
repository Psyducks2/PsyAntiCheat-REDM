# 🛡️ ImperiumAnticheat

Anticheat **plug-and-play** para servidores **RedM (RDR2)** baseados na
framework **[VORP](https://github.com/VORPCORE/vorp_core)**. Focado em
**baixíssimo índice de falsos positivos**: detectores agressivos vêm
desligados, há **modo observação** para calibrar antes de punir, e
**auto-detecção** de recursos VORP para não flagrar libs legítimas.

## ✨ Recursos
- Sistema de penalidades em níveis (warn → freeze → kick → tempban → permban).
- Painel admin NUI (`/acpanel`) com dashboard, jogadores, penalidades, bans, whitelist.
- Permissões por cargo do Discord **ou** ACE (fallback sem Discord).
- Modo observação (log-only) para calibração sem punir jogadores.
- Auto-detecção de dependências VORP (anti-falso-positivo).
- Webhooks de Discord por tipo de evento.

## 📋 Requisitos
- [vorp_core](https://github.com/VORPCORE/vorp_core)
- [oxmysql](https://github.com/overextended/oxmysql)
- RedM (build `cerulean` / `rdr3`)

## 🚀 Instalação (plug-and-play)
1. Baixe a [última release](../../releases/latest).
2. Extraia a pasta como `imperium_anticheat` em `resources/`.
3. Adicione ao `server.cfg`, **após** o vorp_core e o oxmysql:
   ```cfg
   ensure vorp_core
   ensure oxmysql
   ensure imperium_anticheat
   ```
4. Inicie o servidor. As tabelas SQL são criadas automaticamente.
5. (Opcional) Edite `config.lua` para Discord/webhooks — veja [docs/CONFIG.md](docs/CONFIG.md).

> O resource **funciona sem nenhuma configuração** de Discord: o painel cai no
> fallback ACE. Veja [docs/INSTALL.md](docs/INSTALL.md).

## 🎯 Evitando falsos positivos
Mantenha `Config.General.observationMode = true` nos primeiros dias. Os
detectores vão **registrar** sem punir. Acompanhe os webhooks `[OBSERVAÇÃO]`,
ajuste os thresholds e só então desligue o modo. Detalhes em
[docs/FALSE_POSITIVES.md](docs/FALSE_POSITIVES.md) e [docs/DETECTORS.md](docs/DETECTORS.md).

## 🔐 Segurança
Nunca commite seu `botToken`/webhooks. Veja [SECURITY.md](SECURITY.md).

## 🤝 Contribuindo
Veja [CONTRIBUTING.md](CONTRIBUTING.md). Reportes de falso positivo são
especialmente bem-vindos (template de issue dedicado).

## 📄 Licença
[MIT](LICENSE).
