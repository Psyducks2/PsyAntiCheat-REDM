-- ╔══════════════════════════════════════════════════╗
-- ║        PsyAntiCheat-REDM — Shared Utils          ║
-- ╚══════════════════════════════════════════════════╝

Utils = {}

--- Retorna o Steam identifier do jogador
---@param src number server ID do jogador
---@return string|false steamId ou false se não encontrado
function Utils.GetSteamID(src)
    local identifiers = GetPlayerIdentifiers(src)
    if not identifiers then return false end
    for i = 1, #identifiers do
        if identifiers[i]:sub(1, 6) == "steam:" then
            return identifiers[i]
        end
    end
    return false
end

--- Retorna o Discord identifier do jogador
---@param src number server ID do jogador
---@return string|nil discordId (sem prefixo "discord:")
function Utils.GetDiscordID(src)
    local identifiers = GetPlayerIdentifiers(src)
    if not identifiers then return nil end
    for i = 1, #identifiers do
        if identifiers[i]:sub(1, 8) == "discord:" then
            return identifiers[i]:sub(9)
        end
    end
    return nil
end

--- Retorna o License identifier do jogador
---@param src number server ID do jogador
---@return string|nil
function Utils.GetLicense(src)
    local identifiers = GetPlayerIdentifiers(src)
    if not identifiers then return nil end
    for i = 1, #identifiers do
        if identifiers[i]:sub(1, 8) == "license:" then
            return identifiers[i]
        end
    end
    return nil
end

--- Verifica se um valor existe em uma table
---@param tbl table
---@param value any
---@return boolean
function Utils.TableContains(tbl, value)
    for _, v in ipairs(tbl) do
        if v == value then
            return true
        end
    end
    return false
end

--- Converte tabela para string (debug)
---@param tbl table
---@return string
function Utils.TableToString(tbl)
    if type(tbl) ~= "table" then
        return tostring(tbl)
    end
    local result = "{"
    for k, v in pairs(tbl) do
        if type(v) == "table" then
            v = Utils.TableToString(v)
        else
            v = tostring(v)
        end
        result = result .. string.format("[%s]=%s, ", tostring(k), v)
    end
    if result ~= "{" then
        result = result:sub(1, -3)
    end
    return result .. "}"
end

--- Formata tempo em string legível
---@param seconds number
---@return string
function Utils.FormatTime(seconds)
    if seconds < 60 then
        return seconds .. "s"
    elseif seconds < 3600 then
        local m = math.floor(seconds / 60)
        local s = seconds % 60
        return m .. "m " .. s .. "s"
    else
        local h = math.floor(seconds / 3600)
        local m = math.floor((seconds % 3600) / 60)
        local s = seconds % 60
        return h .. "h " .. m .. "m " .. s .. "s"
    end
end

--- Print com prefixo [AntiCheat]
---@param msg string
---@param level? string 'info'|'warn'|'error'|'success'
function Utils.Log(msg, level)
    local colors = {
        info    = "^7",
        warn    = "^3",
        error   = "^1",
        success = "^2"
    }
    local color = colors[level or "info"] or "^7"
    print(color .. "[PsyAntiCheat-REDM]^7 " .. msg)
end
