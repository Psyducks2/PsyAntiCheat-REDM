-- ╔══════════════════════════════════════════════════╗
-- ║   ImperiumAnticheat — Entry Check Client         ║
-- ╚══════════════════════════════════════════════════╝
-- A verificação visual agora é feita na tela de deferrals (server-side)
-- Este arquivo apenas dispara o evento de carregamento pós-personagem

if Config.EntryCheck and Config.EntryCheck.active then
    RegisterNetEvent('vorp:SelectedCharacter')
    AddEventHandler('vorp:SelectedCharacter', function(charid)
        -- Notifica o server que o jogador carregou (para alertar admins)
        TriggerServerEvent('ac:playerLoaded')
    end)
end
