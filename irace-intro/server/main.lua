--[[
    Project iRace - Server-Side Intro Tracking
    QBox Framework Compatible
    
    Tracks which players have already seen the intro cinematic.
    Uses QBox/QBCore player data to persist the intro_seen flag.
]]--

local QBX = exports['qbx_core']

-- Track intro seen status using player metadata
-- This uses ox_lib's callback system for QBox compatibility

lib.callback.register('irace-intro:hasSeenIntro', function(source)
    local player = QBX:GetPlayer(source)
    if not player then return true end -- If no player, skip intro

    -- Check player metadata for intro_seen flag
    local metadata = player.PlayerData.metadata
    if metadata and metadata['intro_seen'] then
        return true
    end

    return false
end)

-- Mark intro as seen
RegisterNetEvent('irace-intro:markAsSeen', function()
    local source = source
    local player = QBX:GetPlayer(source)
    if not player then return end

    -- Set metadata flag
    player.Functions.SetMetaData('intro_seen', true)
    
    print(('[irace-intro] Player %s (ID: %s) completed the intro cinematic'):format(
        player.PlayerData.charinfo.firstname .. ' ' .. player.PlayerData.charinfo.lastname,
        source
    ))
end)

-- Admin command to reset intro for a player
lib.addCommand('resetintro', {
    help = 'Reset intro cinematic for a player (admin only)',
    params = {
        { name = 'id', help = 'Player server ID', type = 'number', optional = false },
    },
    restricted = 'group.admin',
}, function(source, args)
    local targetId = args.id
    local targetPlayer = QBX:GetPlayer(targetId)
    
    if not targetPlayer then
        TriggerClientEvent('ox_lib:notify', source, {
            title = 'iRace Intro',
            description = 'Player not found',
            type = 'error',
        })
        return
    end

    targetPlayer.Functions.SetMetaData('intro_seen', false)
    
    TriggerClientEvent('ox_lib:notify', source, {
        title = 'iRace Intro',
        description = ('Intro reset for player %s'):format(targetId),
        type = 'success',
    })
end)

-- Command to replay intro for self (for testing)
lib.addCommand('testintro', {
    help = 'Replay the intro cinematic (admin only)',
    restricted = 'group.admin',
}, function(source)
    TriggerClientEvent('irace-intro:playIntro', source)
end)

-- The intro is now triggered client-side via metadata check
-- When player loads any character, client checks if intro_seen metadata exists
-- If not, it's a new character and intro plays automatically
