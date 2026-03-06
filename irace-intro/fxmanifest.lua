fx_version 'cerulean'
game 'gta5'

description 'Project iRace - Intro Cinematic Sequence'
author 'Project iRace'
version '1.0.0'

-- QBox / ox_lib dependency
shared_scripts {
    '@ox_lib/init.lua',
}

client_scripts {
    'config.lua',
    'client/main.lua',
}

server_scripts {
    'server/main.lua',
}

ui_page 'nui/index.html'

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js',
    'nui/audio/*.mp3',
    'nui/audio/*.ogg',
    'nui/audio/*.wav',
    'audio/*.mp3',
    'audio/*.ogg',
    'audio/*.wav',
}

lua54 'yes'
