-- ╔══════════════════════════════════════════════════╗
-- ║   PsyAntiCheat-REDM — Update Checker (opt-in)     ║
-- ╚══════════════════════════════════════════════════╝
-- Compara a versão local com a última release no GitHub.
-- Opt-in via Config.General.checkForUpdates.

Versioner = {}

-- Compara "X.Y.Z" → -1 (a<b), 0 (igual), 1 (a>b)
local function cmpVersion(a, b)
    local function parts(v)
        local t = {}
        for n in tostring(v):gmatch('%d+') do t[#t + 1] = tonumber(n) end
        return t
    end
    local pa, pb = parts(a), parts(b)
    for i = 1, math.max(#pa, #pb) do
        local x, y = pa[i] or 0, pb[i] or 0
        if x ~= y then return x < y and -1 or 1 end
    end
    return 0
end

function Versioner.Check()
    if not (Config.General and Config.General.checkForUpdates) then return end
    local repo = Config.General.repository
    if not repo or repo:find('^SEU_') then return end

    local resName = GetCurrentResourceName()
    local current = GetResourceMetadata(resName, 'version', 0) or '0.0.0'
    local url = ('https://api.github.com/repos/%s/releases/latest'):format(repo)

    PerformHttpRequest(url, function(status, body)
        if status ~= 200 or not body then return end
        local ok, decoded = pcall(json.decode, body)
        if not ok or not decoded or not decoded.tag_name then return end
        local latest = (decoded.tag_name:gsub('^v', ''))
        local c = cmpVersion(current, latest)
        if c < 0 then
            print('^1[PsyAntiCheat-REDM] Desatualizado! Local '..current..' < '..latest..'^7')
            print('^4   Atualize: '..(decoded.html_url or ('https://github.com/'..repo))..'^7')
        elseif c == 0 then
            print('^2[PsyAntiCheat-REDM] Atualizado (v'..current..').^7')
        else
            print('^3[PsyAntiCheat-REDM] Versão de desenvolvimento (v'..current..' > '..latest..').^7')
        end
    end, 'GET', '', { ['User-Agent'] = 'PsyAntiCheat-REDM' })
end

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    SetTimeout(5000, Versioner.Check)
end)
