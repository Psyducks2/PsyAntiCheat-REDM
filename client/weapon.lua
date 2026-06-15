-- ╔══════════════════════════════════════════════════╗
-- ║    PsyAntiCheat-REDM — Weapon Check (FIX)        ║
-- ╚══════════════════════════════════════════════════╝
-- FIX: Wait(1) → Wait(Config.Weapons.checkInterval)

if Config.Weapons.active then
    CreateThread(function()
        while true do
            Wait(Config.Weapons.checkInterval or 5000)
            local ped = PlayerPedId()
            if ped and DoesEntityExist(ped) then
                for k, v in pairs(Config.Weapons.blacklistlist) do
                    Citizen.InvokeNative(0x4899CB088EDF59B8, ped, k, true, 0xF77DE93D)
                end
            end
        end
    end)
end

if Config.InfiniteAmmo.active then
    CreateThread(function()
        while true do
            Wait(Config.InfiniteAmmo.checkInterval or 5000)
            local ped = PlayerPedId()
            if ped and DoesEntityExist(ped) then
                Citizen.InvokeNative(0xFBAA1E06B6BCA741, ped, false)
            end
        end
    end)
end
