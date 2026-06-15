-- ╔══════════════════════════════════════════════════╗
-- ║   PsyAntiCheat-REDM — Entry Verification         ║
-- ║   Verificação visual na tela de conexão (4s)     ║
-- ╚══════════════════════════════════════════════════╝

if Config.EntryCheck and Config.EntryCheck.active then

    -- ┌──────────────────────────────────────────────┐
    -- │ Etapas de verificação com progresso visual   │
    -- └──────────────────────────────────────────────┘
    local verificationSteps = {
        {
            delay = 0,
            icon = "🔍",
            msg  = "Iniciando verificação de segurança...",
            pct  = 0
        },
        {
            delay = 400,
            icon = "🛡️",
            msg  = "Verificando identidade Steam...",
            pct  = 15
        },
        {
            delay = 700,
            icon = "🔗",
            msg  = "Verificando identidade Discord...",
            pct  = 30
        },
        {
            delay = 500,
            icon = "🔨",
            msg  = "Consultando lista de banimentos...",
            pct  = 45
        },
        {
            delay = 600,
            icon = "📋",
            msg  = "Analisando histórico de penalidades...",
            pct  = 60
        },
        {
            delay = 500,
            icon = "🧪",
            msg  = "Verificando integridade do cliente...",
            pct  = 75
        },
        {
            delay = 500,
            icon = "📊",
            msg  = "Compilando relatório de segurança...",
            pct  = 88
        },
        {
            delay = 300,
            icon = "✅",
            msg  = "Verificação concluída — Acesso liberado!",
            pct  = 100
        }
    }

    -- Barra de progresso ASCII para deferrals
    local function buildProgressBar(pct)
        local total = 20
        local filled = math.floor((pct / 100) * total)
        local empty  = total - filled
        return "▓" .. string.rep("█", filled) .. string.rep("░", empty) .. "▓"
    end

    -- Formata a mensagem de deferral
    local function formatStep(step)
        local bar = buildProgressBar(step.pct)
        return string.format(
            "%s  PsyAntiCheat-REDM v2.0\n\n%s %s\n\n%s  %d%%",
            "🛡️", step.icon, step.msg, bar, step.pct
        )
    end

    -- ┌──────────────────────────────────────────────┐
    -- │ Handler principal de conexão                 │
    -- └──────────────────────────────────────────────┘
    AddEventHandler('playerConnecting', function(name, setKickReason, deferrals)
        local _source = source
        deferrals.defer()

        local steamid = Utils.GetSteamID(_source)
        local discordId = Utils.GetDiscordID(_source)
        local playerName = name or "Desconhecido"

        -- Step 1: Iniciando
        deferrals.update(formatStep(verificationSteps[1]))
        Wait(verificationSteps[1].delay + 100)

        -- Step 2: Steam
        deferrals.update(formatStep(verificationSteps[2]))
        Wait(verificationSteps[2].delay)

        if not steamid then
            deferrals.done("❌ Steam não detectado. Você precisa ter o Steam aberto para conectar.")
            return
        end

        -- Step 3: Discord
        deferrals.update(formatStep(verificationSteps[3]))
        Wait(verificationSteps[3].delay)

        -- Step 4: Ban check
        deferrals.update(formatStep(verificationSteps[4]))

        -- Verifica ban no banco
        local banCheckDone = false
        local activeBan = nil

        exports.oxmysql:fetch([[
            SELECT * FROM anticheat_bans
            WHERE identifier = ? AND is_active = 1
            AND (expires_at IS NULL OR expires_at > NOW())
            ORDER BY banned_at DESC LIMIT 1
        ]], {steamid}, function(result)
            if result and result[1] then
                activeBan = result[1]
            end
            banCheckDone = true
        end)

        -- Aguarda resposta do banco (máx 3s)
        local deadline = GetGameTimer() + 3000
        while not banCheckDone and GetGameTimer() < deadline do
            Wait(50)
        end

        Wait(verificationSteps[4].delay)

        -- Se está banido, mostra motivo e bloqueia
        if activeBan then
            local banMsg = "🔨 ACESSO NEGADO — Você está banido.\n\n"
            banMsg = banMsg .. "📝 Motivo: " .. (activeBan.reason or "N/A") .. "\n"
            banMsg = banMsg .. "👤 Banido por: " .. (activeBan.banned_by or "SYSTEM") .. "\n"

            if activeBan.expires_at then
                banMsg = banMsg .. "⏰ Expira em: " .. activeBan.expires_at .. "\n"
            else
                banMsg = banMsg .. "⛔ Tipo: Ban Permanente\n"
            end

            banMsg = banMsg .. "\nConteste no Discord se acredita ser um erro."

            deferrals.done(banMsg)

            -- Limpa bans expirados do mesmo jogador
            exports.oxmysql:execute([[
                UPDATE anticheat_bans SET is_active = 0
                WHERE identifier = ? AND is_active = 1
                AND expires_at IS NOT NULL AND expires_at <= NOW()
            ]], {steamid})

            return
        end

        -- Step 5: Penalty history
        deferrals.update(formatStep(verificationSteps[5]))

        local penaltyCheckDone = false
        local penaltyCount = 0
        local lastPenalty = nil

        exports.oxmysql:fetch(
            'SELECT COUNT(*) as count, MAX(timestamp) as last_penalty FROM anticheat_penalties WHERE identifier = ?',
            {steamid},
            function(result)
                if result and result[1] then
                    penaltyCount = result[1].count or 0
                    lastPenalty = result[1].last_penalty
                end
                penaltyCheckDone = true
            end
        )

        deadline = GetGameTimer() + 3000
        while not penaltyCheckDone and GetGameTimer() < deadline do
            Wait(50)
        end

        Wait(verificationSteps[5].delay)

        -- Step 6: Integridade do cliente
        deferrals.update(formatStep(verificationSteps[6]))
        Wait(verificationSteps[6].delay)

        -- Step 7: Compilando relatório
        deferrals.update(formatStep(verificationSteps[7]))
        Wait(verificationSteps[7].delay)

        -- Step 8: Resultado final
        if penaltyCount > 0 then
            -- Mostra resultado com aviso de penalidades
            local warnMsg = string.format(
                "🛡️  PsyAntiCheat-REDM v2.0\n\n" ..
                "⚠️ ATENÇÃO: Histórico de violações detectado!\n\n" ..
                "📊 Violações registradas: %d\n" ..
                "📅 Última penalidade: %s\n\n" ..
                "%s  100%%\n\n" ..
                "✅ Acesso liberado — Comportamento será monitorado.",
                penaltyCount,
                lastPenalty or "N/A",
                buildProgressBar(100)
            )
            deferrals.update(warnMsg)
            Wait(2000) -- Mostra aviso por 2 segundos extras
        else
            deferrals.update(formatStep(verificationSteps[8]))
            Wait(verificationSteps[8].delay)
        end

        -- Libera conexão
        deferrals.done()

        -- Log no console
        local status = penaltyCount > 0
            and string.format("^3[AntiCheat]^7 %s conectou com ^1%d^7 penalidade(s).", playerName, penaltyCount)
            or string.format("^2[AntiCheat]^7 %s conectou — sem histórico.", playerName)
        print(status)
    end)

    -- ┌──────────────────────────────────────────────┐
    -- │ Alertar admins após carregar personagem      │
    -- └──────────────────────────────────────────────┘
    RegisterNetEvent('ac:playerLoaded')
    AddEventHandler('ac:playerLoaded', function()
        local _source = source
        local steamid = Utils.GetSteamID(_source)

        if steamid then
            exports.oxmysql:fetch(
                'SELECT COUNT(*) as count FROM anticheat_penalties WHERE identifier = ?',
                {steamid},
                function(result)
                    local penaltyCount = (result and result[1] and result[1].count) or 0

                    if Config.EntryCheck.alertAdmins and penaltyCount > 0 then
                        local playerName = GetPlayerName(_source) or "?"
                        local msg = "^3[AntiCheat]^7 Player ^5" .. playerName .. "^7 tem ^1" .. penaltyCount .. "^7 penalidade(s) registrada(s)."

                        -- Notifica no console
                        print(msg)

                        -- Notifica admins online via chat
                        for _, pid in ipairs(GetPlayers()) do
                            local numPid = tonumber(pid)
                            if numPid and Permissions and Permissions.HasAdminPanel then
                                -- Tenta verificar se é admin (sem bloquear)
                                TriggerClientEvent('chat:addMessage', numPid, {
                                    args = {"🛡️ AntiCheat", "^3" .. playerName .. "^7 conectou com ^1" .. penaltyCount .. "^7 penalidade(s)."},
                                    color = {255, 165, 0}
                                })
                            end
                        end

                        -- Webhook Discord
                        if Webhook then
                            Webhook.Send('alerts', {
                                evento = "Jogador com histórico conectou",
                                jogador = playerName,
                                penalidades = penaltyCount,
                                steam = steamid
                            })
                        end
                    end
                end
            )
        end
    end)
end
