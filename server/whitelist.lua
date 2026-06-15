-- ╔══════════════════════════════════════════════════╗
-- ║    PsyAntiCheat-REDM — Whitelist System           ║
-- ╚══════════════════════════════════════════════════╝

Whitelist = {}

local function createTable()
    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS `anticheat_whitelist` (
            `id` INT AUTO_INCREMENT PRIMARY KEY,
            `identifier` VARCHAR(50) NOT NULL,
            `module` VARCHAR(50) NOT NULL,
            `added_by` VARCHAR(100) DEFAULT 'SYSTEM',
            `added_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
            `expires_at` DATETIME DEFAULT NULL,
            UNIQUE KEY `uk_identifier_module` (`identifier`, `module`),
            INDEX `idx_identifier` (`identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])
end

Citizen.CreateThread(function()
    createTable()
end)

-- Cache local
local whitelistCache = {}

function Whitelist.IsWhitelisted(src, moduleName)
    local steamid = Utils.GetSteamID(src)
    if not steamid then return false end

    local key = steamid .. ":" .. moduleName
    local cached = whitelistCache[key]
    if cached and cached.expiresAt > os.time() then
        return cached.value
    end

    -- Busca síncrona (com wait)
    local done = false
    local result = false

    exports.oxmysql:fetch([[
        SELECT id FROM anticheat_whitelist 
        WHERE identifier = ? AND (module = ? OR module = 'all')
        AND (expires_at IS NULL OR expires_at > NOW())
        LIMIT 1
    ]], {steamid, moduleName}, function(rows)
        result = rows and #rows > 0
        done = true
    end)

    local deadline = GetGameTimer() + 3000
    while not done and GetGameTimer() < deadline do
        Wait(10)
    end

    whitelistCache[key] = {
        value = result,
        expiresAt = os.time() + 60 -- Cache 60s
    }

    return result
end

function Whitelist.Add(identifier, moduleName, addedBy, durationSeconds)
    local expiresClause = durationSeconds 
        and string.format("DATE_ADD(NOW(), INTERVAL %d SECOND)", durationSeconds)
        or "NULL"

    exports.oxmysql:execute(
        "INSERT INTO anticheat_whitelist (identifier, module, added_by, expires_at) VALUES (?, ?, ?, " .. expiresClause .. ") ON DUPLICATE KEY UPDATE added_by = ?, expires_at = " .. expiresClause,
        {identifier, moduleName, addedBy or "ADMIN", addedBy or "ADMIN"}
    )

    -- Limpa cache
    whitelistCache[identifier .. ":" .. moduleName] = nil
    Utils.Log("Whitelist: " .. identifier .. " adicionado ao módulo " .. moduleName, "success")
end

function Whitelist.Remove(identifier, moduleName)
    exports.oxmysql:execute(
        "DELETE FROM anticheat_whitelist WHERE identifier = ? AND module = ?",
        {identifier, moduleName}
    )
    whitelistCache[identifier .. ":" .. moduleName] = nil
    Utils.Log("Whitelist: " .. identifier .. " removido do módulo " .. moduleName, "warn")
end

function Whitelist.GetAll(callback)
    exports.oxmysql:fetch([[
        SELECT * FROM anticheat_whitelist 
        WHERE expires_at IS NULL OR expires_at > NOW()
        ORDER BY added_at DESC
    ]], {}, function(result)
        callback(result or {})
    end)
end
