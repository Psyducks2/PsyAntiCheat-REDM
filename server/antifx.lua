-- ╔══════════════════════════════════════════════════╗
-- ║      ImperiumAnticheat — Anti FX Spam (FIX)      ║
-- ╚══════════════════════════════════════════════════╝
-- FIX: Config.fx → Config.FX (case mismatch)
-- FIX: Usa Penalties.kick em vez de DropPlayer direto

if Config.FX.active then
    local fxCounts = {}

    AddEventHandler('ptFxEvent', function(sender, eventName, eventData)
        local eventDataString = (type(eventData) == "table") and Utils.TableToString(eventData) or tostring(eventData)

        if not Utils.TableContains(Config.FX.fxWhitelist, eventName) then
            fxCounts[sender] = (fxCounts[sender] or 0) + 1

            if fxCounts[sender] > Config.FX.limit then
                CancelEvent()
                local reason = string.format(Config.FX.lang.kickreason, tostring(sender), tostring(eventName))
                Penalties.kick(sender, reason, "fx_spam")
            end
        end
    end)

    -- Limpa contadores periodicamente
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(60000)
            fxCounts = {}
        end
    end)
end