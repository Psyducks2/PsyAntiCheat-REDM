# Contribuindo

Obrigado por ajudar! Este projeto serve a comunidade RedM/VORP.

## Fluxo
1. Abra uma issue antes de PRs grandes.
2. Fork → branch (`feat/...`, `fix/...`) → PR contra `main`.
3. Um PR = uma mudança coesa. Commits no padrão
   [Conventional Commits](https://www.conventionalcommits.org/).

## Padrão de código
- Lua 5.4. Siga a arquitetura: `Config`/`Utils` em `shared`, VORP/Discord só no
  `bridge`, detectores em `client/`, autoridade/punição em `server/`.
- **Nunca** pune direto no detector: reporte via evento e use `Penalties.*`.
- **Sempre** valide `source > 0` e permissões em handlers de evento de servidor.
- Respeite `Config.General.observationMode` em qualquer caminho de punição novo.
- Ordem importa: registre arquivos novos na posição correta do `fxmanifest.lua`.

## Novo detector (checklist)
- [ ] `client/<nome>.lua` gated em `Config.<X>.active`.
- [ ] `server/<nome>.lua` que funila em `Penalties.*`.
- [ ] Bloco `Config.<X>` em `config.lua` **e** `config.example.lua`.
- [ ] Linha em `docs/DETECTORS.md` com risco de FP.
- [ ] Entrada no `CHANGELOG.md` (seção "Não lançado").
- [ ] `active = false` por padrão se o risco de FP for alto.

## CI
PRs rodam `luacheck`. Rode localmente: `luacheck .`.

## Segurança
Não inclua tokens/IDs reais. Veja `SECURITY.md`.
