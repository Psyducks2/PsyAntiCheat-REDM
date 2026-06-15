-- ╔══════════════════════════════════════════════════╗
-- ║   PsyAntiCheat-REDM — Resource Stop Detection    ║
-- ║   CORREÇÃO: Valida server-side se o stop foi     ║
-- ║   legítimo (admin/console) antes de punir.       ║
-- ╚══════════════════════════════════════════════════╝

if Config.KickOnResourceStop.active then
    local whitelist = {}
    for _, name in ipairs(Config.KickOnResourceStop.whitelist or {}) do
        whitelist[name] = true
    end

    -- Quando um resource para no client, reporta ao server para validação
    AddEventHandler("onClientResourceStop", function(resourceName)
        if whitelist[resourceName] then return end
        if resourceName == GetCurrentResourceName() then return end

        -- NÃO kicka direto — pede ao server para validar
        TriggerServerEvent("ac:resourceStopped", resourceName)
    end)

    -- Se o próprio anticheat for parado, aí sim reporta direto
    AddEventHandler('onResourceStop', function(resourceName)
        if GetCurrentResourceName() ~= resourceName then return end
        TriggerServerEvent("ac:kick", Config.KickOnResourceStop.lang.kickreason)
    end)
end