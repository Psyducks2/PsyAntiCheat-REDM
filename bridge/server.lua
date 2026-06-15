-- ╔══════════════════════════════════════════════════╗
-- ║    PsyAntiCheat-REDM — Bridge Server (Discord)   ║
-- ╚══════════════════════════════════════════════════╝
-- Baseado no padrão ImperiumBandos

Bridge = Bridge or {}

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
local discordCache = {}

function Bridge.GetCharacter(source)
    if not Core then return nil end
    local ok, user = pcall(function() return Core.getUser(source) end)
    if not ok or not user then return nil end
    if type(user.getUsedCharacter) == 'function' then
        return user.getUsedCharacter()
    end
    return user.getUsedCharacter
end

function Bridge.GetCharacterId(source)
    local ch = Bridge.GetCharacter(source)
    return ch and ch.charIdentifier or nil
end

function Bridge.GetCharacterFullName(source)
    local ch = Bridge.GetCharacter(source)
    if not ch then return 'Desconhecido' end
    return string.format('%s %s', ch.firstname or '', ch.lastname or '')
end

function Bridge.IsStaff(source)
    if Config.Framework.useAceFallback then
        return IsPlayerAceAllowed(source, Config.Framework.staffAce)
    end
    return false
end

local function getPermissionMapByRoles(roleIds)
    local map = {}
    for _, roleId in ipairs(roleIds) do
        local permissions = Config.Discord.roles[roleId]
        if permissions then
            for _, perm in ipairs(permissions) do
                map[perm] = true
            end
        end
    end
    return map
end

local function buildDiscordMemberUrl(userDiscordId)
    return ('https://discord.com/api/guilds/%s/members/%s'):format(Config.Discord.guildId, userDiscordId)
end

function Bridge.GetDiscordPermissionMap(source)
    if not Config.Discord.active then return {} end
    local gid, tok = Config.Discord.guildId, Config.Discord.botToken
    local function bad(v) return not v or v == '' or tostring(v):find('^SEU_') ~= nil end
    if bad(gid) or bad(tok) then return {} end

    local userDiscordId = Utils.GetDiscordID(source)
    if not userDiscordId then return {} end

    local now = os.time()
    local cached = discordCache[userDiscordId]
    if cached and cached.expiresAt > now then
        return cached.map
    end

    local done = false
    local roles = {}

    PerformHttpRequest(buildDiscordMemberUrl(userDiscordId), function(status, body)
        if status == 200 then
            local decoded = json.decode(body or '{}')
            roles = decoded and decoded.roles or {}
        end
        done = true
    end, 'GET', '', {
        ['Content-Type'] = 'application/json',
        ['Authorization'] = 'Bot ' .. Config.Discord.botToken
    })

    local deadline = GetGameTimer() + 5000
    while not done and GetGameTimer() < deadline do
        Wait(10)
    end

    local permMap = getPermissionMapByRoles(roles)
    discordCache[userDiscordId] = {
        map = permMap,
        expiresAt = now + Config.Discord.cacheTtlSeconds
    }
    return permMap
end

function Bridge.HasDiscordPermission(source, permissionKey)
    local map = Bridge.GetDiscordPermissionMap(source)
    return map[permissionKey] == true
end

function Bridge.GetDiscordId(source)
    return Utils.GetDiscordID(source)
end

function Bridge.GetSteamId(source)
    return Utils.GetSteamID(source)
end

function Bridge.GetIdentityBundle(source)
    return {
        source = source,
        charId = Bridge.GetCharacterId(source),
        steamId = Bridge.GetSteamId(source),
        discordId = Bridge.GetDiscordId(source),
        fullName = Bridge.GetCharacterFullName(source)
    }
end
