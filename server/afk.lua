-- ╔══════════════════════════════════════════════════╗
-- ║     PsyAntiCheat-REDM — AFK Server (FIX)         ║
-- ╚══════════════════════════════════════════════════╝
-- FIX: Migrado de ghmattimysql → oxmysql

if Config.AFK.active then
    local Core = nil
    Citizen.CreateThread(function()
        while Core == nil do
            TriggerEvent("getCore", function(obj) Core = obj end)
            if not Core then
                pcall(function()
                    Core = exports.vorp_core:GetCore()
                end)
            end
            if not Core then Wait(1000) end
        end
    end)
    local function createTable()
        exports.oxmysql:execute([[
            CREATE TABLE IF NOT EXISTS `bccacwl` (
                `id` INT(20) NOT NULL AUTO_INCREMENT,
                `identifier` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
                `charidentifier` INT(30) NOT NULL DEFAULT '0',
                `afk` TINYINT(2) NOT NULL DEFAULT '0',
                PRIMARY KEY (`id`),
                INDEX `identifier` (`identifier`)
            ) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;
        ]])
    end

    Citizen.CreateThread(function()
        createTable()
    end)

    RegisterCommand("ac-addAFKWL", function(source, args, rawCommand)
        local _source = source
        local _target = args[1]

        if _target == nil or _target == '' then
            TriggerClientEvent("vorp:TipBottom", _source, Config.AFK.lang.whitelist.id, 5000)
            return
        end

        local Character = Core.getUser(_source).getUsedCharacter
        local group = Character.group

        if group == 'admin' then
            local steamid = Utils.GetSteamID(_target)
            local User = Core.getUser(_target)
            local charId = User.getUsedCharacter.charIdentifier

            exports.oxmysql:execute("INSERT INTO bccacwl (identifier, charidentifier, afk) VALUES (?, ?, ?)", {steamid, charId, 1}, function(result)
                if result then
                    TriggerClientEvent("vorp:TipBottom", _source, Config.AFK.lang.whitelist.wladded, 5000)
                    TriggerClientEvent("bccac-updateafk", _target, false)
                else
                    TriggerClientEvent("vorp:TipBottom", _source, Config.AFK.lang.whitelist.err, 5000)
                end
            end)
        end
    end)

    RegisterCommand("ac-removeAFKWL", function(source, args, rawCommand)
        local _source = source
        local _target = args[1]

        if _target == nil or _target == '' then
            TriggerClientEvent("vorp:TipBottom", _source, Config.AFK.lang.whitelist.id, 5000)
            return
        end

        local Character = Core.getUser(_source).getUsedCharacter
        local group = Character.group

        if group == 'admin' then
            local steamid = Utils.GetSteamID(_target)
            local User = Core.getUser(_target)
            local charId = User.getUsedCharacter.charIdentifier

            exports.oxmysql:execute("UPDATE bccacwl SET afk = 0 WHERE identifier = ? AND charidentifier = ?", {steamid, charId}, function(result)
                if result then
                    TriggerClientEvent("vorp:TipBottom", _source, Config.AFK.lang.whitelist.wlremoved, 5000)
                    TriggerClientEvent("bccac-updateafk", _target, true)
                else
                    TriggerClientEvent("vorp:TipBottom", _source, Config.AFK.lang.whitelist.err, 5000)
                end
            end)
        end
    end)

    RegisterServerEvent('bccac-rolecheck')
    AddEventHandler('bccac-rolecheck', function()
        local _source = source
        local steamid = Utils.GetSteamID(_source)
        local User = Core.getUser(_source)
        local charId = User.getUsedCharacter.charIdentifier

        exports.oxmysql:fetch("SELECT * FROM bccacwl WHERE identifier = ? AND charidentifier = ?", {steamid, charId}, function(result)
            local pass = false
            if result and result[1] and result[1].afk ~= nil then
                pass = result[1].afk == 1
            end

            TriggerClientEvent("bccac-rolecheck-r", _source, pass)
        end)
    end)
end