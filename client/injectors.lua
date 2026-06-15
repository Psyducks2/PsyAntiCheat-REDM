-- Injectors client (FIX: checkInterval configurável)
if Config.ResourceInject.active then
    RegisterNetEvent(GetCurrentResourceName().. ".verify")
    AddEventHandler(GetCurrentResourceName().. ".verify", function()
        TriggerServerEvent("ac:kick", Config.ResourceInject.lang.engine)
    end)

    CreateThread(function()
        while true do
            Wait(Config.ResourceInject.checkInterval or 10000)
            local resources = {}
            for i = 0, GetNumResources() - 1 do
                resources[i+1] = GetResourceByFindIndex(i)
            end
            TriggerServerEvent("ac:checkresources", resources)
        end
    end)
end
