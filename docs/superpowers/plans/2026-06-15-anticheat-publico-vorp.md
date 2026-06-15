# Anticheat Público VORP — Plano de Implementação (Waves até Publicação)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) ou superpowers:executing-plans para executar este plano wave-a-wave, task-a-task. Os passos usam checkbox (`- [ ]`) para tracking.

**Goal:** Transformar o `ImperiumAnticheat` (resource RedM/VORP privado, com chaves hardcoded) em um projeto open-source MIT, plug-and-play, confiável e com baixíssimo índice de falsos positivos, pronto para publicação pública no GitHub.

**Architecture:** Mantém a arquitetura atual (realms `shared`/`bridge`/`client`/`server`, tabelas-globais por responsabilidade, choke point único de punição em `Penalties.*`). Adiciona quatro camadas novas: (1) saneamento de segredos + validação de boot, (2) camada anti-falso-positivo unificada (whitelist + thresholds + auto-detecção de recursos VORP + modo observação global), (3) infraestrutura de versionamento/release (SemVer + CHANGELOG + auto-update checker), (4) documentação e tooling de comunidade.

**Tech Stack:** Lua 5.4 (RedM `cerulean`/`rdr3`), `vorp_core`, `oxmysql`, NUI (HTML/CSS/JS), GitHub (Releases, Actions, luacheck).

**Decisões travadas (do brainstorming):**
- Segredos: `config.lua` com **placeholders** (`SEU_TOKEN_AQUI`) + validação de boot que avisa se não preenchido.
- Versionamento: **SemVer + CHANGELOG.md + GitHub Releases** (tags `vX.Y.Z`).
- Licença: **MIT**.
- Anti-FP: **whitelist unificada + thresholds por detector + auto-detecção de dependências VORP + modo observação (log-only) global**.

---

## Nota de adaptação ao TDD

Este resource RedM **não tem runner de testes automatizado** (sem busted/luacheck instalado, sem harness in-game programável). Onde a skill `writing-plans` pede "rodar o teste e ver falhar/passar", adaptamos para **verificação manual determinística**:

- **Verificação de console:** `restart imperium_anticheat` no console do servidor e conferir a linha de log exata esperada (prefixo `^*[ImperiumAnticheat]`).
- **Verificação in-game:** comando/ação específica + resultado observável (notificação, painel, kick).
- **Verificação estática:** `luacheck <arquivo>` (instalado na Wave 6) ou inspeção do arquivo.

Cada task abaixo declara o método de verificação. Trate "Expected" como o critério de aceitação binário.

> **Convenção de nome do resource:** o plano assume que a pasta/resource será renomeada para `imperium_anticheat` na Wave 5 (Task 5.1). Até lá, use o nome atual da pasta nos comandos `restart`/`ensure`.

---

## File Structure (mapa de decomposição)

Arquivos **novos** criados por este plano:

- `LICENSE` — texto MIT.
- `.gitignore` — ignora segredos locais, logs, lixo de editor.
- `CHANGELOG.md` — histórico SemVer (Keep a Changelog).
- `README.md` — apresentação, instalação plug-and-play, config, FAQ falsos-positivos.
- `CONTRIBUTING.md` — como contribuir, padrão de detector, fluxo de PR.
- `SECURITY.md` — política de divulgação + aviso de não commitar tokens.
- `docs/INSTALL.md` — guia passo-a-passo de instalação.
- `docs/CONFIG.md` — referência de cada bloco `Config.*`.
- `docs/DETECTORS.md` — lista de detectores, o que cada um pega, sensibilidade, risco de FP.
- `docs/FALSE_POSITIVES.md` — guia de calibração anti-falso-positivo.
- `config.example.lua` — cópia versionada do config com placeholders (fonte da verdade do template).
- `server/bootcheck.lua` — valida config no boot (placeholders preenchidos, deps presentes), imprime banner de status.
- `server/compat.lua` — auto-detecta recursos VORP/comuns iniciados e popula whitelists de compatibilidade (FX, resource-stop, etc.).
- `.github/ISSUE_TEMPLATE/bug_report.yml`, `.github/ISSUE_TEMPLATE/false_positive.yml`, `.github/ISSUE_TEMPLATE/feature_request.yml`
- `.github/PULL_REQUEST_TEMPLATE.md`
- `.github/workflows/lint.yml` — CI luacheck.
- `.luacheckrc` — config do luacheck com globais RedM/VORP.

Arquivos **modificados**:

- `config.lua` — remover segredos reais → placeholders; adicionar `Config.General` (versão, observationMode, debug) e `Config.Compat` (auto-detect).
- `server/penalties.lua` — respeitar `Config.General.observationMode` (log-only) em todo caminho de punição.
- `server/versioner.lua` — reescrever (hoje 100% comentado) como checker de update opt-in.
- `server/server.lua` — inicializar bootcheck banner / versioner.
- `bridge/server.lua` — `Bridge.IsStaff` e leitura de Discord tolerantes a placeholders.
- `fxmanifest.lua` — adicionar `bootcheck.lua`, `compat.lua`; bump de `version`; metadados (`repository`, `description`).
- `CLAUDE.md` — atualizar nota de segredos após saneamento.

---

# WAVE 0 — Saneamento de Segurança & Baseline Legal

**Objetivo da wave:** remover toda chave/ID/token real do código, estabelecer base legal (MIT) e higiene de repo. Pré-requisito absoluto antes de qualquer push público.

### Task 0.1: Remover segredos do `config.lua` (Discord)

**Files:**
- Modify: `config.lua:7-41` (bloco `Config.Discord`)

- [ ] **Step 1: Substituir o bloco `Config.Discord` por placeholders**

Substituir o conteúdo atual (linhas 7–41) por:

```lua
Config.Discord = {
    active = false, -- defina true após preencher guildId e botToken

    -- ⚠️ NUNCA commite valores reais. Preencha localmente.
    guildId  = 'SEU_GUILD_ID',
    botToken = 'SEU_BOT_TOKEN',
    cacheTtlSeconds = 300,

    webhookAvatar = "https://cdn2.iconfinder.com/data/icons/frosted-glass/256/Danger.png",
    webhookName = "ImperiumAnticheat",

    -- roleId -> lista de permissões do painel admin
    roles = {
        -- ['ROLE_ID_DO_STAFF'] = {
        --     'admin_panel', 'view_penalties', 'manage_bans',
        --     'manage_whitelist', 'clear_penalties', 'screenshot_player'
        -- },
    },

    -- Webhooks por tipo de evento (deixe '' para desativar)
    webhooks = {
        penalties     = '',
        kicks         = '',
        bans          = '',
        alerts        = '',
        admin_actions = '',
        suspicious    = ''
    },

    lang = {
        kick = "Expulso por: "
    }
}
```

- [ ] **Step 2: Verificar que nenhum segredo real permanece no arquivo**

Run: `grep -nE "MTQ|GbfufD|139181|150054|146686" config.lua`
Expected: **nenhuma saída** (nenhum match dos tokens/IDs reais conhecidos).

- [ ] **Step 3: Commit**

```bash
git add config.lua
git commit -m "security: replace hardcoded Discord token/guild with placeholders"
```

### Task 0.2: Varredura global por segredos remanescentes

**Files:**
- Inspect: todos os arquivos do repo

- [ ] **Step 1: Procurar IDs/tokens/webhooks reais em todo o repo**

Run: `grep -rnE "discord\.com/api/webhooks|Bot [A-Za-z0-9._-]{30,}|[0-9]{17,19}" . --include=*.lua --include=*.js --include=*.html --include=*.sql | grep -v "SEU_"`
Expected: **nenhuma saída**. Se aparecer algo, é um segredo real — substituir por placeholder antes de prosseguir.

- [ ] **Step 2: Confirmar que `CLEANUP_FALSOS_POSITIVOS.sql` não contém identifiers reais**

Run: `grep -nE "steam:|discord:|license:|[0-9]{17,19}" CLEANUP_FALSOS_POSITIVOS.sql`
Expected: nenhum identifier real de jogador (apenas placeholders/comentários). Se houver, anonimizar.

- [ ] **Step 3: Commit (se houve mudança)**

```bash
git add -A
git commit -m "security: scrub residual secrets and real identifiers from repo"
```

### Task 0.3: Adicionar `.gitignore`

**Files:**
- Create: `.gitignore`

- [ ] **Step 1: Criar `.gitignore`**

```gitignore
# Segredos locais — nunca versionar
config.local.lua
*.secret.lua
.env

# Logs e dumps
*.log
logs/

# Editor / OS
.vscode/
.idea/
*.swp
.DS_Store
Thumbs.db

# Backups gerados por skills/ferramentas
*.original.md
*.bak
```

- [ ] **Step 2: Verificar**

Run: `cat .gitignore | head -1`
Expected: `# Segredos locais — nunca versionar`

- [ ] **Step 3: Commit**

```bash
git add .gitignore
git commit -m "chore: add .gitignore"
```

### Task 0.4: Adicionar licença MIT

**Files:**
- Create: `LICENSE`

- [ ] **Step 1: Criar `LICENSE` (MIT)**

```
MIT License

Copyright (c) 2026 Imperium

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

- [ ] **Step 2: Verificar**

Run: `head -1 LICENSE`
Expected: `MIT License`

- [ ] **Step 3: Commit**

```bash
git add LICENSE
git commit -m "docs: add MIT license"
```

### Task 0.5: `SECURITY.md` + rotação de credenciais

**Files:**
- Create: `SECURITY.md`

- [ ] **Step 1: Criar `SECURITY.md`**

```markdown
# Política de Segurança

## Reportar vulnerabilidades

Não abra issue pública para vulnerabilidades. Envie um report privado via
**GitHub Security Advisories** (aba *Security* → *Report a vulnerability*) ou
pelo Discord da comunidade (canal de contato no README).

## Credenciais

Este resource **nunca** deve conter tokens, guild IDs ou webhooks reais no
código versionado. Preencha-os apenas no seu `config.lua` local (já protegido
contra commit acidental — veja `.gitignore` para padrões locais).

Se você acredita que um token foi exposto em um commit:
1. **Rotacione imediatamente** o token no Discord Developer Portal.
2. Gere um novo webhook e descarte o antigo.
3. Reporte conforme acima.

## Versões suportadas

Apenas a última `MINOR` da última `MAJOR` recebe correções de segurança.
```

- [ ] **Step 2: AÇÃO MANUAL DO MANTENEDOR (fora do código) — rotacionar o token exposto**

O `botToken` que estava em `config.lua` foi versionado em histórico e deve ser tratado como **comprometido**. No Discord Developer Portal: *Reset Token* do bot e *Delete* de qualquer webhook que tenha sido commitado. Esta task não é de código — marque o checkbox só após executar no portal.

Expected: token antigo invalidado no portal (não há verificação automatizada possível).

- [ ] **Step 3: Commit**

```bash
git add SECURITY.md
git commit -m "docs: add security policy"
```

---

# WAVE 1 — Config Estruturado & Validação de Boot

**Objetivo da wave:** tornar a configuração plug-and-play e à prova de erro: bloco geral com versão/modo observação, template versionado, e um bootcheck que diagnostica problemas comuns no start (deps faltando, placeholders não preenchidos) com mensagens claras.

### Task 1.1: Adicionar `Config.General` ao `config.lua`

**Files:**
- Modify: `config.lua:1-1` (logo após `Config = {}`)

- [ ] **Step 1: Inserir bloco `Config.General` no topo, após `Config = {}`**

```lua
Config = {}

-- ╔══════════════════════════════════════════════════╗
-- ║                  GERAL / NÚCLEO                   ║
-- ╚══════════════════════════════════════════════════╝

Config.General = {
    -- Versão lida do fxmanifest; não edite aqui.
    -- Idioma das mensagens internas de log: 'pt-BR' | 'en'
    locale = 'pt-BR',

    -- 🛡️ MODO OBSERVAÇÃO (log-only)
    -- Quando true, NENHUM detector pune (kick/ban/freeze). Apenas registra
    -- penalidades e dispara webhooks marcados como [OBSERVAÇÃO]. Use isto nos
    -- primeiros dias para calibrar thresholds sem afetar jogadores legítimos.
    observationMode = true,

    -- Logs verbosos de debug no console
    debug = false,

    -- Checagem de atualização contra o GitHub no boot (opt-in)
    checkForUpdates = true,
    repository = 'SEU_USUARIO/imperium_anticheat'
}
```

- [ ] **Step 2: Verificar sintaxe Lua do arquivo**

Run: `luac -p config.lua 2>&1 || lua5.4 -e "assert(loadfile('config.lua'))" 2>&1`
Expected: nenhum erro de sintaxe (sem saída ou "OK"). Se `luac`/`lua5.4` não existir nesta máquina, pular — será validado no boot (Task 1.4) e no luacheck (Wave 6).

- [ ] **Step 3: Commit**

```bash
git add config.lua
git commit -m "feat(config): add General block with observation mode and version metadata"
```

### Task 1.2: Adicionar `Config.Compat` (auto-detecção) ao `config.lua`

**Files:**
- Modify: `config.lua` (antes do bloco `Config.Framework`, perto do fim)

- [ ] **Step 1: Inserir bloco `Config.Compat`**

```lua
-- ╔══════════════════════════════════════════════════╗
-- ║       COMPATIBILIDADE / ANTI-FALSO-POSITIVO      ║
-- ╚══════════════════════════════════════════════════╝

Config.Compat = {
    -- Auto-detecta recursos iniciados no servidor e os isenta de detectores
    -- propensos a falso positivo (resource-stop, fx-spam, etc.).
    autoDetect = true,

    -- Recursos VORP/base sempre considerados legítimos (semente da auto-detecção).
    -- A auto-detecção ADICIONA a esta lista; ela não substitui.
    knownResources = {
        'vorp_core', 'vorp_inventory', 'vorp_character', 'vorp_menu',
        'vorp_metabolism', 'vorp_hud', 'vorp_doglife', 'vorp_lib',
        'oxmysql', 'oxmysqlmodule', 'chat', 'mapmanager', 'sessionmanager',
        'spawnmanager', 'hardcap', 'rconlog', 'webpack'
    },

    -- Prefixos de recurso tratados como base de framework (whitelist por prefixo).
    knownPrefixes = { 'vorp_', 'ox_', 'redem' },

    -- Eventos ptFx legítimos comuns (alimenta Config.FX.fxWhitelist em runtime).
    knownFxEvents = {}
}
```

- [ ] **Step 2: Verificar presença**

Run: `grep -n "Config.Compat" config.lua`
Expected: linha com `Config.Compat = {`.

- [ ] **Step 3: Commit**

```bash
git add config.lua
git commit -m "feat(config): add Compat block for VORP dependency auto-detection"
```

### Task 1.3: Criar `config.example.lua` (template versionado)

**Files:**
- Create: `config.example.lua`

- [ ] **Step 1: Copiar o `config.lua` saneado para `config.example.lua`**

Run: `cp config.lua config.example.lua`
Expected: arquivo `config.example.lua` criado, idêntico ao `config.lua` (que já está com placeholders).

- [ ] **Step 2: Verificar que o exemplo tem placeholders e não segredos**

Run: `grep -c "SEU_" config.example.lua`
Expected: número ≥ 2 (pelo menos `SEU_GUILD_ID` e `SEU_BOT_TOKEN`).

- [ ] **Step 3: Commit**

```bash
git add config.example.lua
git commit -m "docs: add versioned config.example.lua template"
```

### Task 1.4: Criar `server/bootcheck.lua` (validação de boot)

**Files:**
- Create: `server/bootcheck.lua`
- Modify: `fxmanifest.lua` (registrar o script)

- [ ] **Step 1: Criar `server/bootcheck.lua`**

```lua
-- ╔══════════════════════════════════════════════════╗
-- ║   ImperiumAnticheat — Boot Check / Diagnóstico    ║
-- ╚══════════════════════════════════════════════════╝
-- Valida config e dependências no start. Não interrompe o boot;
-- apenas diagnostica com mensagens claras para evitar mau uso.

BootCheck = {}

local REQUIRED_DEPS = { 'vorp_core', 'oxmysql' }

local function depStarted(name)
    return GetResourceState(name) == 'started' or GetResourceState(name) == 'starting'
end

local function isPlaceholder(v)
    if type(v) ~= 'string' then return false end
    return v == '' or v:find('^SEU_') ~= nil
end

function BootCheck.Run()
    local resName = GetCurrentResourceName()
    local version = GetResourceMetadata(resName, 'version', 0) or '?'
    local problems = {}
    local notes = {}

    -- 1) Dependências obrigatórias
    for _, dep in ipairs(REQUIRED_DEPS) do
        if not depStarted(dep) then
            problems[#problems + 1] = ("Dependência ausente/parada: '%s'"):format(dep)
        end
    end

    -- 2) Discord ativo mas com placeholders
    if Config.Discord.active then
        if isPlaceholder(Config.Discord.guildId) or isPlaceholder(Config.Discord.botToken) then
            problems[#problems + 1] =
                "Config.Discord.active = true mas guildId/botToken não preenchidos (placeholders)."
        end
    else
        notes[#notes + 1] = "Discord desativado — painel usará apenas fallback ACE (Config.Framework)."
    end

    -- 3) Modo observação
    if Config.General.observationMode then
        notes[#notes + 1] = "MODO OBSERVAÇÃO ATIVO — detectores registram mas NÃO punem."
    end

    -- Banner
    print('^5============================================================^7')
    print(('^5  ImperiumAnticheat ^7v%s ^5— boot check^7'):format(version))
    if #problems == 0 then
        print('^2  Status: OK^7')
    else
        print('^1  Status: ' .. #problems .. ' problema(s) encontrado(s)^7')
        for _, p in ipairs(problems) do
            print('^1   ✖ ' .. p .. '^7')
        end
    end
    for _, n in ipairs(notes) do
        print('^3   • ' .. n .. '^7')
    end
    print('^5============================================================^7')

    return #problems == 0
end

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    -- Pequeno atraso para deps reportarem estado 'started'
    SetTimeout(2000, BootCheck.Run)
end)
```

- [ ] **Step 2: Registrar em `fxmanifest.lua`**

Adicionar `'server/bootcheck.lua',` como **primeira** linha do bloco `server_scripts` (logo após `'bridge/server.lua',`), pois deve rodar cedo e só depende de `Config`/`Utils` (que são `shared_scripts`, já carregados):

```lua
server_scripts {
    'bridge/server.lua',
    'server/bootcheck.lua',
    'server/webhooks.lua',
    -- ... resto inalterado
```

- [ ] **Step 3: Verificar banner no boot**

Run (console do servidor): `restart imperium_anticheat`
Expected: aparece o banner `ImperiumAnticheat vX.Y.Z — boot check` com `Status: OK` (ou lista de problemas), e a nota `MODO OBSERVAÇÃO ATIVO` enquanto `observationMode = true`.

- [ ] **Step 4: Commit**

```bash
git add server/bootcheck.lua fxmanifest.lua
git commit -m "feat: add boot check that validates deps and config on start"
```

---

# WAVE 2 — Camada Anti-Falso-Positivo

**Objetivo da wave:** o coração do projeto. Modo observação global respeitado por todo caminho de punição; auto-detecção de recursos VORP alimentando as whitelists de compatibilidade; thresholds já existentes documentados e centralizados.

### Task 2.1: Modo observação respeitado em `Penalties` (log-only)

**Files:**
- Modify: `server/penalties.lua:138-218` (funções `kick`, `freeze`, e ponto de punição)

- [ ] **Step 1: Adicionar guard de observação no topo de `registerPenalty` e nas ações punitivas**

Em `server/penalties.lua`, adicionar uma função helper logo após `Penalties = {}` (linha 8):

```lua
-- Retorna true se estamos em modo observação (não punir, apenas registrar)
local function isObservation()
    return Config.General and Config.General.observationMode == true
end
```

Depois, em `Penalties.kick` (atualmente linha ~138), logo após o guard de whitelist e o `registerPenalty(...)`, **antes** do `DropPlayer`, inserir:

```lua
    if isObservation() then
        Utils.Log("[OBSERVAÇÃO] kick suprimido para " ..
            (GetPlayerName(src) or "?") .. " — motivo: " .. tostring(reason), "warn")
        if Webhook then
            Webhook.Send('suspicious', {
                modo = "OBSERVAÇÃO (não punido)",
                player_name = GetPlayerName(src) or "Desconhecido",
                identifier = Utils.GetSteamID(src) or "N/A",
                reason = reason,
                violation_type = violationType or "unknown"
            })
        end
        return
    end
```

(Inserir esse bloco imediatamente antes da linha `local kickMsg = ...` / `DropPlayer(src, kickMsg)`.)

- [ ] **Step 2: Aplicar o mesmo guard em `Penalties.freeze`**

Em `Penalties.freeze`, antes do `TriggerClientEvent('ac:freezePlayer', ...)`, inserir:

```lua
    if isObservation() then
        Utils.Log("[OBSERVAÇÃO] freeze suprimido para " ..
            (GetPlayerName(src) or "?") .. " — motivo: " .. tostring(reason), "warn")
        return
    end
```

- [ ] **Step 3: Garantir que `Penalties.punish` não escale para ban em observação**

Em `Penalties.punish`, no início do callback de `getPenaltyCount` (antes de `local action, duration = ...`), inserir:

```lua
        if isObservation() then
            Penalties.warn(src, reason, violationType) -- warn nunca pune, só registra
            return
        end
```

- [ ] **Step 4: Verificar in-game**

Com `Config.General.observationMode = true` e algum detector simples ativo (ex.: `Config.Commands.active = true`), executar no chat de um jogador de teste **não-whitelisted** um comando da blacklist (ex.: `bomb`).
Expected: jogador **NÃO** é kickado; console mostra `[OBSERVAÇÃO] kick suprimido para <nome>`; linha gravada em `anticheat_penalties`.

- [ ] **Step 5: Verificar modo punitivo**

Setar `Config.General.observationMode = false`, `restart`, repetir o comando blacklisted com jogador de teste.
Expected: jogador é kickado normalmente. Reverter para `true` ao final.

- [ ] **Step 6: Commit**

```bash
git add server/penalties.lua
git commit -m "feat(anti-fp): honor global observation mode across all penalty paths"
```

### Task 2.2: Criar `server/compat.lua` (auto-detecção de dependências)

**Files:**
- Create: `server/compat.lua`
- Modify: `fxmanifest.lua` (registrar após `bootcheck.lua`)

- [ ] **Step 1: Criar `server/compat.lua`**

```lua
-- ╔══════════════════════════════════════════════════╗
-- ║   ImperiumAnticheat — Compat / Auto-Detecção      ║
-- ╚══════════════════════════════════════════════════╝
-- Detecta recursos iniciados e os isenta de detectores propensos a FP.
-- Alimenta Config.KickOnResourceStop.whitelist em runtime.

Compat = {}

Compat.trustedResources = {}

local function isPrefixed(name)
    for _, prefix in ipairs(Config.Compat.knownPrefixes or {}) do
        if name:sub(1, #prefix) == prefix then
            return true
        end
    end
    return false
end

local function trust(name)
    if Compat.trustedResources[name] then return end
    Compat.trustedResources[name] = true
    -- Isenta de "resource stop kick"
    if Config.KickOnResourceStop and Config.KickOnResourceStop.whitelist then
        if not Utils.TableContains(Config.KickOnResourceStop.whitelist, name) then
            Config.KickOnResourceStop.whitelist[#Config.KickOnResourceStop.whitelist + 1] = name
        end
    end
end

function Compat.Scan()
    if not Config.Compat or not Config.Compat.autoDetect then return end

    -- Semente: recursos conhecidos explicitamente
    for _, name in ipairs(Config.Compat.knownResources or {}) do
        trust(name)
    end

    -- Varre todos os recursos iniciados e confia nos que casam prefixo conhecido
    local total = GetNumResources()
    for i = 0, total - 1 do
        local name = GetResourceByFindIndex(i)
        if name and isPrefixed(name) then
            trust(name)
        end
    end

    local count = 0
    for _ in pairs(Compat.trustedResources) do count = count + 1 end
    Utils.Log("Compat: " .. count .. " recurso(s) confiável(is) detectado(s).", "info")
end

function Compat.IsTrusted(resourceName)
    return Compat.trustedResources[resourceName] == true
end

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    SetTimeout(2500, Compat.Scan)
end)

-- Reavalia quando um novo recurso sobe após o boot
AddEventHandler('onResourceStart', function(res)
    if res == GetCurrentResourceName() then return end
    if Config.Compat and Config.Compat.autoDetect and isPrefixed(res) then
        trust(res)
    end
end)
```

- [ ] **Step 2: Registrar em `fxmanifest.lua`** (logo após `'server/bootcheck.lua',`)

```lua
    'server/bootcheck.lua',
    'server/compat.lua',
```

- [ ] **Step 3: Verificar log de detecção**

Run (console): `restart imperium_anticheat`
Expected: linha `[ImperiumAnticheat] Compat: N recurso(s) confiável(is) detectado(s).` com N ≥ número de recursos `vorp_*`/`ox_*` rodando.

- [ ] **Step 4: Commit**

```bash
git add server/compat.lua fxmanifest.lua
git commit -m "feat(anti-fp): auto-detect VORP/known resources and whitelist them"
```

### Task 2.3: Usar `Compat` no detector de resource-stop

**Files:**
- Modify: `server/resourcestop.lua`

- [ ] **Step 1: Inspecionar o handler atual**

Run: `cat server/resourcestop.lua`
Expected: identificar onde ele decide kickar ao parar um resource (provável `onResourceStop` + checagem contra `Config.KickOnResourceStop.whitelist`).

- [ ] **Step 2: Adicionar checagem `Compat.IsTrusted` antes de punir**

No ponto onde decide punir (antes de `Penalties.kick`/`DropPlayer`), adicionar:

```lua
        if Compat and Compat.IsTrusted(stoppedResource) then
            return -- recurso de framework confiável; não punir
        end
```

(`stoppedResource` = variável local que contém o nome do recurso parado nesse handler — ajustar ao nome real usado no arquivo.)

- [ ] **Step 3: Verificar**

Com `Config.KickOnResourceStop.active = true` e `observationMode = false`, no console: `stop vorp_inventory` (ou outro recurso de teste descartável).
Expected: nenhum jogador é kickado por parar um recurso confiável; console não registra penalidade de `resource_stop` para ele. (Reiniciar o recurso parado depois.)

- [ ] **Step 4: Commit**

```bash
git add server/resourcestop.lua
git commit -m "feat(anti-fp): skip resource-stop penalty for trusted/framework resources"
```

### Task 2.4: Documentar sensibilidade dos detectores (sem mudar comportamento)

**Files:**
- Create: `docs/DETECTORS.md`

- [ ] **Step 1: Criar `docs/DETECTORS.md`** com a tabela real extraída do `config.lua`

```markdown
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
```

- [ ] **Step 2: Verificar consistência com o config real**

Run: `grep -nE "active = (true|false)" config.lua`
Expected: os valores `active` batem com a coluna "Padrão" da tabela. Corrigir a tabela se divergir.

- [ ] **Step 3: Commit**

```bash
git add docs/DETECTORS.md
git commit -m "docs: document all detectors, defaults and FP risk"
```

---

# WAVE 3 — Robustez de Compatibilidade VORP

**Objetivo da wave:** garantir que o resource não quebra se o VORP mudar de forma de retorno e que o bridge degrada com elegância, evitando o pior tipo de falso positivo (crash → kicks em massa).

### Task 3.1: Bridge tolerante a placeholders de Discord

**Files:**
- Modify: `bridge/server.lua:42-47` (`Bridge.IsStaff`) e `bridge/server.lua:66-68`

- [ ] **Step 1: Endurecer `Bridge.GetDiscordPermissionMap` contra placeholders**

O guard atual (`bridge/server.lua:68`) checa `'SEU_GUILD_ID'`/`'SEU_BOT_TOKEN'`. Ampliar para cobrir string vazia e padrão `^SEU_`:

```lua
function Bridge.GetDiscordPermissionMap(source)
    if not Config.Discord.active then return {} end
    local gid, tok = Config.Discord.guildId, Config.Discord.botToken
    local function bad(v) return not v or v == '' or tostring(v):find('^SEU_') ~= nil end
    if bad(gid) or bad(tok) then return {} end
    -- ... resto inalterado
```

- [ ] **Step 2: Verificar fallback ACE funciona sem Discord**

Setar `Config.Discord.active = false`, `Config.Framework.useAceFallback = true`, e dar `add_ace` ao staff de teste para `imperiumanticheat.staff`. No jogo: `/acpanel`.
Expected: painel abre via ACE mesmo sem Discord configurado; nenhum erro de HTTP no console.

- [ ] **Step 3: Commit**

```bash
git add bridge/server.lua
git commit -m "fix(bridge): treat empty/placeholder Discord creds as disabled"
```

### Task 3.2: `Bridge.GetCharacter` defensivo

**Files:**
- Modify: `bridge/server.lua:22-29`

- [ ] **Step 1: Proteger contra `Core` nulo / API VORP ausente**

```lua
function Bridge.GetCharacter(source)
    if not Core then return nil end
    local ok, user = pcall(function() return Core.getUser(source) end)
    if not ok or not user then return nil end
    if type(user.getUsedCharacter) == 'function' then
        local c = user.getUsedCharacter()
        return c
    end
    return user.getUsedCharacter
end
```

- [ ] **Step 2: Verificar que painel/identidade não erra com VORP carregando**

Reiniciar `imperium_anticheat` **antes** do `vorp_core` terminar de subir (ou logo após restart geral) e abrir o painel.
Expected: nenhum erro Lua `attempt to index nil`; no pior caso retorna identidade `Desconhecido`, sem crash.

- [ ] **Step 3: Commit**

```bash
git add bridge/server.lua
git commit -m "fix(bridge): guard GetCharacter against nil Core / VORP API changes"
```

---

# WAVE 4 — Versionamento & Release Infra

**Objetivo da wave:** SemVer real, CHANGELOG, checker de atualização funcionando (hoje 100% comentado) e metadados de manifest corretos.

### Task 4.1: Bump de versão e metadados no `fxmanifest.lua`

**Files:**
- Modify: `fxmanifest.lua:70` (e adicionar metadados)

- [ ] **Step 1: Atualizar versão e adicionar metadados**

Trocar `version '2.0.0'` por `version '2.1.0'` (esta release introduz observation mode + anti-FP — MINOR, retrocompatível). Adicionar ao topo do manifest (após `author 'Imperium'`):

```lua
description 'Anticheat plug-and-play para servidores RedM baseados em VORP'
repository 'https://github.com/SEU_USUARIO/imperium_anticheat'
```

- [ ] **Step 2: Verificar**

Run: `grep -nE "version |description |repository " fxmanifest.lua`
Expected: `version '2.1.0'`, mais as linhas `description` e `repository`.

- [ ] **Step 3: Commit**

```bash
git add fxmanifest.lua
git commit -m "chore(release): bump to 2.1.0 and add manifest metadata"
```

### Task 4.2: Criar `CHANGELOG.md`

**Files:**
- Create: `CHANGELOG.md`

- [ ] **Step 1: Criar `CHANGELOG.md` (Keep a Changelog + SemVer)**

```markdown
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
- Bridge tolerante a credenciais Discord vazias/placeholder.
- Detector de resource-stop isenta recursos de framework confiáveis.

### Segurança
- Removidos token/guild/webhooks reais hardcoded do `config.lua`.

## [2.0.0] - anterior
- Base original (migração para oxmysql, painel NUI, sistema de penalidades em níveis).
```

- [ ] **Step 2: Verificar**

Run: `grep -n "## \[2.1.0\]" CHANGELOG.md`
Expected: encontra o cabeçalho da versão 2.1.0.

- [ ] **Step 3: Commit**

```bash
git add CHANGELOG.md
git commit -m "docs: add CHANGELOG following Keep a Changelog / SemVer"
```

### Task 4.3: Reescrever `server/versioner.lua` (update checker opt-in)

**Files:**
- Modify: `server/versioner.lua` (substituir todo o conteúdo comentado)

- [ ] **Step 1: Substituir o arquivo inteiro por implementação funcional**

```lua
-- ╔══════════════════════════════════════════════════╗
-- ║   ImperiumAnticheat — Update Checker (opt-in)     ║
-- ╚══════════════════════════════════════════════════╝
-- Compara a versão local com a última release no GitHub.
-- Opt-in via Config.General.checkForUpdates.

Versioner = {}

-- Compara "X.Y.Z" → -1 (a<b), 0 (igual), 1 (a>b)
local function cmpVersion(a, b)
    local function parts(v)
        local t = {}
        for n in tostring(v):gmatch('%d+') do t[#t + 1] = tonumber(n) end
        return t
    end
    local pa, pb = parts(a), parts(b)
    for i = 1, math.max(#pa, #pb) do
        local x, y = pa[i] or 0, pb[i] or 0
        if x ~= y then return x < y and -1 or 1 end
    end
    return 0
end

function Versioner.Check()
    if not (Config.General and Config.General.checkForUpdates) then return end
    local repo = Config.General.repository
    if not repo or repo:find('^SEU_') then return end

    local resName = GetCurrentResourceName()
    local current = GetResourceMetadata(resName, 'version', 0) or '0.0.0'
    local url = ('https://api.github.com/repos/%s/releases/latest'):format(repo)

    PerformHttpRequest(url, function(status, body)
        if status ~= 200 or not body then return end
        local ok, decoded = pcall(json.decode, body)
        if not ok or not decoded or not decoded.tag_name then return end
        local latest = (decoded.tag_name:gsub('^v', ''))
        local c = cmpVersion(current, latest)
        if c < 0 then
            print('^1[ImperiumAnticheat] Desatualizado! Local '..current..' < '..latest..'^7')
            print('^4   Atualize: '..(decoded.html_url or ('https://github.com/'..repo))..'^7')
        elseif c == 0 then
            print('^2[ImperiumAnticheat] Atualizado (v'..current..').^7')
        else
            print('^3[ImperiumAnticheat] Versão de desenvolvimento (v'..current..' > '..latest..').^7')
        end
    end, 'GET', '', { ['User-Agent'] = 'ImperiumAnticheat' })
end

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    SetTimeout(5000, Versioner.Check)
end)
```

- [ ] **Step 2: Verificar (com repo já publicado tem release; antes disso, só não deve crashar)**

Run (console): `restart imperium_anticheat`
Expected: nenhum erro Lua. Se `Config.General.repository` ainda for `SEU_USUARIO/...`, o checker retorna cedo silenciosamente (sem HTTP). Após publicação real (Wave 7), espera-se a linha `Atualizado (vX.Y.Z)`.

- [ ] **Step 3: Commit**

```bash
git add server/versioner.lua
git commit -m "feat: implement opt-in GitHub release update checker"
```

---

# WAVE 5 — Documentação & Identidade do Projeto

**Objetivo da wave:** tornar o projeto autoexplicativo para quem nunca viu. README forte, guias de instalação/config, e renomear o resource para um identificador estável.

### Task 5.1: Padronizar nome do resource

**Files:**
- N/A (operação de pasta + referências)

- [ ] **Step 1: Definir nome canônico**

Nome do resource: `imperium_anticheat` (snake_case, padrão FiveM/RedM). A pasta atual `PsyAntiCheat-REDM` é o repo git; o resource entregue dentro de `resources/` deve ser `imperium_anticheat`. Documentar isso no README (Task 5.2). Nenhuma referência interna usa o nome da pasta exceto comandos `ensure`/`restart` (que são do operador), então não há mudança de código aqui.

- [ ] **Step 2: Verificar ausência de hardcode do nome antigo**

Run: `grep -rni "PsyAntiCheat\|imperiumbandos" . --include=*.lua --include=*.js`
Expected: nenhuma referência funcional ao nome da pasta no código (comentários de "padrão ImperiumBandos" podem ficar, mas confirmar que não há lógica dependente).

- [ ] **Step 3: Commit (se houve ajuste)**

```bash
git add -A
git commit -m "chore: standardize resource name to imperium_anticheat"
```

### Task 5.2: Criar `README.md`

**Files:**
- Create: `README.md`

- [ ] **Step 1: Criar `README.md`**

```markdown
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
```

- [ ] **Step 2: Verificar links internos existem ou serão criados nesta wave**

Run: `grep -oE "\]\(([a-zA-Z0-9_./-]+)\)" README.md`
Expected: todos os alvos (`docs/CONFIG.md`, `docs/INSTALL.md`, `docs/DETECTORS.md`, `docs/FALSE_POSITIVES.md`, `SECURITY.md`, `LICENSE`, `CONTRIBUTING.md`) existem ou estão agendados (CONFIG/INSTALL/FALSE_POSITIVES nas tasks 5.3–5.4; CONTRIBUTING na 5.5).

- [ ] **Step 3: Commit**

```bash
git add README.md
git commit -m "docs: add project README"
```

### Task 5.3: Criar `docs/INSTALL.md` e `docs/CONFIG.md`

**Files:**
- Create: `docs/INSTALL.md`
- Create: `docs/CONFIG.md`

- [ ] **Step 1: Criar `docs/INSTALL.md`**

```markdown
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
Deixe `observationMode = true` por 24–48h. Veja `docs/FALSE_POSITIVES.md`.
```

- [ ] **Step 2: Criar `docs/CONFIG.md`** (referência dos blocos)

```markdown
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
Cada detector tem `active` e thresholds próprios — ver `docs/DETECTORS.md`.
```

- [ ] **Step 3: Verificar**

Run: `ls docs/`
Expected: `CONFIG.md  DETECTORS.md  INSTALL.md` presentes (FALSE_POSITIVES vem na 5.4).

- [ ] **Step 4: Commit**

```bash
git add docs/INSTALL.md docs/CONFIG.md
git commit -m "docs: add install and config reference guides"
```

### Task 5.4: Criar `docs/FALSE_POSITIVES.md`

**Files:**
- Create: `docs/FALSE_POSITIVES.md`

- [ ] **Step 1: Criar o guia**

```markdown
# Guia Anti-Falso-Positivo

O objetivo nº1 deste projeto: **não punir jogador legítimo.** Siga este fluxo.

## 1. Comece em observação
`Config.General.observationMode = true`. Todos os detectores registram em
`anticheat_penalties` e disparam webhook `[OBSERVAÇÃO]`, mas **ninguém é punido**.

## 2. Mantenha detectores arriscados desligados
Speed, ResourceInject, Keys, FX, Resource-stop vêm `active = false`. Só ligue um
de cada vez, em observação. Veja a coluna "Risco FP" em `docs/DETECTORS.md`.

## 3. Leia os dados antes de punir
```sql
SELECT violation_type, COUNT(*) AS n
FROM anticheat_penalties
WHERE timestamp >= NOW() - INTERVAL 2 DAY
GROUP BY violation_type ORDER BY n DESC;
```
`violation_type` com volume alto e jogadores variados = provável falso positivo.
Ajuste o threshold correspondente (ex.: `Config.Teleport.maxDistancePerTick`).

## 4. Use as whitelists
- **Staff/roles:** `Config.Anticheat.whitelistAdmins` / `whitelistRoles`.
- **Recursos:** `Config.Compat` (auto) + `Config.KickOnResourceStop.whitelist`.

## 5. Limpe falsos positivos históricos
Use `CLEANUP_FALSOS_POSITIVOS.sql` como base (ajuste os `violation_type`).

## 6. Só então desligue a observação
`observationMode = false` quando os números estiverem estáveis. Reporte FPs
persistentes via template de issue **"Falso Positivo"**.
```

- [ ] **Step 2: Commit**

```bash
git add docs/FALSE_POSITIVES.md
git commit -m "docs: add false-positive calibration guide"
```

### Task 5.5: Criar `CONTRIBUTING.md`

**Files:**
- Create: `CONTRIBUTING.md`

- [ ] **Step 1: Criar `CONTRIBUTING.md`**

```markdown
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
```

- [ ] **Step 2: Commit**

```bash
git add CONTRIBUTING.md
git commit -m "docs: add contributing guide with detector checklist"
```

### Task 5.6: Atualizar `CLAUDE.md` (nota de segredos)

**Files:**
- Modify: `CLAUDE.md` (seção "Security note")

- [ ] **Step 1: Substituir a "Security note" pós-saneamento**

Trocar o parágrafo que diz que há token vivo em `config.lua` por:

```markdown
## Security note

Secrets (`botToken`, `guildId`, webhooks) are **placeholders** in `config.lua`
(`SEU_*`) and must be filled locally only — never committed. `server/bootcheck.lua`
warns at boot if `Config.Discord.active` is true while creds remain placeholders.
The legacy token that was once committed has been rotated/invalidated (see
`SECURITY.md`). When adding config, keep `config.example.lua` in sync.
```

- [ ] **Step 2: Commit**

```bash
git add CLAUDE.md
git commit -m "docs: update CLAUDE.md security note after secret sanitization"
```

---

# WAVE 6 — Qualidade & Tooling de Comunidade

**Objetivo da wave:** lint automatizado, templates de issue/PR, CI no push. Reduz fricção de contribuição e dá confiança de projeto sério.

### Task 6.1: Configurar luacheck

**Files:**
- Create: `.luacheckrc`

- [ ] **Step 1: Criar `.luacheckrc` com globais RedM/VORP**

```lua
std = 'lua54'
max_line_length = false
self = false

globals = {
    'Config', 'Utils', 'Bridge', 'Permissions', 'Penalties', 'Webhook',
    'Bans', 'Whitelist', 'Discord', 'BootCheck', 'Compat', 'Versioner',
    'VorpCore', 'VORPcore'
}

read_globals = {
    -- CFX / RedM natives mais usadas neste projeto
    'Citizen', 'PerformHttpRequest', 'GetPlayerName', 'GetPlayerIdentifiers',
    'GetPlayerPing', 'GetPlayers', 'DropPlayer', 'RegisterCommand',
    'RegisterNetEvent', 'AddEventHandler', 'TriggerEvent', 'TriggerClientEvent',
    'TriggerServerEvent', 'RegisterNUICallback', 'SendNUIMessage', 'SetNuiFocus',
    'GetCurrentResourceName', 'GetResourceMetadata', 'GetResourceState',
    'GetNumResources', 'GetResourceByFindIndex', 'IsPlayerAceAllowed',
    'GetConvar', 'GetGameTimer', 'SetTimeout', 'Wait', 'CancelEvent',
    'PlayerPedId', 'IsEntityDead', 'FreezeEntityPosition', 'GetEntityCoords',
    'exports', 'json', 'source'
}

-- Ignora "unused" em handlers cujos args são exigidos pela assinatura do evento
ignore = { '212', '213' }
```

- [ ] **Step 2: Rodar luacheck (instalar se necessário)**

Run: `luacheck . --no-color 2>&1 | tail -5`
Expected: 0 errors (warnings aceitáveis). Se `luacheck` não estiver instalado: `luarocks install luacheck` (ou via `pip`/binário). Corrigir erros reais que aparecerem.

- [ ] **Step 3: Commit**

```bash
git add .luacheckrc
git commit -m "chore: add luacheck config with RedM/VORP globals"
```

### Task 6.2: Templates de issue e PR

**Files:**
- Create: `.github/ISSUE_TEMPLATE/bug_report.yml`
- Create: `.github/ISSUE_TEMPLATE/false_positive.yml`
- Create: `.github/ISSUE_TEMPLATE/feature_request.yml`
- Create: `.github/PULL_REQUEST_TEMPLATE.md`

- [ ] **Step 1: Criar `false_positive.yml`** (o mais importante para o projeto)

```yaml
name: "🚨 Falso Positivo"
description: Um jogador legítimo foi flagrado/punido indevidamente
labels: ["false-positive"]
body:
  - type: input
    id: detector
    attributes:
      label: Detector / violation_type
      placeholder: "ex.: teleport, noclip, spam_click"
    validations: { required: true }
  - type: textarea
    id: context
    attributes:
      label: O que o jogador estava fazendo
      description: Ação legítima que disparou a detecção.
    validations: { required: true }
  - type: textarea
    id: config
    attributes:
      label: Config relevante
      description: Cole o bloco Config.<Detector> e thresholds usados.
      render: lua
  - type: input
    id: version
    attributes:
      label: Versão do anticheat
      placeholder: "2.1.0"
    validations: { required: true }
  - type: textarea
    id: resources
    attributes:
      label: Recursos relevantes
      description: VORP e outros scripts que podem interagir.
```

- [ ] **Step 2: Criar `bug_report.yml`**

```yaml
name: "🐛 Bug"
description: Erro, crash ou comportamento incorreto
labels: ["bug"]
body:
  - type: textarea
    id: what
    attributes: { label: Descrição do bug }
    validations: { required: true }
  - type: textarea
    id: repro
    attributes: { label: Passos para reproduzir }
    validations: { required: true }
  - type: textarea
    id: logs
    attributes: { label: Logs do console (txAdmin/server), render: shell }
  - type: input
    id: version
    attributes: { label: Versão }
    validations: { required: true }
```

- [ ] **Step 3: Criar `feature_request.yml`**

```yaml
name: "💡 Feature"
description: Sugestão de melhoria ou novo detector
labels: ["enhancement"]
body:
  - type: textarea
    id: problem
    attributes: { label: Problema que isso resolve }
    validations: { required: true }
  - type: textarea
    id: proposal
    attributes: { label: Proposta }
    validations: { required: true }
  - type: input
    id: fp_risk
    attributes: { label: "Risco de falso positivo (baixo/médio/alto)" }
```

- [ ] **Step 4: Criar `.github/PULL_REQUEST_TEMPLATE.md`**

```markdown
## O que muda
<!-- Resumo objetivo -->

## Tipo
- [ ] fix  - [ ] feat  - [ ] docs  - [ ] refactor  - [ ] chore

## Checklist
- [ ] Respeita `observationMode` (se toca em punição)
- [ ] Valida `source`/permissões (se handler de servidor)
- [ ] Registrado na ordem certa do `fxmanifest.lua` (se arquivo novo)
- [ ] `config.lua` e `config.example.lua` sincronizados (se mudou config)
- [ ] `docs/DETECTORS.md` atualizado (se novo detector)
- [ ] Entrada no `CHANGELOG.md`
- [ ] `luacheck .` passa
- [ ] Sem tokens/IDs reais

## Impacto em falso positivo
<!-- Por que isso não vai flagrar jogador legítimo? -->
```

- [ ] **Step 5: Verificar**

Run: `ls .github/ISSUE_TEMPLATE/ && ls .github/PULL_REQUEST_TEMPLATE.md`
Expected: 3 arquivos `.yml` + o template de PR.

- [ ] **Step 6: Commit**

```bash
git add .github/
git commit -m "chore: add issue and PR templates (incl. false-positive report)"
```

### Task 6.3: CI de lint no GitHub Actions

**Files:**
- Create: `.github/workflows/lint.yml`

- [ ] **Step 1: Criar workflow**

```yaml
name: Lint
on:
  push:
    branches: [ main ]
  pull_request:
jobs:
  luacheck:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Run luacheck
        uses: lunarmodules/luacheck@v1
        with:
          args: . --no-color
```

- [ ] **Step 2: Verificar sintaxe YAML**

Run: `python -c "import yaml,sys; yaml.safe_load(open('.github/workflows/lint.yml'))" && echo OK`
Expected: `OK`.

- [ ] **Step 3: Commit**

```bash
git add .github/workflows/lint.yml
git commit -m "ci: add luacheck workflow"
```

---

# WAVE 7 — Publicação

**Objetivo da wave:** repo público no GitHub, primeira release oficial, e base para a comunidade. Inclui um gate final de segurança antes de tornar público.

### Task 7.1: Gate de segurança final (pré-publicação)

**Files:**
- Inspect: repo inteiro + histórico git

- [ ] **Step 1: Re-varredura de segredos no working tree**

Run: `grep -rnE "Bot [A-Za-z0-9._-]{30,}|discord\.com/api/webhooks/[0-9]|[0-9]{17,19}" . --include=*.lua --include=*.js --include=*.sql | grep -v "SEU_" | grep -v node_modules`
Expected: **nenhuma saída**.

- [ ] **Step 2: Varredura no histórico git**

Run: `git log -p | grep -nE "MTQ2|GbfufD|139181759|150054320|146686391" | head`
Expected: se aparecerem os tokens antigos no histórico, o repositório precisa de **history rewrite** antes de publicar (ver Step 3). Como o token já foi rotacionado na Task 0.5, a exposição histórica é mitigada, mas ainda assim reescrever é recomendado.

- [ ] **Step 3 (condicional): Reescrever histórico se houver segredo em commits antigos**

⚠️ **Operação destrutiva e irreversível no histórico.** Só execute com backup e confirmação do mantenedor. Alternativa mais simples e segura: **publicar a partir de um histórico novo** (squash inicial):

```bash
# Cria um histórico limpo a partir do estado atual já saneado
git checkout --orphan public-main
git add -A
git commit -m "chore: initial public release of ImperiumAnticheat"
```

Decisão (mantenedor): `[ ]` squash órfão (recomendado, simples) **ou** `[ ]` `git filter-repo` para preservar histórico sem segredos. Marque a opção escolhida.

- [ ] **Step 4: Confirmar `.gitignore` cobre o config local**

Run: `git check-ignore config.local.lua .env`
Expected: ambos listados (ignorados).

### Task 7.2: Publicar repositório no GitHub

**Files:**
- N/A (operação remota — requer auth do mantenedor)

- [ ] **Step 1: Criar repo remoto público** (mantenedor autenticado no `gh`)

```bash
gh repo create imperium_anticheat --public --source=. --remote=origin \
  --description "Anticheat plug-and-play para RedM/VORP, focado em zero falso positivo"
```

> Se `gh` não estiver autenticado, o mantenedor deve rodar `! gh auth login` nesta sessão. Esta é uma ação externa que publica o código — confirmar antes de executar.

- [ ] **Step 2: Atualizar `repository` nos arquivos com o owner real**

Substituir `SEU_USUARIO` por `<owner>` em `config.lua`, `config.example.lua`, `fxmanifest.lua` e `CHANGELOG.md`/README links.

Run: `grep -rn "SEU_USUARIO" . --include=*.lua --include=*.md`
Expected após edição: nenhuma saída.

- [ ] **Step 3: Push**

```bash
git push -u origin HEAD:main
git commit -am "chore: set repository owner in metadata" 2>/dev/null; git push
```

Expected: branch `main` no GitHub com todos os arquivos, Actions de lint rodando verde.

### Task 7.3: Primeira release oficial

**Files:**
- N/A (tag + GitHub Release)

- [ ] **Step 1: Confirmar versão e changelog batem**

Run: `grep "version '" fxmanifest.lua && grep "## \[2.1.0\]" CHANGELOG.md`
Expected: `version '2.1.0'` e a entrada `## [2.1.0]` presentes.

- [ ] **Step 2: Criar tag e release**

```bash
git tag -a v2.1.0 -m "ImperiumAnticheat v2.1.0"
git push origin v2.1.0
gh release create v2.1.0 --title "v2.1.0" \
  --notes-file <(sed -n '/## \[2.1.0\]/,/## \[2.0.0\]/p' CHANGELOG.md)
```

Expected: release `v2.1.0` publicada com as notas do CHANGELOG.

- [ ] **Step 3: Verificar update checker em produção**

Run (servidor de teste com a release instalada): `restart imperium_anticheat`
Expected: console mostra `[ImperiumAnticheat] Atualizado (v2.1.0).` (confirma o `Versioner` da Wave 4 contra a release real).

### Task 7.4: Base de comunidade

**Files:**
- N/A (configuração do repo)

- [ ] **Step 1: Habilitar Discussions e tópicos**

```bash
gh repo edit --enable-discussions --enable-issues
gh repo edit --add-topic redm,rdr2,anticheat,vorp,fivem,lua
```

Expected: Discussions/Issues ativos; tópicos visíveis na página do repo (melhora descoberta).

- [ ] **Step 2: Adicionar seção de comunidade ao README**

Inserir no final do `README.md`:

```markdown
## 💬 Comunidade
- [Issues](../../issues) — bugs e falsos positivos.
- [Discussions](../../discussions) — dúvidas, ideias, showcase.
- Reportes de falso positivo têm prioridade: use o template dedicado.
```

- [ ] **Step 3: Commit final**

```bash
git add README.md
git commit -m "docs: add community section"
git push
```

Expected: repo público, documentado, com release v2.1.0 e canais de comunidade abertos. **Publicação concluída.**

---

## Self-Review (cobertura do plano vs. objetivos)

- ✅ **"Tirar tudo que seja chave e ID"** → Wave 0 (Tasks 0.1, 0.2) + gate final 7.1 + rotação 0.5.
- ✅ **"Plug-and-play / fácil configurar"** → bootcheck (1.4), fallback sem Discord (3.1), README/INSTALL (5.2–5.3), funciona sem config.
- ✅ **"Aceitar libs/deps do VORP, evitar FP"** → Wave 2 inteira (observation mode, compat auto-detect, resource-stop trust) + docs FALSE_POSITIVES/DETECTORS.
- ✅ **"Estruturar versões"** → Wave 4 (SemVer, CHANGELOG, manifest, update checker).
- ✅ **"Planejamento de atualizações futuras"** → CONTRIBUTING (checklist de detector), CI luacheck, templates, update checker, fluxo de release (7.3).
- ✅ **"Comunidade confiável"** → MIT, SECURITY, templates de issue (incl. falso positivo), Discussions (7.4).

**Type/símbolo consistency:** globais novos (`BootCheck`, `Compat`, `Versioner`) declarados nas tasks que os criam e listados no `.luacheckrc` (6.1). `Config.General`/`Config.Compat` referenciados depois de criados (1.1/1.2 antes de 2.1/2.2). `observationMode` usado com o mesmo nome em penalties (2.1), bootcheck (1.4) e docs.

**Dependência entre waves:** 0 → 1 → 2 são sequenciais (config existe antes de ser usado). 3–6 dependem de 0–2. 7 é o gate final e depende de todas. Recomendo executar em ordem.
```