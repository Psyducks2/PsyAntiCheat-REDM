-- Whitelist para reduzir falsos positivos
local SpeedExceptions = {}
local InMotion = false

-- Contextos onde speed detection deve estar desativada
local SpeedExemptions = {
    -- Animações de missão
    ['mission'] = true,
    ['cutscene'] = true,
    ['dying'] = true,
    ['ragdoll'] = true,

    -- Ações legítimas
    ['in_horse'] = false, -- Cavalo em movimento (permitido)
    ['in_vehicle'] = false, -- Veículo (permitido)
    ['swimming'] = false,
}

-- Rastrear movimento para evitar false positive em teleporte/cutscene
local LastPos = nil
local LastPosTime = GetGameTimer()
local LargeMovements = 0

function IsPlayerInMissionOrCutscene()
    if GetFollowPedCamViewMode() == 4 then return true end -- Cutscene
    if IsPlayerFreeAimingAtEntity(PlayerId()) then return false end
    if IsPedInAnyVehicle(PlayerPedId()) then return false end
    if IsPedRagdoll(PlayerPedId()) then return true end
    if IsEntityDead(PlayerPedId()) then return true end

    return false
end

function IsLargeJump(lastPos, currentPos)
    if not lastPos then return false end

    local dist = #(currentPos - lastPos)
    -- Mais de 500m em 30 segundos = provável teleporte/cutscene, não hack
    return dist > 500
end

function ValidateSpeedCheck()
    local ped = PlayerPedId()
    local currentPos = GetEntityCoords(ped)
    local currentTime = GetGameTimer()

    -- Se está em cutscene/missão/ragdoll, não penalizar
    if IsPlayerInMissionOrCutscene() then
        LastPos = currentPos
        LastPosTime = currentTime
        return false -- Skip check
    end

    -- Se moveu muito longe muito rápido = teleporte/cutscene
    if IsLargeJump(LastPos, currentPos) then
        LastPos = currentPos
        LastPosTime = currentTime
        LargeMovements = LargeMovements + 1
        return false
    end

    LastPos = currentPos
    LastPosTime = currentTime

    return true -- Check válido
end

if Config.Speed and Config.Speed.active then
    Citizen.CreateThread(function()
        while true do
            Wait(30000)

            -- Validar antes de enviar
            if ValidateSpeedCheck() then
                TriggerServerEvent("ac:spdr")
            end
        end
    end)
end

-- ====================================
-- AFK: Permitir RP parado
-- ====================================
local AFKIgnoreStates = {
    'COMBAT', 'AIMING', 'TALKING', 'ANIMATION',
    'EMOTE', 'CUSTOMIZATION', 'SCRIPTED_TASK'
}

function IsPlayerInIgnoredAFKState()
    local ped = PlayerPedId()

    -- Em menus/painéis
    if IsPauseMenuActive() then return true end

    -- Em combate
    if IsPlayerFreeAimingAtEntity(PlayerId()) then return true end
    if IsPedShooting(ped) then return true end
    if IsPedMelee(ped) then return true end

    -- Em conversa/animação
    if IsEntityPlayingAnim(ped, "mp_sleep", "sleeping_loop") then return true end
    if IsEntityPlayingAnim(ped, "mp_emote_female", "smoking_loop") then return true end

    return false
end

-- Interceptar start do AFK check para adicionar validação
local OriginalStartAFKChecks = startAFKChecks

if Config.AFK and Config.AFK.active then
    function startAFKChecks()
        local kicktime = Config.AFK.kicktime
        local warntime = Config.AFK.warntime
        local player = {
            last = nil,
            current = nil,
            timer = 0,
            ignoredStates = 0
        }

        local function runCheck()
            while true do
                Wait(1000)

                local ped = PlayerPedId()
                if ped then
                    local isdead = IsEntityDead(ped)
                    if not isdead then
                        -- Não contar como AFK se está em estado ignorado
                        if IsPlayerInIgnoredAFKState() then
                            player.ignoredStates = player.ignoredStates + 1
                            -- Se esteve em estado ignorado por muito tempo, reset AFK
                            if player.ignoredStates > 60 then
                                player.timer = 0
                                player.ignoredStates = 0
                            end
                            goto continue
                        end

                        player.current = GetEntityCoords(ped, true)

                        -- Comparar posição com epsilon para evitar float errors
                        local posChange = #(player.current - (player.last or player.current))

                        if posChange < 0.5 or IsPedRagdoll(ped) then
                            if player.timer >= kicktime then
                                TriggerServerEvent("ac:kick", Config.AFK.lang.kickreason)
                                return
                            end
                            if player.timer >= warntime then
                                local timeleft = kicktime - player.timer
                                local printtime = getTimeString(timeleft)
                                VORPcore.NotifyCenter(Config.AFK.lang.kick .. printtime .. Config.AFK.lang.kick2, 1000)
                            end
                            player.timer = player.timer + 1
                        else
                            player.timer = 0
                            player.ignoredStates = 0
                        end

                        player.last = player.current
                    end
                end

                ::continue::
            end
        end

        RegisterNetEvent('bccac-updateafk')
        AddEventHandler('bccac-updateafk', function(state)
            runCheck()
        end)

        Citizen.CreateThread(function()
            TriggerServerEvent('bccac-rolecheck')
        end)

        RegisterNetEvent('bccac-rolecheck-r')
        AddEventHandler('bccac-rolecheck-r', function(response)
            if not response then
                runCheck()
            end
        end)
    end
end
