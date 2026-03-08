fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'dr-logistics'
description 'Red de Distribución y Logística - DiversidadRP'
author 'DiversidadRP'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config/main.lua',
    'config/contracts.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/sv_company.lua',
    'server/sv_fleet.lua',
    'server/sv_contracts.lua',
    'server/sv_territory.lua',
}

client_scripts {
    'client/cl_main.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
}

dependencies {
    'ox_lib',
    'oxmysql',
    'qb-core',
    'qb-target',
}
