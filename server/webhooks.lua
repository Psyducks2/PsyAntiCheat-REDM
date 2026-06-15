-- ╔══════════════════════════════════════════════════╗
-- ║    PsyAntiCheat-REDM — Webhooks System           ║
-- ╚══════════════════════════════════════════════════╝

Webhook = {}

function Webhook.Send(eventKey, data)
    if not Config.Discord.webhooks then return end
    local url = Config.Discord.webhooks[eventKey]
    if not url or url == '' then
        -- Fallback: usa Discord.sendNewMessage se disponível
        if Discord and Discord.sendNewMessage then
            local title = string.upper(eventKey:gsub("_", " "))
            local desc = ""
            if type(data) == "table" then
                for k, v in pairs(data) do
                    desc = desc .. "**" .. tostring(k) .. ":** " .. tostring(v) .. "\n"
                end
            else
                desc = tostring(data)
            end
            Discord.sendNewMessage(title, desc)
        end
        return
    end

    local fields = {}
    if type(data) == "table" then
        for k, v in pairs(data) do
            fields[#fields + 1] = {
                name = tostring(k),
                value = tostring(v),
                inline = true
            }
        end
    end

    local embeds = {{
        color = 11342935,
        title = "🛡️ AntiCheat: " .. (eventKey:gsub("_", " ")):upper(),
        fields = fields,
        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
    }}

    local payload = {
        username = Config.Discord.webhookName or "PsyAntiCheat-REDM",
        avatar_url = Config.Discord.webhookAvatar,
        embeds = embeds
    }

    PerformHttpRequest(url, function() end, 'POST', json.encode(payload), {
        ['Content-Type'] = 'application/json'
    })
end

function Webhook.SendRaw(eventKey, embeds)
    if not Config.Discord.webhooks then return end
    local url = Config.Discord.webhooks[eventKey]
    if not url or url == '' then return end

    local payload = {
        username = Config.Discord.webhookName or "PsyAntiCheat-REDM",
        avatar_url = Config.Discord.webhookAvatar,
        embeds = embeds
    }

    PerformHttpRequest(url, function() end, 'POST', json.encode(payload), {
        ['Content-Type'] = 'application/json'
    })
end
