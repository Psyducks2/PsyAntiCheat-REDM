
local list

function retrieveResources()
    list = {}
    for i = 0, GetNumResources() - 1 do
        list[GetResourceByFindIndex(i)] = true
    end
end

if Config.ResourceInject.active then
    AddEventHandler("onResourceListRefresh", retrieveResources)

    RegisterNetEvent("ac:checkresources", function(cresources)
        local _source = source
        for i, cr in ipairs(cresources) do
            if not list[cr] then
                local reason = Config.ResourceInject.lang.reason or "Cheat Menu Detected"
                TriggerEvent('ac:registerPenalty', reason, "resource_injection")
                Discord.sendMessage(_source, Config.Discord.lang.kick .. reason)
                DropPlayer(_source, reason)
                break
            end
        end
    end)

    retrieveResources()
end