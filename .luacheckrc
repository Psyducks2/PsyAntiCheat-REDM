std = 'lua54'
max_line_length = false
self = false

globals = {
    'Config', 'Utils', 'Bridge', 'Permissions', 'Penalties', 'Webhook',
    'Bans', 'Whitelist', 'Discord', 'BootCheck', 'Compat', 'Versioner',
    'VorpCore', 'VORPcore'
}

read_globals = {
    -- CFX / RedM natives mais usadas neste projeto
    'Citizen', 'PerformHttpRequest', 'GetPlayerName', 'GetPlayerIdentifiers',
    'GetPlayerPing', 'GetPlayers', 'DropPlayer', 'RegisterCommand',
    'RegisterNetEvent', 'AddEventHandler', 'TriggerEvent', 'TriggerClientEvent',
    'TriggerServerEvent', 'RegisterNUICallback', 'SendNUIMessage', 'SetNuiFocus',
    'GetCurrentResourceName', 'GetResourceMetadata', 'GetResourceState',
    'GetNumResources', 'GetResourceByFindIndex', 'IsPlayerAceAllowed',
    'GetConvar', 'GetGameTimer', 'SetTimeout', 'Wait', 'CancelEvent',
    'PlayerPedId', 'IsEntityDead', 'FreezeEntityPosition', 'GetEntityCoords',
    'exports', 'json', 'source'
}

-- Ignora "unused" em handlers cujos args são exigidos pela assinatura do evento
ignore = { '212', '213' }
