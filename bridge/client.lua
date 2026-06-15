-- ╔══════════════════════════════════════════════════╗
-- ║     ImperiumAnticheat — Bridge Client            ║
-- ╚══════════════════════════════════════════════════╝

Bridge = Bridge or {}

function Bridge.GetPlayerPed()
    return PlayerPedId()
end

function Bridge.IsPlayerDead()
    local ped = PlayerPedId()
    return ped and IsEntityDead(ped)
end
