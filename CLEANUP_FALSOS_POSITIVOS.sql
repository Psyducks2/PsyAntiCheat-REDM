-- ╔══════════════════════════════════════════════════════════════╗
-- ║   Limpeza de Falsos Positivos do ImperiumAnticheat           ║
-- ║   Executar apenas após reconfiguração de sensibilidades      ║
-- ╚══════════════════════════════════════════════════════════════╝

-- OPÇÃO 1: Remover todos os registros de falsos positivos identificados
-- (Telep, Menu Cheat, Resource Stop)

DELETE FROM `anticheat_penalties` WHERE
    violation_type IN ('client_detection', 'resource_stop', 'resource_injection')
    AND timestamp >= '2026-05-02 00:00:00'
    AND timestamp <= '2026-05-04 23:59:59';

-- OPÇÃO 2: Se preferir ser mais conservador, apenas remover registros dos admins

DELETE FROM `anticheat_penalties` WHERE
    identifier IN (
        'steam:11000014183d166',  -- Indio
        'steam:11000013ebf01e7',  -- Tiazinha
        'steam:11000010bcc2231',  -- maededeus
        'steam:11000015a7aacd1'   -- MISTICAmc_
    );

-- OPÇÃO 3: Remover apenas registros específicos de "Menu de Cheat detectado"

DELETE FROM `anticheat_penalties` WHERE
    reason = 'Menu de Cheat detectado: Cheat Menu'
    AND timestamp >= '2026-05-02 00:00:00';

-- OPÇÃO 4: Remover apenas registros específicos de "Teleporte suspeito"

DELETE FROM `anticheat_penalties` WHERE
    reason = 'Teleporte suspeito detectado'
    AND timestamp >= '2026-05-02 00:00:00';

-- OPÇÃO 5: Ver quantos registros serão deletados antes de executar

SELECT COUNT(*) as total_to_delete FROM `anticheat_penalties` WHERE
    violation_type IN ('client_detection', 'resource_stop', 'resource_injection')
    AND timestamp >= '2026-05-02 00:00:00'
    AND timestamp <= '2026-05-04 23:59:59';

-- OPÇÃO 6: Backup dos dados antes de deletar (copiar para outra tabela)

CREATE TABLE `anticheat_penalties_backup_2026_05_04` LIKE `anticheat_penalties`;

INSERT INTO `anticheat_penalties_backup_2026_05_04`
SELECT * FROM `anticheat_penalties` WHERE
    violation_type IN ('client_detection', 'resource_stop', 'resource_injection')
    AND timestamp >= '2026-05-02 00:00:00'
    AND timestamp <= '2026-05-04 23:59:59';

-- Agora delete
DELETE FROM `anticheat_penalties` WHERE
    violation_type IN ('client_detection', 'resource_stop', 'resource_injection')
    AND timestamp >= '2026-05-02 00:00:00'
    AND timestamp <= '2026-05-04 23:59:59';

-- Ver estatísticas após limpeza
SELECT
    COUNT(*) as total_remaining,
    COUNT(DISTINCT identifier) as unique_players,
    COUNT(CASE WHEN DATE(timestamp) = CURDATE() THEN 1 END) as today
FROM `anticheat_penalties`;
