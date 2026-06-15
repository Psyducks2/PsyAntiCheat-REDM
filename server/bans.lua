-- ╔══════════════════════════════════════════════════╗
-- ║     ImperiumAnticheat — Ban System               ║
-- ╚══════════════════════════════════════════════════╝

Bans = {}

local function createTable()
    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS `anticheat_bans` (
            `id` INT AUTO_INCREMENT PRIMARY KEY,
            `identifier` VARCHAR(50) NOT NULL,
            `discord_id` VARCHAR(50) DEFAULT NULL,
            `player_name` VARCHAR(100) NOT NULL,
            `reason` VARCHAR(255) NOT NULL,
            `banned_by` VARCHAR(100) DEFAULT 'SYSTEM',
            `banned_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
            `expires_at` DATETIME DEFAULT NULL,
            `is_active` TINYINT(1) DEFAULT 1,
            `unbanned_by` VARCHAR(100) DEFAULT NULL,
            `unbanned_at` DATETIME DEFAULT NULL,
            INDEX `idx_identifier` (`identifier`),
            INDEX `idx_active` (`is_active`),
            INDEX `idx_expires` (`expires_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
end

Citizen.CreateThread(function()
    createTable()
end)

-- Ban check agora é feito no entry-check.lua (verificação visual unificada)

function Bans.TempBan(src, reason, durationSeconds, bannedBy)
    local steamid = Utils.GetSteamID(src)
    if not steamid then return false end

    local playerName = GetPlayerName(src) or "Desconhecido"
    local discordId = Utils.GetDiscordID(src)

    exports.oxmysql:execute([[
        INSERT INTO anticheat_bans (identifier, discord_id, player_name, reason, banned_by, expires_at)
        VALUES (?, ?, ?, ?, ?, DATE_ADD(NOW(), INTERVAL ? SECOND))
    ]], {steamid, discordId, playerName, reason, bannedBy or "SYSTEM", durationSeconds})

    local hours = math.floor(durationSeconds / 3600)
    Utils.Log("TEMPBAN: " .. playerName .. " por " .. hours .. "h - " .. reason, "error")

    if Webhook then
        Webhook.Send('bans', {
            tipo = "Temporário (" .. hours .. "h)",
            jogador = playerName,
            motivo = reason,
            banido_por = bannedBy or "SYSTEM"
        })
    end

    DropPlayer(src, "🔨 Banido temporariamente: " .. reason .. " (" .. hours .. "h)")
    return true
end

function Bans.PermBan(src, reason, bannedBy)
    local steamid = Utils.GetSteamID(src)
    if not steamid then return false end

    local playerName = GetPlayerName(src) or "Desconhecido"
    local discordId = Utils.GetDiscordID(src)

    exports.oxmysql:execute([[
        INSERT INTO anticheat_bans (identifier, discord_id, player_name, reason, banned_by, expires_at)
        VALUES (?, ?, ?, ?, ?, NULL)
    ]], {steamid, discordId, playerName, reason, bannedBy or "SYSTEM"})

    Utils.Log("PERMBAN: " .. playerName .. " - " .. reason, "error")

    if Webhook then
        Webhook.Send('bans', {
            tipo = "Permanente",
            jogador = playerName,
            motivo = reason,
            banido_por = bannedBy or "SYSTEM"
        })
    end

    DropPlayer(src, "⛔ Banido permanentemente: " .. reason)
    return true
end

function Bans.Unban(banId, unbannedBy)
    exports.oxmysql:execute([[
        UPDATE anticheat_bans SET is_active = 0, unbanned_by = ?, unbanned_at = NOW()
        WHERE id = ? AND is_active = 1
    ]], {unbannedBy or "ADMIN", banId})
    Utils.Log("UNBAN: ban #" .. banId .. " revogado por " .. (unbannedBy or "ADMIN"), "success")
end

function Bans.GetActive(callback)
    exports.oxmysql:fetch([[
        SELECT * FROM anticheat_bans 
        WHERE is_active = 1 AND (expires_at IS NULL OR expires_at > NOW())
        ORDER BY banned_at DESC
    ]], {}, function(result)
        callback(result or {})
    end)
end

function Bans.GetAll(limit, offset, callback)
    limit = limit or 50
    offset = offset or 0
    exports.oxmysql:fetch('SELECT * FROM anticheat_bans ORDER BY banned_at DESC LIMIT ? OFFSET ?', {limit, offset}, function(result)
        callback(result or {})
    end)
end

exports('tempban', function(src, reason, duration, by)
    Bans.TempBan(src, reason, duration, by)
end)

exports('permban', function(src, reason, by)
    Bans.PermBan(src, reason, by)
end)

exports('unban', function(banId, by)
    Bans.Unban(banId, by)
end)
