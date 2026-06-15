-- ╔══════════════════════════════════════════════════╗
-- ║   ImperiumAnticheat — Resource Stop Validator    ║
-- ║   Server-side: rastreia stops legítimos (admin)  ║
-- ║   e só pune se o stop foi ilícito.               ║
-- ╚══════════════════════════════════════════════════╝

if Config.KickOnResourceStop.active then

    -- Registra resources parados legitimamente pelo server/admin
    -- Formato: { ["resourceName"] = timestamp }
    local legitimateStops = {}

    -- TTL: considera legítimo por 30 segundos após o stop
    local STOP_TTL = 30

    -- Quando o SERVER para um resource (admin, txAdmin, console, etc.)
    -- este evento dispara ANTES do onClientResourceStop nos clients
    AddEventHandler('onResourceStop', function(resourceName)
        -- Ignora se for o próprio anticheat
        if resourceName == GetCurrentResourceName() then return end

        -- Marca como stop legítimo
        legitimateStops[resourceName] = os.time()
        Utils.Log("Resource stop legítimo (server-side): " .. resourceName, "info")
    end)

    -- Limpa stops antigos periodicamente
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(30000) -- A cada 30 segundos
            local now = os.time()
            for name, timestamp in pairs(legitimateStops) do
                if (now - timestamp) > STOP_TTL then
                    legitimateStops[name] = nil
                end
            end
        end
    end)

    -- Quando um client reporta que um resource parou
    RegisterNetEvent("ac:resourceStopped")
    AddEventHandler("ac:resourceStopped", function(resourceName)
        local _source = source
        if not _source or _source <= 0 then return end

        -- Validação: o resource existe na lista de stops legítimos?
        local now = os.time()
        local stopTime = legitimateStops[resourceName]

        if stopTime and (now - stopTime) <= STOP_TTL then
            -- Stop foi legítimo (admin parou pelo server)
            -- NÃO pune o jogador
            return
        end

        -- Recurso de framework confiável (VORP/ox/auto-detectado) — não punir
        if Compat and Compat.IsTrusted(resourceName) then
            return
        end

        -- Se chegou aqui: resource parou no client MAS o server
        -- NÃO registrou esse stop → possível injeção/cheat
        local reason = (Config.KickOnResourceStop.lang.kickreason or "Parada de Resource Detectada")
            .. " (" .. tostring(resourceName) .. ")"

        Utils.Log(
            "Resource stop suspeito detectado para " .. (GetPlayerName(_source) or "?")
            .. ": " .. tostring(resourceName),
            "error"
        )

        Penalties.kick(_source, reason, "resource_stop")
    end)

end
