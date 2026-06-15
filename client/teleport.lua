-- ╔══════════════════════════════════════════════════╗
-- ║     ImperiumAnticheat — Anti-Teleport            ║
-- ╚══════════════════════════════════════════════════╝

if Config.Teleport.active then
    local lastPos = nil
    local tpInfractions = 0
    local justSpawned = true

    -- Ignora teleport nos primeiros segundos após spawn
    RegisterNetEvent('vorp:SelectedCharacter')
    AddEventHandler('vorp:SelectedCharacter', function()
        justSpawned = true
        Citizen.SetTimeout(10000, function()
            justSpawned = false
            lastPos = GetEntityCoords(PlayerPedId(), true)
        end)
    end)

    CreateThread(function()
        -- Aguarda spawn inicial
        Wait(15000)
        justSpawned = false

        while true do
            Wait(Config.Teleport.checkInterval or 2000)

            if justSpawned then goto continue end

            local ped = PlayerPedId()
            if not ped or not DoesEntityExist(ped) or IsEntityDead(ped) then
                goto continue
            end

            local currentPos = GetEntityCoords(ped, true)

            if lastPos then
                local dist = #(currentPos - lastPos)
                if dist > Config.Teleport.maxDistancePerTick then
                    tpInfractions = tpInfractions + 1
                    if tpInfractions >= Config.Teleport.tolerance then
                        TriggerServerEvent("ac:kick", Config.Teleport.lang.kickreason)
                        tpInfractions = 0
                    end
                else
                    -- Decay gradual
                    if tpInfractions > 0 then
                        tpInfractions = tpInfractions - 1
                    end
                end
            end

            lastPos = currentPos
            ::continue::
        end
    end)
end
