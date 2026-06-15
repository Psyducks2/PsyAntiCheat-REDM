-- ╔══════════════════════════════════════════════════╗
-- ║     ImperiumAnticheat — Anti-Noclip              ║
-- ╚══════════════════════════════════════════════════╝

if Config.Noclip.active then
    local noclipInfractions = 0

    CreateThread(function()
        -- Aguarda spawn
        Wait(20000)

        while true do
            Wait(Config.Noclip.checkInterval or 3000)

            local ped = PlayerPedId()
            if not ped or not DoesEntityExist(ped) or IsEntityDead(ped) then
                goto continue
            end

            local coords = GetEntityCoords(ped, true)
            local _, groundZ = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z, true)

            -- Verifica se está abaixo do chão
            if groundZ and coords.z < (groundZ + Config.Noclip.undergroundThreshold) then
                noclipInfractions = noclipInfractions + 1
                if noclipInfractions >= Config.Noclip.tolerance then
                    TriggerServerEvent("ac:kick", Config.Noclip.lang.kickreason)
                    noclipInfractions = 0
                end
            else
                if noclipInfractions > 0 then
                    noclipInfractions = noclipInfractions - 1
                end
            end

            ::continue::
        end
    end)
end
