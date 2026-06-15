-- ╔══════════════════════════════════════════════════╗
-- ║    PsyAntiCheat-REDM — Permissions System        ║
-- ╚══════════════════════════════════════════════════╝

Permissions = {}

function Permissions.CheckDiscord(source, permissionKey)
    if Bridge.HasDiscordPermission(source, Config.DiscordPermissions.adminPanel) then
        return true
    end
    if Bridge.HasDiscordPermission(source, permissionKey) then
        return true
    end
    if Bridge.IsStaff(source) then
        return true
    end
    return false
end

-- Verifica se jogador tem group.admin no server.cfg
function Permissions.IsAdmin(source)
    return IsPlayerAceAllowed(source, 'command')
end

function Permissions.HasAdminPanel(source)
    return Permissions.CheckDiscord(source, Config.DiscordPermissions.adminPanel)
end

function Permissions.CanViewPenalties(source)
    return Permissions.CheckDiscord(source, Config.DiscordPermissions.viewPenalties)
end

function Permissions.CanManageBans(source)
    return Permissions.CheckDiscord(source, Config.DiscordPermissions.manageBans)
end

function Permissions.CanManageWhitelist(source)
    return Permissions.CheckDiscord(source, Config.DiscordPermissions.manageWhitelist)
end

function Permissions.CanClearPenalties(source)
    return Permissions.CheckDiscord(source, Config.DiscordPermissions.clearPenalties)
end

-- Check se jogador está na whitelist de AC (isento de penalidades)
function Permissions.IsACWhitelisted(source)
    -- Se whitelistAdmins ativado, verifica group.admin
    if Config.Anticheat and Config.Anticheat.whitelistAdmins then
        if Permissions.IsAdmin(source) then
            return true
        end
    end

    -- Verifica Discord roles
    if not Config.Anticheat or not Config.Anticheat.whitelistRoles then
        return false
    end

    local userDiscordId = Utils.GetDiscordID(source)
    if not userDiscordId then return false end

    -- Busca roles do Discord do jogador
    local done = false
    local userRoles = {}

    local url = ('https://discord.com/api/guilds/%s/members/%s'):format(Config.Discord.guildId, userDiscordId)

    PerformHttpRequest(url, function(status, body)
        if status == 200 then
            local decoded = json.decode(body or '{}')
            userRoles = decoded and decoded.roles or {}
        end
        done = true
    end, 'GET', '', {
        ['Content-Type'] = 'application/json',
        ['Authorization'] = 'Bot ' .. Config.Discord.botToken
    })

    local deadline = GetGameTimer() + 3000
    while not done and GetGameTimer() < deadline do
        Wait(10)
    end

    -- Verifica se tem algum role da whitelist
    for _, whitelistRoleId in ipairs(Config.Anticheat.whitelistRoles) do
        for _, userRoleId in ipairs(userRoles) do
            if userRoleId == whitelistRoleId then
                return true
            end
        end
    end

    return false
end
