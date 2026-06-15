-- Anti Spawn Object (FIX: Wait(1) → Wait(checkInterval), timeout no controle)
if Config.Objects.active then
    local function DeleteObjects(object)
        if DoesEntityExist(object) then
            NetworkRequestControlOfEntity(object)
            local t = 50
            while not NetworkHasControlOfEntity(object) and t > 0 do
                Wait(10); t = t - 1
            end
            if NetworkHasControlOfEntity(object) then
                DetachEntity(object, 0, false)
                SetEntityCollision(object, false, false)
                SetEntityAlpha(object, 0.0, true)
                SetEntityAsMissionEntity(object, true, true)
                SetEntityAsNoLongerNeeded(object)
                DeleteEntity(object)
            end
        end
    end

    CreateThread(function()
        while true do
            Wait(Config.Objects.checkInterval or 5000)
            local handle, object = FindFirstObject()
            local finished = false
            repeat
                if Config.Objects.blacklist[GetEntityModel(object)] then
                    DeleteObjects(object)
                end
                finished, object = FindNextObject(handle)
            until not finished
            EndFindObject(handle)
        end
    end)
end
