-- ╔══════════════════════════════════════════════════╗
-- ║    ImperiumAnticheat — Panel API (Server)        ║
-- ╚══════════════════════════════════════════════════╝

-- Comando para abrir o painel
RegisterCommand(Config.Panel.command or 'acpanel', function(source)
    local _source = source
    if not Permissions.HasAdminPanel(_source) then
        TriggerClientEvent('ac:panelDenied', _source)

        if Webhook then
            Webhook.Send('admin_actions', {
                acao = "Tentativa de acesso ao painel (NEGADO)",
                jogador = GetPlayerName(_source) or "?",
                steam = Utils.GetSteamID(_source) or "N/A"
            })
        end
        return
    end

    -- Coleta dados iniciais
    local identity = Bridge.GetIdentityBundle(_source)
    local permissions = Bridge.GetDiscordPermissionMap(_source)

    TriggerClientEvent('ac:openPanel', _source, {
        playerName = identity.fullName,
        permissions = permissions
    })

    if Webhook then
        Webhook.Send('admin_actions', {
            acao = "Painel aberto",
            jogador = identity.fullName,
            steam = identity.steamId or "N/A"
        })
    end
end, false)

-- Dashboard
RegisterNetEvent('ac:panel:getDashboard')
AddEventHandler('ac:panel:getDashboard', function()
    local _source = source
    if not Permissions.HasAdminPanel(_source) then return end

    Penalties.getStats(function(stats)
        Penalties.getStatsByType(function(byType)
            local onlinePlayers = {}
            for _, pid in ipairs(GetPlayers()) do
                local pName = GetPlayerName(pid) or "?"
                local pSteam = Utils.GetSteamID(tonumber(pid)) or "N/A"
                onlinePlayers[#onlinePlayers + 1] = {
                    id = pid,
                    name = pName,
                    steam = pSteam
                }
            end

            TriggerClientEvent('ac:panel:receiveDashboard', _source, {
                stats = stats,
                byType = byType,
                onlineCount = #onlinePlayers
            })
        end)
    end)
end)

-- Jogadores online
RegisterNetEvent('ac:panel:getPlayers')
AddEventHandler('ac:panel:getPlayers', function()
    local _source = source
    if not Permissions.HasAdminPanel(_source) then return end

    local players = {}
    for _, pid in ipairs(GetPlayers()) do
        local numPid = tonumber(pid)
        local pName = GetPlayerName(numPid) or "?"
        local pSteam = Utils.GetSteamID(numPid) or "N/A"
        local pDiscord = Utils.GetDiscordID(numPid)
        local pPing = GetPlayerPing(numPid)

        players[#players + 1] = {
            id = numPid,
            name = pName,
            steam = pSteam,
            discord = pDiscord,
            ping = pPing
        }
    end

    TriggerClientEvent('ac:panel:receivePlayers', _source, players)
end)

-- Penalidades
RegisterNetEvent('ac:panel:getPenalties')
AddEventHandler('ac:panel:getPenalties', function(page)
    local _source = source
    if not Permissions.CanViewPenalties(_source) then return end

    page = page or 1
    local perPage = 20
    local offset = (page - 1) * perPage

    Penalties.getAll(perPage, offset, function(rows)
        TriggerClientEvent('ac:panel:receivePenalties', _source, {
            rows = rows,
            page = page
        })
    end)
end)

-- Bans
RegisterNetEvent('ac:panel:getBans')
AddEventHandler('ac:panel:getBans', function()
    local _source = source
    if not Permissions.CanManageBans(_source) then return end

    Bans.GetAll(50, 0, function(rows)
        TriggerClientEvent('ac:panel:receiveBans', _source, rows)
    end)
end)

-- Whitelist
RegisterNetEvent('ac:panel:getWhitelist')
AddEventHandler('ac:panel:getWhitelist', function()
    local _source = source
    if not Permissions.CanManageWhitelist(_source) then return end

    Whitelist.GetAll(function(rows)
        TriggerClientEvent('ac:panel:receiveWhitelist', _source, rows)
    end)
end)

-- Kick jogador
RegisterNetEvent('ac:panel:kickPlayer')
AddEventHandler('ac:panel:kickPlayer', function(targetId, reason)
    local _source = source
    if not Permissions.CanManageBans(_source) then return end

    local adminName = GetPlayerName(_source) or "Admin"
    local targetName = GetPlayerName(targetId) or "?"
    reason = reason or "Kick administrativo"

    Penalties.kick(tonumber(targetId), reason, "admin_kick")

    TriggerClientEvent('ac:panel:notification', _source, "Jogador " .. targetName .. " expulso.", "success")

    if Webhook then
        Webhook.Send('admin_actions', {
            acao = "Kick via painel",
            admin = adminName,
            alvo = targetName,
            motivo = reason
        })
    end
end)

-- Ban jogador
RegisterNetEvent('ac:panel:banPlayer')
AddEventHandler('ac:panel:banPlayer', function(targetId, reason, duration)
    local _source = source
    if not Permissions.CanManageBans(_source) then return end

    local adminName = GetPlayerName(_source) or "Admin"
    reason = reason or "Ban administrativo"

    if duration and duration > 0 then
        Bans.TempBan(tonumber(targetId), reason, duration, adminName)
    else
        Bans.PermBan(tonumber(targetId), reason, adminName)
    end

    TriggerClientEvent('ac:panel:notification', _source, "Jogador banido com sucesso.", "success")
end)

-- Unban
RegisterNetEvent('ac:panel:unbanPlayer')
AddEventHandler('ac:panel:unbanPlayer', function(banId)
    local _source = source
    if not Permissions.CanManageBans(_source) then return end

    local adminName = GetPlayerName(_source) or "Admin"
    Bans.Unban(banId, adminName)

    TriggerClientEvent('ac:panel:notification', _source, "Ban revogado com sucesso.", "success")

    -- Recarrega lista
    Bans.GetAll(50, 0, function(rows)
        TriggerClientEvent('ac:panel:receiveBans', _source, rows)
    end)
end)

-- Add Whitelist
RegisterNetEvent('ac:panel:addWhitelist')
AddEventHandler('ac:panel:addWhitelist', function(identifier, moduleName)
    local _source = source
    if not Permissions.CanManageWhitelist(_source) then return end

    local adminName = GetPlayerName(_source) or "Admin"
    Whitelist.Add(identifier, moduleName, adminName)

    TriggerClientEvent('ac:panel:notification', _source, "Whitelist adicionada.", "success")

    Whitelist.GetAll(function(rows)
        TriggerClientEvent('ac:panel:receiveWhitelist', _source, rows)
    end)
end)

-- Remove Whitelist
RegisterNetEvent('ac:panel:removeWhitelist')
AddEventHandler('ac:panel:removeWhitelist', function(identifier, moduleName)
    local _source = source
    if not Permissions.CanManageWhitelist(_source) then return end

    Whitelist.Remove(identifier, moduleName)

    TriggerClientEvent('ac:panel:notification', _source, "Whitelist removida.", "success")

    Whitelist.GetAll(function(rows)
        TriggerClientEvent('ac:panel:receiveWhitelist', _source, rows)
    end)
end)
