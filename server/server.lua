local JOB_POLICE = 'police'
local JOB_EMS = 'ambulance'
local JOB_MECHANIC = 'mechanic'

local UPDATE_INTERVAL_MS = 1250

local DESIGNS = { default = true, sidebar = true, cinematic = true, focus = true, dispatch = true }

local THEME_KEYS = {
    'accent', 'accent_rgb', 'background', 'background_rgb',
    'glass_bg', 'glass_border', 'glass_highlight',
    'text_primary', 'text_secondary',
    'stats_gradient_start', 'stats_gradient_mid', 'stats_gradient_end',
    'police', 'police_rgb', 'ems', 'ems_rgb', 'mechanic', 'mechanic_rgb',
    'staff_stat', 'staff_stat_rgb', 'connecting', 'connecting_rgb',
    'tab_inactive_bg', 'tab_inactive_text', 'tab_active_bg', 'tab_active_text', 'tab_active_border',
    'list_item_bg', 'list_item_border', 'list_item_hover_bg',
    'owner_card_bg', 'owner_card_border',
}

local RGB_KEYS = { 'accent_rgb', 'background_rgb', 'police_rgb', 'ems_rgb', 'mechanic_rgb', 'staff_stat_rgb', 'connecting_rgb' }

local function hexToRgb(value)
    if type(value) ~= 'string' then return nil end

    local hex = value:match('^#(%x%x%x%x%x%x)$')
    if not hex then
        local short = value:match('^#(%x%x%x)$')
        if not short then return nil end
        hex = (short:gsub('.', '%0%0'))
    end

    return ('%d, %d, %d'):format(
        tonumber(hex:sub(1, 2), 16),
        tonumber(hex:sub(3, 4), 16),
        tonumber(hex:sub(5, 6), 16)
    )
end

-- Values land in CSS custom properties; only plain colour syntax is allowed through
local function isSafeThemeValue(key, value)
    if type(value) ~= 'string' or value == '' or #value > 64 then return false end

    if key:sub(-4) == '_rgb' then
        return value:match('^%s*%d+%s*,%s*%d+%s*,%s*%d+%s*$') ~= nil
    end

    if not value:match('^[%w#%.,%%%s()]+$') then return false end

    local lower = value:lower()
    return not lower:find('url', 1, true) and not lower:find('expression', 1, true)
end

local function resolveLook()
    local design = type(Config.Design) == 'string' and Config.Design:lower() or 'default'
    if not DESIGNS[design] then
        print(('^3[midnight_loadingscreen] Unknown Config.Design "%s", using "default"^7'):format(tostring(Config.Design)))
        design = 'default'
    end

    local base = type(Config.Theme) == 'table' and Config.Theme or {}
    local overrides = type(base.designs) == 'table' and base.designs[design]
    if type(overrides) ~= 'table' then overrides = nil end

    local theme = {}
    for i = 1, #THEME_KEYS do
        local key = THEME_KEYS[i]
        local value = overrides and overrides[key]
        if value == nil then value = base[key] end

        if value ~= nil then
            if isSafeThemeValue(key, value) then
                theme[key] = value
            else
                print(('^3[midnight_loadingscreen] Ignored invalid theme value for "%s"^7'):format(key))
            end
        end
    end

    for i = 1, #RGB_KEYS do
        local key = RGB_KEYS[i]
        local derived = hexToRgb(theme[key:sub(1, -5)])
        if derived then theme[key] = derived end
    end

    return { design = design, theme = theme }
end

local Look = resolveLook()

local Framework = nil
local ConnectingLicenses = {} -- [license] = true
local SourceToLicense = {} -- [source] = license
local ActiveLoadscreens = {} -- [source] = true while client NUI is open

local function isFrameworkReady(fw)
    if not fw or not fw.GetFrameworkName then return false end

    local ok, name = pcall(fw.GetFrameworkName)
    return ok and type(name) == 'string' and name ~= ''
end

local function getFramework()
    if Framework and isFrameworkReady(Framework) then
        return Framework
    end

    Framework = nil

    if GetResourceState('midnight_bridge') ~= 'started' then
        return nil
    end

    if not Bridge or not Bridge.Framework then
        return nil
    end

    local fw = Bridge.Framework
    if not isFrameworkReady(fw) then
        return nil
    end

    Framework = fw
    return Framework
end

local function safeCall(fn, ...)
    local ok, result = pcall(fn, ...)
    if ok then return result end
    return nil
end

local function isPlayerLoaded(fw, src)
    if not fw or not src or src <= 0 then return false end
    return safeCall(fw.GetPlayer, src) ~= nil
end

local function getConnectionKey(src)
    if not src or src <= 0 then return nil end
    return GetPlayerIdentifierByType(src, 'license')
        or GetPlayerIdentifierByType(src, 'license2')
        or GetPlayerIdentifierByType(src, 'steam')
        or GetPlayerIdentifierByType(src, 'discord')
        or ('src:' .. tostring(src))
end

local function markConnecting(src)
    local key = getConnectionKey(src)
    if not key then return end

    ConnectingLicenses[key] = true
    SourceToLicense[src] = key
end

local function clearConnecting(src)
    local key = SourceToLicense[src] or getConnectionKey(src)
    if key then
        ConnectingLicenses[key] = nil
    end
    SourceToLicense[src] = nil
end

local function safeJobCount(fw, job)
    local count = safeCall(fw.GetJobCount, job)
    if type(count) == 'number' then
        return count
    end

    local players = safeCall(fw.GetPlayersByJob, job)
    if type(players) ~= 'table' then
        return 0
    end

    local total = 0
    for _ in pairs(players) do
        total = total + 1
    end
    return total
end

local function collectServerStats()
    local stats = {
        players = 0,
        police = 0,
        ems = 0,
        mechanic = 0,
        staff = 0,
        connecting = 0,
    }

    local fw = getFramework()
    local connected = GetPlayers()

    if not fw then
        stats.connecting = #connected
        return stats
    end

    local countedConnecting = {}

    for i = 1, #connected do
        local src = tonumber(connected[i])
        if src then
            if isPlayerLoaded(fw, src) then
                stats.players = stats.players + 1
                clearConnecting(src)

                if safeCall(fw.IsAdmin, src) then
                    stats.staff = stats.staff + 1
                end
            else
                local key = getConnectionKey(src)
                if key then
                    ConnectingLicenses[key] = nil

                    if not countedConnecting[key] then
                        countedConnecting[key] = true
                        stats.connecting = stats.connecting + 1
                    end
                end
            end
        end
    end

    -- Early join phase (not in GetPlayers yet) — one count per license only
    for key, _ in pairs(ConnectingLicenses) do
        if not countedConnecting[key] then
            countedConnecting[key] = true
            stats.connecting = stats.connecting + 1
        end
    end

    stats.police = safeJobCount(fw, JOB_POLICE)
    stats.ems = safeJobCount(fw, JOB_EMS)
    stats.mechanic = safeJobCount(fw, JOB_MECHANIC)

    return stats
end

local function sendStatsToPlayer(src)
    TriggerClientEvent('midnight_loadingscreen:updateStats', src, collectServerStats())
end

local function broadcastStatsToLoadscreens()
    if not next(ActiveLoadscreens) then return end

    local stats = collectServerStats()

    for src, _ in pairs(ActiveLoadscreens) do
        TriggerClientEvent('midnight_loadingscreen:updateStats', src, stats)
    end
end

AddEventHandler('playerConnecting', function(_, _, deferrals)
    markConnecting(source)

    deferrals.handover({
        serverStats = collectServerStats(),
        design = Look.design,
        theme = Look.theme,
    })
end)

AddEventHandler('playerDropped', function()
    clearConnecting(source)
    ActiveLoadscreens[source] = nil
end)

AddEventHandler('midnight_bridge:server:playerLoaded', function(src)
    clearConnecting(src)
end)

RegisterNetEvent('midnight_loadingscreen:requestStats', function()
    local src = source
    ActiveLoadscreens[src] = true
    sendStatsToPlayer(src)
end)

RegisterNetEvent('midnight_loadingscreen:loadscreenClosed', function()
    ActiveLoadscreens[source] = nil
end)

CreateThread(function()
    while true do
        broadcastStatsToLoadscreens()
        Wait(UPDATE_INTERVAL_MS)
    end
end)
