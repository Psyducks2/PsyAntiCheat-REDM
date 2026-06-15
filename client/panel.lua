-- ╔══════════════════════════════════════════════════╗
-- ║     PsyAntiCheat-REDM — Panel Controller (NUI)   ║
-- ╚══════════════════════════════════════════════════╝

local panelOpen = false

-- ══════════════════════════════════════════════════
-- REGRA 5 (NUI): onResourceStop — libera o foco/cursor se o resource
-- for parado/reiniciado com o painel aberto. Sem isto, o mouse fica
-- preso na tela até reiniciar o RedM inteiro.
-- ══════════════════════════════════════════════════
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    SetNuiFocus(false, false)
end)

RegisterNetEvent('ac:openPanel')
AddEventHandler('ac:openPanel', function(data)
    panelOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open',
        data = data
    })
end)

RegisterNetEvent('ac:panelDenied')
AddEventHandler('ac:panelDenied', function()
    VORPcore.NotifyCenter(Config.Panel.lang.noPermission, 5000)
end)

RegisterNetEvent('ac:freezePlayer')
AddEventHandler('ac:freezePlayer', function(duration)
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, true)
    VORPcore.NotifyCenter("~r~Você foi congelado por " .. duration .. "s", duration * 1000)
    Citizen.SetTimeout(duration * 1000, function()
        FreezeEntityPosition(ped, false)
    end)
end)

-- NUI Callbacks
RegisterNUICallback('closePanel', function(data, cb)
    panelOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
    cb('ok')
end)

RegisterNUICallback('getDashboard', function(data, cb)
    TriggerServerEvent('ac:panel:getDashboard')
    cb('ok')
end)

RegisterNUICallback('getPlayers', function(data, cb)
    TriggerServerEvent('ac:panel:getPlayers')
    cb('ok')
end)

RegisterNUICallback('getPenalties', function(data, cb)
    TriggerServerEvent('ac:panel:getPenalties', data.page or 1)
    cb('ok')
end)

RegisterNUICallback('getBans', function(data, cb)
    TriggerServerEvent('ac:panel:getBans')
    cb('ok')
end)

RegisterNUICallback('getWhitelist', function(data, cb)
    TriggerServerEvent('ac:panel:getWhitelist')
    cb('ok')
end)

RegisterNUICallback('kickPlayer', function(data, cb)
    TriggerServerEvent('ac:panel:kickPlayer', data.targetId, data.reason)
    cb('ok')
end)

RegisterNUICallback('banPlayer', function(data, cb)
    TriggerServerEvent('ac:panel:banPlayer', data.targetId, data.reason, data.duration)
    cb('ok')
end)

RegisterNUICallback('unbanPlayer', function(data, cb)
    TriggerServerEvent('ac:panel:unbanPlayer', data.banId)
    cb('ok')
end)

RegisterNUICallback('addWhitelist', function(data, cb)
    TriggerServerEvent('ac:panel:addWhitelist', data.identifier, data.module)
    cb('ok')
end)

RegisterNUICallback('removeWhitelist', function(data, cb)
    TriggerServerEvent('ac:panel:removeWhitelist', data.identifier, data.module)
    cb('ok')
end)

-- Recebe dados do server para enviar ao NUI
RegisterNetEvent('ac:panel:receiveDashboard')
AddEventHandler('ac:panel:receiveDashboard', function(data)
    SendNUIMessage({ action = 'updateDashboard', data = data })
end)

RegisterNetEvent('ac:panel:receivePlayers')
AddEventHandler('ac:panel:receivePlayers', function(data)
    SendNUIMessage({ action = 'updatePlayers', data = data })
end)

RegisterNetEvent('ac:panel:receivePenalties')
AddEventHandler('ac:panel:receivePenalties', function(data)
    SendNUIMessage({ action = 'updatePenalties', data = data })
end)

RegisterNetEvent('ac:panel:receiveBans')
AddEventHandler('ac:panel:receiveBans', function(data)
    SendNUIMessage({ action = 'updateBans', data = data })
end)

RegisterNetEvent('ac:panel:receiveWhitelist')
AddEventHandler('ac:panel:receiveWhitelist', function(data)
    SendNUIMessage({ action = 'updateWhitelist', data = data })
end)

RegisterNetEvent('ac:panel:notification')
AddEventHandler('ac:panel:notification', function(msg, msgType)
    SendNUIMessage({ action = 'notification', message = msg, type = msgType or 'info' })
end)

-- ESC para fechar
Citizen.CreateThread(function()
    while true do
        if panelOpen then
            Wait(50)
            DisableControlAction(0, 200, true) -- ESC
            if IsDisabledControlJustReleased(0, 200) then
                panelOpen = false
                SetNuiFocus(false, false)
                SendNUIMessage({ action = 'close' })
            end
        else
            Wait(500)
        end
    end
end)
