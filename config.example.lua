Config = {}

-- ╔══════════════════════════════════════════════════╗
-- ║                  GERAL / NÚCLEO                   ║
-- ╚══════════════════════════════════════════════════╝

Config.General = {
    -- Idioma das mensagens internas de log: 'pt-BR' | 'en'
    locale = 'pt-BR',

    -- 🛡️ MODO OBSERVAÇÃO (log-only)
    -- Quando true, NENHUM detector pune (kick/ban/freeze). Apenas registra
    -- penalidades e dispara webhooks marcados como [OBSERVAÇÃO]. Use isto nos
    -- primeiros dias para calibrar thresholds sem afetar jogadores legítimos.
    observationMode = true,

    -- Logs verbosos de debug no console
    debug = false,

    -- Checagem de atualização contra o GitHub no boot (opt-in)
    checkForUpdates = true,
    repository = 'SEU_USUARIO/imperium_anticheat'
}

-- ╔══════════════════════════════════════════════════╗
-- ║               DISCORD / BOT API                  ║
-- ╚══════════════════════════════════════════════════╝

Config.Discord = {
    active = false, -- defina true após preencher guildId e botToken

    -- ⚠️ NUNCA commite valores reais. Preencha localmente.
    guildId  = 'SEU_GUILD_ID',
    botToken = 'SEU_BOT_TOKEN',
    cacheTtlSeconds = 300,

    webhookAvatar = "https://cdn2.iconfinder.com/data/icons/frosted-glass/256/Danger.png",
    webhookName = "ImperiumAnticheat",

    -- roleId -> lista de permissões do painel admin
    roles = {
        -- ['ROLE_ID_DO_STAFF'] = {
        --     'admin_panel', 'view_penalties', 'manage_bans',
        --     'manage_whitelist', 'clear_penalties', 'screenshot_player'
        -- },
    },

    -- Webhooks por tipo de evento (deixe '' para desativar)
    webhooks = {
        penalties     = '',
        kicks         = '',
        bans          = '',
        alerts        = '',
        admin_actions = '',
        suspicious    = ''
    },

    lang = {
        kick = "Expulso por: "
    }
}

Config.DiscordPermissions = {
    adminPanel      = 'admin_panel',
    viewPenalties   = 'view_penalties',
    manageBans      = 'manage_bans',
    manageWhitelist = 'manage_whitelist',
    clearPenalties  = 'clear_penalties',
    screenshotPlayer = 'screenshot_player'
}

-- ╔══════════════════════════════════════════════════╗
-- ║                 PAINEL ADMIN                     ║
-- ╚══════════════════════════════════════════════════╝

Config.Panel = {
    command = 'acpanel',
    lang = {
        noPermission = '~r~Você não tem permissão para acessar o painel.',
        opened = '~g~Painel do AntiCheat aberto.',
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║         WHITELIST DE PENALIDADES (AC)             ║
-- ╚══════════════════════════════════════════════════╝

Config.Anticheat = {
    -- Se true, admins (group.admin do server.cfg) são isentos do AC
    whitelistAdmins = true,
    -- Roles do Discord que NÃO recebem penalidades do AC (adicional)
    whitelistRoles = {
        -- 'ROLE_ID_WHITELIST_TOTAL' -- preencha com o ID do cargo isento
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║          SISTEMA DE PUNIÇÃO EM NÍVEIS            ║
-- ╚══════════════════════════════════════════════════╝

Config.PunishmentLevels = {
    enabled = true,
    escalation = {
        { threshold = 1,  action = "warn" },
        { threshold = 3,  action = "freeze",  duration = 30 },
        { threshold = 5,  action = "kick" },
        { threshold = 8,  action = "tempban", duration = 86400 },   -- 24h
        { threshold = 12, action = "permban" }
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║            DB ROLE MONITOR (VORP)                ║
-- ╚══════════════════════════════════════════════════╝

Config.DB = {
    active = true,
    adminpingrate = 50000,
    rolechecks = {
        "admin", "mod"
    },
    lang = {
        discord = {
            title = "Alteração de Grupo no DB",
            description = "O grupo do jogador foi alterado para admin!",
            playername = "Nome do Jogador",
            steam = "Identificador Steam",
            character = "Identificador do Personagem"
        }
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║              XSS USERNAME CHECK                  ║
-- ╚══════════════════════════════════════════════════╝

Config.XSS = {
    active = true,
    lang = {
        reason = "Tentativa de Injeção XSS Detectada",
        update = "Validando nome Steam...",
        kick = "Você não pode entrar com este nome de usuário."
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║               SPEED HACK DETECT                  ║
-- ╚══════════════════════════════════════════════════╝

Config.Speed = {
    active = false, -- Desativado — cliente envia a cada 30s, mas lag pode causar falsos positivos
    lang = {
        reason = "Speed Hack Detectado"
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║            RESOURCE INJECTION DETECT              ║
-- ╚══════════════════════════════════════════════════╝

Config.ResourceInject = {
    active = false, -- Desativado — gera muitos falsos positivos com lag/sincronização de resources
    checkInterval = 10000, -- ms (antes era 500+100 = muito agressivo)
    lang = {
        reason = "Menu de Cheat Detectado",
        engine = "Injeção de Resource Detectada"
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║                HEARTBEAT / NET                    ║
-- ╚══════════════════════════════════════════════════╝

Config.Net = {
    active = true,
    allowedoffenses = 2,
    checkinrate = 5000,
    kickrate = 20000,
    lang = {
        kickreason = "Você precisa estar conectado à internet."
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║                   AFK DETECT                      ║
-- ╚══════════════════════════════════════════════════╝

Config.AFK = {
    active = true,
    kicktime = 1800,
    warntime = 1500,
    lang = {
        kick = "Você será expulso em ",
        kick2 = " por AFK",
        hours = " horas",
        minutes = " minutos",
        seconds = " segundos",
        kickreason = "AFK",
        whitelist = {
            id = "Você precisa informar o ID do jogador",
            wladded = "Jogador adicionado à whitelist",
            wlremoved = "Jogador removido da whitelist",
            err = "Ocorreu um erro"
        }
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║                SPAM CLICK DETECT                  ║
-- ╚══════════════════════════════════════════════════╝

Config.SpamClick = {
    active = true,
    infractions = 0,
    maxspaminfractions = 10, -- aumentado de 5 para reduzir falsos positivos
    spamsensitivity = 150, -- reduzido de 250ms (menos sensível)
    checkInterval = 50, -- ms (antes era Wait(1))
    resetInterval = 60000, -- Reset infrações a cada 60s
    lang = {
        kickreason = "Spam de Cliques Detectado",
        warning = "Você está clicando muito rápido! Isso pode resultar em kick."
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║              RESOURCE STOP DETECT                 ║
-- ╚══════════════════════════════════════════════════╝

Config.KickOnResourceStop = {
    active = false,
    -- Resources que podem parar sem triggerar kick
    whitelist = {
        "mapmanager",
        "chat",
        "sessionmanager"
    },
    lang = {
        kickreason = "Parada de Resource Detectada",
        warning = "Parar resources não é permitido"
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║              ANTI SPAWN OBJECT                    ║
-- ╚══════════════════════════════════════════════════╝

Config.Objects = {
    active = false,
    checkInterval = 5000, -- ms (antes era Wait(1))
    blacklist = {}
}

-- ╔══════════════════════════════════════════════════╗
-- ║              INFINITE AMMO DETECT                 ║
-- ╚══════════════════════════════════════════════════╝

Config.InfiniteAmmo = {
    active = true,
    checkInterval = 5000 -- ms (antes era Wait(1))
}

-- ╔══════════════════════════════════════════════════╗
-- ║            WEAPON BLACKLIST DETECT                 ║
-- ╚══════════════════════════════════════════════════╝

Config.Weapons = {
    active = false,
    checkInterval = 5000, -- ms (antes era Wait(1))
    blacklistlist = {}
}

-- ╔══════════════════════════════════════════════════╗
-- ║             PLAYER STATUS (HEALTH)                ║
-- ╚══════════════════════════════════════════════════╝

Config.PlayerStatus = {
    active = true,
    health = 600,
    checkInterval = 3000, -- ms (antes era Wait(1))
    lang = {
        kickreason = "Hack de vida detectado"
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║                ANTI FX SPAM                       ║
-- ╚══════════════════════════════════════════════════╝

Config.FX = {
    active = false,
    limit = 5,
    fxWhitelist = {},
    lang = {
        -- Template string — formatado no código com string.format
        kickreason = 'Jogador %s causou evento %s excessivamente'
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║            BLACKLISTED COMMANDS                   ║
-- ╚══════════════════════════════════════════════════╝

Config.Commands = {
    active = true,
    list = {
        "lynx",
        "test:exp",
        "get:playerid",
        "test",
        "bomb",
        "test:aimbot",
        "kms"
    },
    lang = {
        kickreason = "Comando de cheat detectado"
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║              BLACKLISTED KEYS                     ║
-- ╚══════════════════════════════════════════════════╝

Config.Keys = {
    active = false, -- Desativado — Delete key é muito comum em menus legítimos
    checkInterval = 300, -- ms (antes era Wait(0))
    list = {
        {{47, 21}, "Shift + G Keys"},
        {{0x4AF4D473}, "Cheat Menu"} -- Delete key
    },
    lang = {
        kickreason = "Menu de Cheat detectado"
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║            BLACKLISTED TEXTURES                   ║
-- ╚══════════════════════════════════════════════════╝

Config.Textures = {
    active = false,
    list = {},
    lang = {
        kickreason = "Textura de cheat detectada"
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║                ENTRY CHECK                        ║
-- ╚══════════════════════════════════════════════════╝

Config.EntryCheck = {
    active = true,
    alertAdmins = true,
    -- Mensagens exibidas quando jogador tem histórico de penalidades
    lang = {
        penaltyWarning = "⚠️ ATENÇÃO: Histórico de violações detectado!",
        violations = "violações registradas",
        lastPenalty = "Última penalidade: ",
        accessGranted = "Acesso liberado — Comportamento será monitorado.",
        noSteam = "Steam não detectado. Você precisa ter o Steam aberto para conectar.",
        banned = "ACESSO NEGADO — Você está banido.",
        banReason = "Motivo",
        banBy = "Banido por",
        banExpires = "Expira em",
        banPermanent = "Ban Permanente",
        banAppeal = "Conteste no Discord se acredita ser um erro."
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║              ANTI-TELEPORT (NOVO)                 ║
-- ╚══════════════════════════════════════════════════╝

Config.Teleport = {
    active = true,
    maxDistancePerTick = 350.0, -- metros — distância máxima entre checks (aumentado de 150 para reduzir falsos positivos)
    checkInterval = 4000, -- aumentado de 2000 para menos checks agressivos
    tolerance = 6, -- infrações antes de ação (aumentado de 3)
    lang = {
        kickreason = "Teleporte suspeito detectado"
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║              ANTI-NOCLIP (NOVO)                   ║
-- ╚══════════════════════════════════════════════════╝

Config.Noclip = {
    active = true,
    checkInterval = 5000, -- aumentado de 3000 para menos checks
    undergroundThreshold = -20.0, -- aumentado de -5.0 para mapas subterrâneos legítimos
    tolerance = 5, -- aumentado de 3
    lang = {
        kickreason = "Noclip detectado"
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║          ANTI-EXPLOSION SPAM (NOVO)               ║
-- ╚══════════════════════════════════════════════════╝

Config.ExplosionSpam = {
    active = true,
    maxPerMinute = 3,
    lang = {
        kickreason = "Spam de explosões detectado"
    }
}

-- ╔══════════════════════════════════════════════════╗
-- ║       COMPATIBILIDADE / ANTI-FALSO-POSITIVO      ║
-- ╚══════════════════════════════════════════════════╝

Config.Compat = {
    -- Auto-detecta recursos iniciados no servidor e os isenta de detectores
    -- propensos a falso positivo (resource-stop, fx-spam, etc.).
    autoDetect = true,

    -- Recursos VORP/base sempre considerados legítimos (semente da auto-detecção).
    -- A auto-detecção ADICIONA a esta lista; ela não substitui.
    knownResources = {
        'vorp_core', 'vorp_inventory', 'vorp_character', 'vorp_menu',
        'vorp_metabolism', 'vorp_hud', 'vorp_doglife', 'vorp_lib',
        'oxmysql', 'oxmysqlmodule', 'chat', 'mapmanager', 'sessionmanager',
        'spawnmanager', 'hardcap', 'rconlog', 'webpack'
    },

    -- Prefixos de recurso tratados como base de framework (whitelist por prefixo).
    knownPrefixes = { 'vorp_', 'ox_', 'redem' },

    -- Eventos ptFx legítimos comuns (alimenta Config.FX.fxWhitelist em runtime).
    knownFxEvents = {}
}

-- ╔══════════════════════════════════════════════════╗
-- ║             FRAMEWORK CONFIG                      ║
-- ╚══════════════════════════════════════════════════╝

Config.Framework = {
    useAceFallback = false,
    staffAce = 'imperiumanticheat.staff'
}
