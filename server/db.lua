-- ╔══════════════════════════════════════════════════╗
-- ║     ImperiumAnticheat — DB Role Monitor (FIX)    ║
-- ╚══════════════════════════════════════════════════╝
-- FIX: Migrado de ghmattimysql → oxmysql
-- FIX: return dentro do for corrigido

local dbchars = {}

local function checkRole(current, old, role)
    if old.group ~= role and current.group == role then
        local embeds = {
            {
                color = 11342935,
                title = Config.DB.lang.discord.title,
                description = Config.DB.lang.discord.description,
                fields = {
                    {
                        name = Config.DB.lang.discord.playername,
                        value = current.firstname..' '..current.lastname,
                    },
                    {
                        name = Config.DB.lang.discord.steam,
                        value = current.identifier
                    },
                    {
                        name = Config.DB.lang.discord.character,
                        value = tostring(current.charidentifier)
                    }
                }
            }
        }

        if Webhook then
            Webhook.SendRaw('alerts', embeds)
        end

        Discord.sendNewMessage(current.firstname..' '..current.lastname, Config.DB.lang.discord.title, embeds)
        return false
    end
    return true
end

if Config.DB.active then
    Citizen.CreateThread(function()
        while true do
            if #Config.DB.rolechecks > 0 then
                exports.oxmysql:fetch('SELECT `identifier`, `steamname`, `charidentifier`, `group`, `firstname`, `lastname` FROM characters', {}, function(characters)
                    if characters and #characters > 0 then
                        local temp = {}
                        for k, current in ipairs(characters) do
                            temp[current.charidentifier] = current

                            if dbchars[current.charidentifier] == nil then
                                dbchars[current.charidentifier] = current
                            else
                                local old = dbchars[current.charidentifier]
                                for index, role in ipairs(Config.DB.rolechecks) do
                                    local pass = checkRole(current, old, role)
                                    if pass == false then
                                        break
                                    end
                                end
                            end
                        end

                        dbchars = temp
                    end
                end)
            end

            Citizen.Wait(Config.DB.adminpingrate)
        end
    end)
end