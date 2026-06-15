-- ╔══════════════════════════════════════════════════╗
-- ║   PsyAntiCheat-REDM — Penalties System (FIX)     ║
-- ╚══════════════════════════════════════════════════╝
-- FIX: Eventos protegidos (server-only, não mais públicos)
-- FIX: Padronizado oxmysql
-- NOVO: Campos severity, action_taken, metadata

Penalties = {}

-- Retorna true se estamos em modo observação (não punir, apenas registrar)
local function isObservation()
    return Config.General and Config.General.observationMode == true
end

local function createTable()
    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS `anticheat_penalties` (
            `id` INT(20) NOT NULL AUTO_INCREMENT,
            `identifier` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
            `discord_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
            `player_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
            `reason` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
            `violation_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
            `severity` ENUM('low', 'medium', 'high', 'critical') DEFAULT 'medium',
            `action_taken` ENUM('warn', 'freeze', 'kick', 'tempban', 'permban') DEFAULT 'kick',
            `metadata` TEXT DEFAULT NULL,
            `timestamp` datetime DEFAULT CURRENT_TIMESTAMP,
            `server_id` INT(5) DEFAULT 1,
            PRIMARY KEY (`id`),
            INDEX `idx_identifier` (`identifier`),
            INDEX `idx_timestamp` (`timestamp`),
            INDEX `idx_violation_type` (`violation_type`),
            INDEX `idx_severity` (`severity`)
        ) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;
    ]])
end

local function registerPenalty(source, reason, violationType, severity, actionTaken, metadata)
    local steamid = Utils.GetSteamID(source)
    if not steamid then
        return false
    end

    -- CHECK: Se jogador está na whitelist de AC, não registra penalidade
    if Permissions.IsACWhitelisted(source) then
        Utils.Log("Whitelist AC: " .. (GetPlayerName(source) or "?") .. " isento de penalidade: " .. reason, "info")
        return false
    end

    local playerName = GetPlayerName(source) or "Desconhecido"
    local discordId = Utils.GetDiscordID(source)

    exports.oxmysql:insert('INSERT INTO anticheat_penalties (identifier, discord_id, player_name, reason, violation_type, severity, action_taken, metadata, server_id) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)', {
        steamid,
        discordId,
        playerName,
        reason,
        violationType or "unknown",
        severity or "medium",
        actionTaken or "kick",
        metadata and json.encode(metadata) or nil,
        1
    }, function(id)
        if id then
            Utils.Log("Penalidade registrada: " .. playerName .. " - " .. reason .. " [" .. (violationType or "unknown") .. "]", "warn")
        end
    end)

    return true
end

local function getPenaltyHistory(source, callback)
    local steamid = Utils.GetSteamID(source)
    if not steamid then
        callback({})
        return
    end

    exports.oxmysql:fetch('SELECT * FROM anticheat_penalties WHERE identifier = ? ORDER BY timestamp DESC LIMIT 50', {steamid}, function(result)
        callback(result or {})
    end)
end

local function getPenaltyCount(source, callback)
    local steamid = Utils.GetSteamID(source)
    if not steamid then
        callback(0)
        return
    end

    exports.oxmysql:fetch('SELECT COUNT(*) as count FROM anticheat_penalties WHERE identifier = ?', {steamid}, function(result)
        local count = (result and result[1] and result[1].count) or 0
        callback(count)
    end)
end

local function hasPenalties(source, callback)
    getPenaltyCount(source, function(count)
        callback(count > 0)
    end)
end

-- Determinar ação baseada no nível de punição
local function determineAction(penaltyCount)
    if not Config.PunishmentLevels or not Config.PunishmentLevels.enabled then
        return "kick", nil
    end

    local action = "warn"
    local duration = nil

    for _, level in ipairs(Config.PunishmentLevels.escalation) do
        if penaltyCount >= level.threshold then
            action = level.action
            duration = level.duration
        end
    end

    return action, duration
end

Citizen.CreateThread(function()
    createTable()
end)

-- ╔══════════════════════════════════════════════════╗
-- ║    EVENTOS INTERNOS (server-only, protegidos)    ║
-- ╚══════════════════════════════════════════════════╝

-- Evento interno — só pode ser chamado server-side
AddEventHandler('ac:registerPenalty', function(reason, violationType)
    -- source aqui é do contexto do evento original que triggerou
    local _source = source
    if _source and _source > 0 then
        registerPenalty(_source, reason, violationType)
    end
end)

-- ╔══════════════════════════════════════════════════╗
-- ║              API PÚBLICA (exports)               ║
-- ╚══════════════════════════════════════════════════╝

function Penalties.kick(src, reason, violationType, severity)
    -- CHECK: Se whitelist, não kicka
    if Permissions.IsACWhitelisted(src) then
        Utils.Log("Whitelist AC: " .. (GetPlayerName(src) or "?") .. " isento de kick: " .. reason, "info")
        return
    end

    registerPenalty(src, reason, violationType, severity or "high", "kick")

    -- Notifica Discord
    if Webhook then
        Webhook.Send('kicks', {
            source = src,
            player_name = GetPlayerName(src) or "Desconhecido",
            identifier = Utils.GetSteamID(src) or "N/A",
            reason = reason,
            violation_type = violationType or "unknown"
        })
    end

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

    local kickMsg = (Config.Discord.lang.kick or "Expulso por: ") .. reason
    DropPlayer(src, kickMsg)
end

function Penalties.warn(src, reason, violationType)
    -- CHECK: Se whitelist, não avisa
    if Permissions.IsACWhitelisted(src) then
        Utils.Log("Whitelist AC: " .. (GetPlayerName(src) or "?") .. " isento de aviso: " .. reason, "info")
        return
    end

    registerPenalty(src, reason, violationType, "low", "warn")
    Utils.Log("Aviso para " .. (GetPlayerName(src) or "?") .. ": " .. reason, "warn")
end

function Penalties.freeze(src, reason, violationType, duration)
    -- CHECK: Se whitelist, não congela
    if Permissions.IsACWhitelisted(src) then
        Utils.Log("Whitelist AC: " .. (GetPlayerName(src) or "?") .. " isento de freeze: " .. reason, "info")
        return
    end

    registerPenalty(src, reason, violationType, "medium", "freeze")

    if isObservation() then
        Utils.Log("[OBSERVAÇÃO] freeze suprimido para " ..
            (GetPlayerName(src) or "?") .. " — motivo: " .. tostring(reason), "warn")
        return
    end

    TriggerClientEvent('ac:freezePlayer', src, duration or 30)
    Utils.Log("Freeze: " .. (GetPlayerName(src) or "?") .. " por " .. (duration or 30) .. "s - " .. reason, "warn")
end

--- Executa punição baseada no histórico do jogador
function Penalties.punish(src, reason, violationType)
    -- CHECK: Se whitelist, skip punição
    if Permissions.IsACWhitelisted(src) then
        Utils.Log("Whitelist AC: " .. (GetPlayerName(src) or "?") .. " isento de punição: " .. reason, "info")
        return
    end

    getPenaltyCount(src, function(count)
        if isObservation() then
            Penalties.warn(src, reason, violationType) -- warn nunca pune, só registra
            return
        end

        local action, duration = determineAction(count + 1) -- +1 pois vamos registrar agora

        if action == "warn" then
            Penalties.warn(src, reason, violationType)
        elseif action == "freeze" then
            Penalties.freeze(src, reason, violationType, duration)
        elseif action == "kick" then
            Penalties.kick(src, reason, violationType, "high")
        elseif action == "tempban" then
            registerPenalty(src, reason, violationType, "critical", "tempban")
            if Bans then
                Bans.TempBan(src, reason, duration or 86400, "SYSTEM")
            else
                -- Fallback sem módulo Bans: derruba sem re-registrar (já registrado acima)
                DropPlayer(src, (Config.Discord.lang.kick or "Expulso por: ") .. reason)
            end
        elseif action == "permban" then
            registerPenalty(src, reason, violationType, "critical", "permban")
            if Bans then
                Bans.PermBan(src, reason, "SYSTEM")
            else
                DropPlayer(src, (Config.Discord.lang.kick or "Expulso por: ") .. reason)
            end
        end
    end)
end

function Penalties.getHistory(source, callback)
    getPenaltyHistory(source, callback)
end

function Penalties.hasPenalties(source, callback)
    hasPenalties(source, callback)
end

function Penalties.getCount(source, callback)
    getPenaltyCount(source, callback)
end

-- Busca todas as penalidades (para o painel)
function Penalties.getAll(limit, offset, callback)
    limit = limit or 50
    offset = offset or 0
    exports.oxmysql:fetch('SELECT * FROM anticheat_penalties ORDER BY timestamp DESC LIMIT ? OFFSET ?', {limit, offset}, function(result)
        callback(result or {})
    end)
end

-- Busca stats para dashboard
function Penalties.getStats(callback)
    exports.oxmysql:fetch([[
        SELECT 
            COUNT(*) as total,
            SUM(CASE WHEN DATE(timestamp) = CURDATE() THEN 1 ELSE 0 END) as today,
            SUM(CASE WHEN timestamp >= DATE_SUB(NOW(), INTERVAL 7 DAY) THEN 1 ELSE 0 END) as week,
            SUM(CASE WHEN timestamp >= DATE_SUB(NOW(), INTERVAL 30 DAY) THEN 1 ELSE 0 END) as month
        FROM anticheat_penalties
    ]], {}, function(result)
        callback(result and result[1] or {total = 0, today = 0, week = 0, month = 0})
    end)
end

-- Busca stats por tipo de violação
function Penalties.getStatsByType(callback)
    exports.oxmysql:fetch([[
        SELECT violation_type, COUNT(*) as count 
        FROM anticheat_penalties 
        WHERE timestamp >= DATE_SUB(NOW(), INTERVAL 30 DAY)
        GROUP BY violation_type 
        ORDER BY count DESC
    ]], {}, function(result)
        callback(result or {})
    end)
end

exports('kickWithPenalty', function(source, reason, violationType)
    Penalties.kick(source, reason, violationType)
end)

exports('penaltyHistory', function(source, callback)
    Penalties.getHistory(source, callback)
end)

exports('hasPenalties', function(source, callback)
    Penalties.hasPenalties(source, callback)
end)

exports('punish', function(source, reason, violationType)
    Penalties.punish(source, reason, violationType)
end)
