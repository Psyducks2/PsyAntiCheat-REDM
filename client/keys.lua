-- Keys Detection (FIX: Wait(0) → Wait(checkInterval))
if Config.Keys.active then
    Citizen.CreateThread(function()
        while true do
            Wait(Config.Keys.checkInterval or 300)
            local blacklistedKeys = Config.Keys.list
            for i = 1, #blacklistedKeys do
                local keyCombo = blacklistedKeys[i][1]
                local keyStr = blacklistedKeys[i][2]
                local detected = false

                if #keyCombo == 1 then
                    detected = IsDisabledControlJustReleased(0, keyCombo[1])
                elseif #keyCombo == 2 then
                    detected = IsDisabledControlPressed(0, keyCombo[1]) and IsDisabledControlPressed(0, keyCombo[2])
                elseif #keyCombo == 3 then
                    detected = IsDisabledControlPressed(0, keyCombo[1]) and IsDisabledControlPressed(0, keyCombo[2]) and IsDisabledControlPressed(0, keyCombo[3])
                elseif #keyCombo == 4 then
                    detected = IsDisabledControlPressed(0, keyCombo[1]) and IsDisabledControlPressed(0, keyCombo[2]) and IsDisabledControlPressed(0, keyCombo[3]) and IsDisabledControlPressed(0, keyCombo[4])
                end

                if detected then
                    TriggerServerEvent("ac:kick", Config.Keys.lang.kickreason .. ': ' .. keyStr)
                    Wait(20000)
                    break
                end
            end
        end
    end)
end
