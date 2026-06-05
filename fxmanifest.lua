fx_version 'cerulean'
game 'gta5'

author 'QubeCode'
description 'QubeCode Scene Studio Free - temporary RP scene props and 3D text for FiveM servers.'
version '0.1.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/locales.lua',
    'shared/framework.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'ox_lib'
}
