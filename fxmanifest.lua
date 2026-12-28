fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Midnight'
description 'Midnight Loading Screen'
version '1.0.9'

dependency 'midnight_bridge'

loadscreen 'web/index.html'
loadscreen_cursor 'yes'
loadscreen_manual_shutdown 'yes'

ui_page 'web/cover.html'

client_script 'client/client.lua'

exports {
    'Handoff',
    'IsHandoverComplete',
}
server_scripts {
    '@midnight_bridge/import.lua',
    'config.lua',
    'server/version_check.lua',
    'server/server.lua',
}

files {
    'web/index.html',
    'web/cover.html',
    'web/style.css',
    'web/script.js',
    'web/config.js',
    'web/designs/*.css',
    'web/sound/*.mp3',
    'web/sound/*.mp4',
}
