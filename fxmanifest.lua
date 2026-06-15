fx_version 'cerulean'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'

game 'rdr3'
lua54 'yes'
author 'Imperium'
description 'Anticheat plug-and-play para servidores RedM baseados em VORP'
repository 'https://github.com/SEU_USUARIO/imperium_anticheat'
dependencies {
    'vorp_core',
    'oxmysql'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/css/*.css',
    'html/js/*.js'
}

shared_scripts {
    'config.lua',
    'shared/utils.lua',
    'shared/api/strings.lua'
}

client_scripts {
    'bridge/client.lua',
    'client/client.lua',
    'client/panel.lua',
    'client/entry-check.lua',
    'client/injectors.lua',
    'client/mouse.lua',
    'client/net.lua',
    'client/afk.lua',
    'client/speed.lua',
    'client/teleport.lua',
    'client/noclip.lua',
    'client/resourcestop.lua',
    'client/commands.lua',
    'client/keys.lua',
    'client/texture.lua',
    'client/player.lua',
    'client/weapon.lua',
    'client/object.lua'
}

server_scripts {
    'bridge/server.lua',
    'server/bootcheck.lua',
    'server/compat.lua',
    'server/webhooks.lua',
    'server/discord.lua',
    'server/penalties.lua',
    'server/bans.lua',
    'server/whitelist.lua',
    'server/permissions.lua',
    'server/server.lua',
    'server/panel-api.lua',
    'server/entry-check.lua',
    'server/resourcestop.lua',
    'server/net.lua',
    'server/xss.lua',
    'server/db.lua',
    'server/injectors.lua',
    'server/versioner.lua',
    'server/afk.lua',
    'server/speed.lua',
    'server/antifx.lua',
    'server/explosions.lua'
}

version '2.1.0'
