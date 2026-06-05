QubeFramework = {}

function QubeFramework.detect()
    local configured = string.lower(Config.Framework or 'auto')

    if configured ~= 'auto' then
        return configured
    end

    if GetResourceState('qbx_core') == 'started' then
        return 'qbox'
    end

    if GetResourceState('qb-core') == 'started' then
        return 'qbcore'
    end

    if GetResourceState('es_extended') == 'started' then
        return 'esx'
    end

    return 'standalone'
end

function QubeFramework.debug(message, ...)
    if not Config.Debug then
        return
    end

    print(('[%s] %s'):format(Config.Brand.shortName, message:format(...)))
end
