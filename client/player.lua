-- ╔══════════════════════════════════════════════════╗
-- ║   PsyAntiCheat-REDM — Player Status (FIX)        ║
-- ╚══════════════════════════════════════════════════╝
-- FIX: Wait(1) → Wait(Config.PlayerStatus.checkInterval)

if Config.PlayerStatus.active then
    CreateThread(function()
        while true do
            Wait(Config.PlayerStatus.checkInterval or 3000)
            local ped = PlayerPedId()
            if ped and DoesEntityExist(ped) and not IsEntityDead(ped) then
                local health = GetEntityHealth(ped)
                if health > Config.PlayerStatus.health then
                    TriggerServerEvent("ac:kick", Config.PlayerStatus.lang.kickreason)
                end
            end
        end
    end)
end
