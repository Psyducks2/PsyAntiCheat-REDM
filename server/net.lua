-- ╔══════════════════════════════════════════════════╗
-- ║   PsyAntiCheat-REDM — Heartbeat / Net Check      ║
-- ║   FIX: Chave consistente (tostring), tolerância  ║
-- ╚══════════════════════════════════════════════════╝

if Config.Net.active then
    local players = {}

    AddEventHandler('playerDropped', function(reason)
        local _source = source
        players[tostring(_source)] = nil
    end)

    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(Config.Net.checkinrate or 5000)

            for _, v in ipairs(GetPlayers()) do
                local key = tostring(v)

                if GetPlayerPed(v) ~= 0 then
                    if not players[key] then
                        -- Primeira vez: registra com callback nil (ainda não checou)
                        players[key] = {
                            name = GetPlayerName(v),
                            id = v,
                            callback = nil,
                            misses = 0 -- Contagem de heartbeats perdidos
                        }
                    end

                    if players[key].callback == false then
                        -- Não respondeu ao heartbeat anterior
                        players[key].misses = (players[key].misses or 0) + 1

                        if players[key].misses >= (Config.Net.allowedoffenses or 2) then
                            -- Atingiu o limite de misses → kick
                            local reason = Config.Net.lang.kickreason or "Erro de rede"
                            Penalties.kick(tonumber(v), reason, "network_disconnect")
                        end
                    else
                        -- Respondeu — reseta contagem de misses
                        players[key].misses = 0
                    end

                    -- Envia novo heartbeat
                    players[key].callback = false
                    TriggerClientEvent('heartbeat:Client', tonumber(v))
                end
            end
        end
    end)

    RegisterNetEvent('heartbeat:Server')
    AddEventHandler('heartbeat:Server', function()
        local _source = source
        local key = tostring(_source)

        if players[key] then
            players[key].callback = true
        end
        -- Sem print — "No user on hearbeat" era spam desnecessário
    end)
end
