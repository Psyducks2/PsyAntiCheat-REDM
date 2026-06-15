# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

`PsyAntiCheat-REDM` — a RedM (RDR2 multiplayer / CFX) server-side anticheat resource. Pure Lua + an NUI admin panel (HTML/CSS/JS). No build step, no package manager, no test suite. You edit `.lua`/`.html`/`.js` files and the FiveM/RedM server loads them.

- **Runtime:** RedM (`fx_version 'cerulean'`, `game 'rdr3'`, `lua54 'yes'`)
- **Framework dependency:** `vorp_core` (VORP). All player identity goes through it.
- **DB dependency:** `oxmysql` (use `exports.oxmysql:execute/fetch/insert`). Migration away from `ghmattimysql` is done — do not reintroduce it.
- **Language of code/comments/UI:** Portuguese (pt-BR). Match it.

## Running / testing

There are no local commands. To test, the resource must be placed in a RedM server's `resources/` and started:

```
ensure PsyAntiCheat-REDM   # or whatever the folder is named in server.cfg
```

Iterate in-game with `restart <resourceName>` from the server console. Verify behavior via the in-game admin panel (`/acpanel` by default, see `Config.Panel.command`) and the server console logs (prefixed `^*[PsyAntiCheat-REDM]`). DB tables (`anticheat_penalties`, bans, whitelist) are auto-created on first start via `CREATE TABLE IF NOT EXISTS`. `CLEANUP_FALSOS_POSITIVOS.sql` is a manual maintenance script to purge false-positive penalty rows.

## Load order matters

`fxmanifest.lua` lists every script explicitly and **order is load order**. Globals are shared across files in a realm with no `require`. Key invariant: a module that defines a global table (e.g. `Bridge`, `Permissions`, `Penalties`, `Webhook`, `Bans`, `Utils`, `Config`) must be listed *before* any file that calls it. When adding a file, insert it in the correct position in the right block (`shared_scripts` → `client_scripts` → `server_scripts`), not just at the end.

`Config` and `Utils` are `shared_scripts`, loaded first in both realms.

## Architecture

Three realms, one global-table-per-concern convention:

- **`shared/`** — `Config` (from `config.lua`), `Utils` (identifier extraction `GetSteamID`/`GetDiscordID`/`GetLicense`, logging, formatting). Available client + server.
- **`bridge/`** — the only place that talks to VORP and Discord directly. `Bridge.*` (server) wraps `vorp_core` for character/identity and does Discord REST calls (guild member → roles → permission map, cached `cacheTtlSeconds`). Everything else depends on Bridge, not on VORP. If VORP's API shape changes, fix it here only.
- **`client/`** — lightweight detectors. Each `client/<name>.lua` watches one thing (afk, speed, noclip, teleport, weapon, injectors, texture, resource-stop…) and, on suspicion, fires a `TriggerServerEvent("ac:...")`. Detectors are gated on `Config.<Feature>.active`. `client/panel.lua` is the NUI controller.
- **`server/`** — authority. Receives `ac:*` events, validates `source`, decides and records penalties. Client is never trusted: every server event handler re-checks `source > 0` and permissions.

### Penalty flow (the spine)

`server/penalties.lua` (`Penalties` table) is the single choke point for punishment. Detectors never punish directly — they report, and the server calls `Penalties.kick/warn/freeze/punish`.

- `Penalties.punish(src, reason, type)` reads the player's historical penalty count and escalates per `Config.PunishmentLevels.escalation` (warn → freeze → kick → tempban → permban by threshold).
- **Every** penalty path first calls `Permissions.IsACWhitelisted(src)` and bails if true. Preserve this guard when adding penalty paths.
- All penalties write to `anticheat_penalties` with `severity` + `action_taken` + JSON `metadata`, and notify Discord via `Webhook.Send(channel, payload)`.
- Public exports: `kickWithPenalty`, `punish`, `penaltyHistory`, `hasPenalties` (see bottom of `penalties.lua`).

### Permissions model (two independent systems)

1. **Anticheat whitelist** (`Permissions.IsACWhitelisted`) — who is *exempt from detection*. Driven by `group.admin` ACE (if `Config.Anticheat.whitelistAdmins`) and `Config.Anticheat.whitelistRoles` (Discord). Plus a DB-backed per-module whitelist (`server/whitelist.lua`).
2. **Admin-panel permissions** (`Permissions.CanManageBans`, `CanViewPenalties`, etc.) — who can *use the panel*. Resolved by `Bridge.GetDiscordPermissionMap` from `Config.Discord.roles` (roleId → permission list), with an ACE fallback (`Config.Framework.staffAce`).

Both ultimately hit the Discord bot API through Bridge. Don't bypass `Permissions.*` — every `ac:panel:*` server event must re-check the relevant `Permissions.Can*` before acting (the client is hostile).

### Admin panel (NUI)

`/acpanel` → `server/panel-api.lua` checks perms, sends `ac:openPanel` → `client/panel.lua` does `SetNuiFocus` + `SendNUIMessage`. Panel UI sends NUI callbacks → client re-emits `ac:panel:get*` server events → server replies with `ac:panel:receive*`. The request/reply event-pair naming (`getX`/`receiveX`) is the convention; follow it for new panel features.

NUI assets: `fxmanifest.lua` loads `html/index.html` + `html/css/*.css` + `html/js/*.js`. The panel lives in `html/js/` (`app.js`, `api.js`, `dashboard.js`, `players.js`, `penalties.js`, `bans.js`) and `html/css/`. Dynamic table action buttons (kick/ban/unban/remove-whitelist) use `data-action` + a single delegated click listener in `app.js` (never inline `onclick` with player data — names are escaped via `escapeHtml`, which escapes quotes too).

When touching NUI, the `redm-nui-skill` skill is available and should be used (it enforces a RedM-specific NUI checklist: mouse-focus on restart, callback leaks, Modal vs HUD).

## Conventions

- Server event handlers: capture `local _source = source` immediately, validate `_source and _source > 0`, then permission-check. There's a kick rate-limiter pattern in `server/server.lua` worth imitating for any client-triggerable action.
- DB: always `exports.oxmysql:*` with `?` placeholders. Never string-concat user/identifier data into SQL.
- New detector = new `client/<name>.lua` gated on `Config.<X>.active`, plus a `server/<name>.lua` handler that funnels into `Penalties.*`. Add both to `fxmanifest.lua` in order, and add the `Config.<X>` block to `config.lua`.
- Logging: `Utils.Log(msg, "info"|"warn"|"error"|"success")`.

## Security note

Secrets (`botToken`, `guildId`, webhooks) are **placeholders** in `config.lua`
(`SEU_*`) and must be filled locally only — never committed. `server/bootcheck.lua`
warns at boot if `Config.Discord.active` is true while creds remain placeholders.
The legacy token that was once committed has been rotated/invalidated (see
`SECURITY.md`). When adding config, keep `config.example.lua` in sync.
