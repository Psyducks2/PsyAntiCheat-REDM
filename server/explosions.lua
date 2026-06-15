-- ╔══════════════════════════════════════════════════╗
-- ║   PsyAntiCheat-REDM — Anti-Explosion Spam        ║
-- ╚══════════════════════════════════════════════════╝

if Config.ExplosionSpam.active then
    local explosionCounts = {}

    AddEventHandler('explosionEvent', function(sender, ev)
        explosionCounts[sender] = (explosionCounts[sender] or 0) + 1

        if explosionCounts[sender] > (Config.ExplosionSpam.maxPerMinute or 3) then
            CancelEvent()
            local reason = Config.ExplosionSpam.lang.kickreason
            Penalties.kick(sender, reason, "explosion_spam")
        end
    end)

    -- Reseta contadores a cada minuto
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(60000)
            explosionCounts = {}
        end
    end)
end
