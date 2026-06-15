-- ╔══════════════════════════════════════════════════╗
-- ║      PsyAntiCheat-REDM — Server Main (FIX)       ║
-- ╚══════════════════════════════════════════════════╝
-- FIX: ac:kick protegido contra abuse client-side
-- FIX: Validação de source

VorpCore = {}
TriggerEvent("getCore", function(core)
    VorpCore = core
end)

-- Rate limiter para prevenir spam de kicks
local kickCooldown = {}

RegisterNetEvent("ac:kick")
AddEventHandler("ac:kick", function(reason)
    local _source = source
    if not _source or _source <= 0 then return end

    -- Rate limit: 1 kick a cada 5 segundos por player
    local now = os.time()
    if kickCooldown[_source] and (now - kickCooldown[_source]) < 5 then
        return
    end
    kickCooldown[_source] = now

    -- Registra e expulsa
    Penalties.kick(_source, reason or "Violação detectada", "client_detection")
end)

-- Limpa cooldowns de jogadores que saíram
AddEventHandler('playerDropped', function(reason)
    local _source = source
    kickCooldown[tostring(_source)] = nil
end)