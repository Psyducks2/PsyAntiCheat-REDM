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
    if Config.General and Config.General.observationMode then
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
