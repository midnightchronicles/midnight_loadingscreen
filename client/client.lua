local REQUEST_INTERVAL_MS = 2500
local WELCOME_HOLD_MS = 3000
local FADE_MS = 650
local STILL_LOADING_NOTICE_MS = 5000
local SELECTOR_WAIT_MS = 15000

-- loading -> fading -> welcome -> handoff -> done
local phase = 'loading'
local handoffReady = false
local handoverComplete = false
local loadscreensActive = true
local coverVisible = false

local function setCover(visible)
    coverVisible = visible
    SendNUIMessage({ action = visible and 'showCover' or 'hideCover' })
end

RegisterNUICallback('coverReady', function(_, cb)
    SendNUIMessage({ action = coverVisible and 'showCover' or 'hideCover' })
    cb({ ok = true })
end)

RegisterNUICallback('coverKey', function(data, cb)
    cb({ ok = true })
    if coverVisible or type(data) ~= 'table' then return end

    sendToLoadscreen({
        eventName = 'loadscreenKey',
        code = data.code,
        key = data.key,
    })
end)

local function sendToLoadscreen(payload)
    if not loadscreensActive then return end
    SendLoadingScreenMessage(json.encode(payload))
end

local function sendStatsToLoadscreen(stats)
    if not stats then return end

    sendToLoadscreen({
        eventName = 'serverStats',
        stats = stats,
    })
end

-- Character selection calls this when it is ready. It only marks the handoff.
local function markHandoffReady()
    handoffReady = true
end

local function isHandoverComplete()
    return handoverComplete
end

exports('Handoff', markHandoffReady)
exports('IsHandoverComplete', isHandoverComplete)
AddEventHandler('midnight_loadingscreen:handoff', markHandoffReady)

RegisterNetEvent('midnight_loadingscreen:updateStats', sendStatsToLoadscreen)

local function beginWelcome()
    if phase ~= 'loading' then return end

    phase = 'fading'
    setCover(true)
    sendToLoadscreen({ eventName = 'handoffFade' })
end

local function releaseLoadscreen()
    if handoverComplete then return end

    handoverComplete = true
    loadscreensActive = false
    TriggerServerEvent('midnight_loadingscreen:loadscreenClosed')
    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()
end

CreateThread(function()
    ShutdownLoadingScreen()
    setCover(false)

    local waitStarted = GetGameTimer()
    local noticeSent = false

    while phase == 'loading' and not NetworkIsSessionStarted() do
        TriggerServerEvent('midnight_loadingscreen:requestStats')

        if not noticeSent and GetGameTimer() - waitStarted >= STILL_LOADING_NOTICE_MS then
            sendToLoadscreen({ eventName = 'showSlowLoad' })
            noticeSent = true
        end

        Wait(REQUEST_INTERVAL_MS)
    end

    beginWelcome()
    Wait(FADE_MS)

    phase = 'welcome'
    local welcomeUntil = GetGameTimer() + WELCOME_HOLD_MS
    while GetGameTimer() < welcomeUntil do
        Wait(100)
    end

    -- Keep the welcome up while character selection loads.
    phase = 'handoff'
    releaseLoadscreen()

    local selectorDeadline = GetGameTimer() + SELECTOR_WAIT_MS
    local sawUnfocused = not IsNuiFocused()
    while GetGameTimer() < selectorDeadline do
        if handoffReady then
            break
        end

        if not IsNuiFocused() then
            sawUnfocused = true
        elseif sawUnfocused then
            break
        end

        Wait(0)
    end

    setCover(false)
    phase = 'done'
end)
