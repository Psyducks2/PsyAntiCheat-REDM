-- ╔══════════════════════════════════════════════════╗
-- ║   PsyAntiCheat-REDM — Compat / Auto-Detecção      ║
-- ╚══════════════════════════════════════════════════╝
-- Detecta recursos iniciados e os isenta de detectores propensos a FP.
-- Alimenta Config.KickOnResourceStop.whitelist em runtime.

Compat = {}

Compat.trustedResources = {}

local function isPrefixed(name)
    for _, prefix in ipairs(Config.Compat.knownPrefixes or {}) do
        if name:sub(1, #prefix) == prefix then
            return true
        end
    end
    return false
end

local function trust(name)
    if Compat.trustedResources[name] then return end
    Compat.trustedResources[name] = true
    -- Isenta de "resource stop kick"
    if Config.KickOnResourceStop and Config.KickOnResourceStop.whitelist then
        if not Utils.TableContains(Config.KickOnResourceStop.whitelist, name) then
            Config.KickOnResourceStop.whitelist[#Config.KickOnResourceStop.whitelist + 1] = name
        end
    end
end

function Compat.Scan()
    if not Config.Compat or not Config.Compat.autoDetect then return end

    -- Semente: recursos conhecidos explicitamente
    for _, name in ipairs(Config.Compat.knownResources or {}) do
        trust(name)
    end

    -- Varre todos os recursos iniciados e confia nos que casam prefixo conhecido
    local total = GetNumResources()
    for i = 0, total - 1 do
        local name = GetResourceByFindIndex(i)
        if name and isPrefixed(name) then
            trust(name)
        end
    end

    local count = 0
    for _ in pairs(Compat.trustedResources) do count = count + 1 end
    Utils.Log("Compat: " .. count .. " recurso(s) confiável(is) detectado(s).", "info")
end

function Compat.IsTrusted(resourceName)
    return Compat.trustedResources[resourceName] == true
end

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    SetTimeout(2500, Compat.Scan)
end)

-- Reavalia quando um novo recurso sobe após o boot
AddEventHandler('onResourceStart', function(res)
    if res == GetCurrentResourceName() then return end
    if Config.Compat and Config.Compat.autoDetect and isPrefixed(res) then
        trust(res)
    end
end)
