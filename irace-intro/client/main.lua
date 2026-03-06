--[[
    Project iRace - Client-Side Intro Cinematic
    QBox Framework Compatible
    
    This script hooks into QBox's character creation flow.
    After a player creates their first character, the cinematic intro plays.
]]--

local isIntroPlaying = false
local introCam = nil
local currentLocationIndex = 0
local skipToNextScene = false

-- Check if player has seen intro before (using ox_lib callback)
local function hasSeenIntro(callback)
    lib.callback('irace-intro:hasSeenIntro', false, function(hasSeen)
        callback(hasSeen)
    end)
end

-- Create a camera at a specific position with rotation
local function createCinematicCam(coords, rotation)
    local cam = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA",
        coords.x, coords.y, coords.z,
        rotation.x, rotation.y, rotation.z,
        60.0, -- FOV
        false, 0
    )
    return cam
end

-- Load area and render MLOs/buildings at location
local function loadLocationArea(coords)
    -- Request collision and streaming at coordinates
    RequestCollisionAtCoord(coords.x, coords.y, coords.z)
    
    -- Set focus to location to load area
    SetFocusArea(coords.x, coords.y, coords.z, 0.0, 0.0, 0.0)
    
    -- Wait for area to load
    local timeout = 0
    while not HasCollisionLoadedAroundEntity(PlayerPedId()) and timeout < 100 do
        Wait(100)
        timeout = timeout + 1
    end
    
    -- Additional wait for streaming
    Wait(500)
end

-- Clear area focus
local function clearLocationFocus()
    ClearFocus()
end

-- Smooth camera transition between locations
local function transitionToLocation(locationData, isFirst)
    local fadeDuration = Config.FadeDuration

    -- Fade out
    if not isFirst then
        DoScreenFadeOut(fadeDuration)
        Wait(fadeDuration + 100)
    end

    -- Load area before showing (renders MLOs and buildings)
    loadLocationArea(locationData.coords)

    -- Destroy old cam
    if introCam then
        DestroyCam(introCam, false)
    end

    -- Create new cam
    introCam = createCinematicCam(locationData.coords, locationData.camRot)
    SetCamActive(introCam, true)
    RenderScriptCams(true, false, 0, true, true)

    -- Fade in
    DoScreenFadeIn(fadeDuration)
    Wait(fadeDuration)

    -- Send subtitle to NUI
    SendNUIMessage({
        action = "showSubtitle",
        subtitle = locationData.subtitle,
        duration = locationData.duration,
        locationName = locationData.name,
        locationIndex = currentLocationIndex,
        totalLocations = #Config.Locations,
        serverName = Config.ServerName,
    })

    -- Play voiceover if available
    if locationData.voiceover and locationData.voiceover ~= "" then
        print('[iRace] Playing voiceover: ' .. locationData.voiceover)
        Wait(100) -- Small delay to let subtitle show first
        SendNUIMessage({
            action = "playVoiceover",
            file = locationData.voiceover,
        })
    else
        print('[iRace] No voiceover for location: ' .. locationData.name)
    end

    -- Add subtle camera movement (slow pan)
    local startHeading = locationData.camRot.z
    local endHeading = startHeading + 5.0 -- slight pan
    local steps = locationData.duration / 50
    local headingStep = (endHeading - startHeading) / steps

    for i = 1, steps do
        if not isIntroPlaying then break end
        if skipToNextScene then
            skipToNextScene = false
            break
        end
        local newHeading = startHeading + (headingStep * i)
        SetCamRot(introCam, locationData.camRot.x, locationData.camRot.y, newHeading, 2)
        Wait(50)
    end
end

-- Main intro sequence
local function playIntroSequence()
    if isIntroPlaying then return end
    isIntroPlaying = true

    local ped = PlayerPedId()

    -- Freeze player
    FreezeEntityPosition(ped, true)
    SetEntityVisible(ped, false, false)

    -- Disable HUD
    DisplayRadar(false)
    DisplayHud(false)
    
    -- Hide 17mov_Hud (note: capital H in resource name)
    if GetResourceState('17mov_Hud') == 'started' then
        -- Based on 17mov docs - ToggleDisplay export
        pcall(function() exports['17mov_Hud']:ToggleDisplay(false) end)
        pcall(function() exports['17mov_Hud']:HideRadar(true) end)
    end

    -- Show NUI overlay
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = "showOverlay",
        serverName = Config.ServerName,
        totalLocations = #Config.Locations,
    })

    -- Play each location
    for i, location in ipairs(Config.Locations) do
        if not isIntroPlaying then break end
        currentLocationIndex = i
        transitionToLocation(location, i == 1)
    end

    -- End sequence
    endIntroSequence()
end

-- Clean up after intro
function endIntroSequence()
    isIntroPlaying = false

    -- Fade out
    DoScreenFadeOut(Config.FadeDuration)
    Wait(Config.FadeDuration + 100)

    -- Clear focus to restore normal rendering
    clearLocationFocus()

    -- Clean up camera
    if introCam then
        DestroyCam(introCam, false)
        RenderScriptCams(false, false, 0, true, true)
        introCam = nil
    end

    -- Unfreeze player
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, false)
    SetEntityVisible(ped, true, false)

    -- Restore HUD
    DisplayRadar(true)
    DisplayHud(true)
    
    -- Show 17mov_Hud (note: capital H in resource name)
    if GetResourceState('17mov_Hud') == 'started' then
        -- Based on 17mov docs - ToggleDisplay export
        pcall(function() exports['17mov_Hud']:ToggleDisplay(true) end)
        pcall(function() exports['17mov_Hud']:HideRadar(false) end)
    end

    -- Hide NUI
    SendNUIMessage({ action = "hideOverlay" })

    -- Fade back in
    DoScreenFadeIn(Config.FadeDuration)

    -- Mark as seen on server
    TriggerServerEvent('irace-intro:markAsSeen')
end

-- Allow player to skip intro with BACKSPACE or go to next with ENTER
CreateThread(function()
    while true do
        Wait(0)
        if isIntroPlaying then
            if IsControlJustReleased(0, 177) then -- BACKSPACE - Skip entire intro
                isIntroPlaying = false
            elseif IsControlJustReleased(0, 191) then -- ENTER - Next scene
                skipToNextScene = true
            end
        end
    end
end)

-- Universal approach: Check metadata when player loads
-- Works with ANY character system (17mov, qbx_multicharacter, qb-multicharacter, etc.)
-- If intro_seen metadata is NOT set, this is a new character -> play intro

local introCheckDone = false

-- Listen for QBCore/QBX player loaded (fires for ALL character selections)
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    if introCheckDone then return end
    introCheckDone = true
    
    -- Ask server if this character has seen intro
    Wait(2500) -- Wait for character to fully spawn
    hasSeenIntro(function(hasSeen)
        if not hasSeen then
            playIntroSequence()
        end
    end)
end)

-- QBX specific event
RegisterNetEvent('qbx_core:client:playerLoaded', function()
    if introCheckDone then return end
    introCheckDone = true
    
    Wait(2500)
    hasSeenIntro(function(hasSeen)
        if not hasSeen then
            playIntroSequence()
        end
    end)
end)

-- Fallback: playerSpawned event (works with most character systems)
AddEventHandler('playerSpawned', function()
    if introCheckDone then return end
    introCheckDone = true
    
    Wait(2500)
    hasSeenIntro(function(hasSeen)
        if not hasSeen then
            playIntroSequence()
        end
    end)
end)

-- Reset the check flag when player disconnects/switches character
AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        introCheckDone = false
    end
end)

-- Command to play intro
RegisterCommand('intro', function()
    playIntroSequence()
end, false)

-- Server-triggered intro event (with check)
RegisterNetEvent('irace-intro:playIntro', function()
    hasSeenIntro(function(hasSeen)
        if not hasSeen then
            Wait(1000)
            playIntroSequence()
        end
    end)
end)

-- Server-triggered intro event (force play for NEW characters - no check needed)
RegisterNetEvent('irace-intro:forcePlayIntro', function()
    Wait(1000)
    playIntroSequence()
end)

-- NUI Callback for skip button
RegisterNUICallback('skipIntro', function(_, cb)
    isIntroPlaying = false
    cb('ok')
end)

-- NUI Callback for next scene button
RegisterNUICallback('nextScene', function(_, cb)
    skipToNextScene = true
    cb('ok')
end)
