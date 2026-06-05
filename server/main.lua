local frameworkName = QubeFramework.detect()
local QBCore = nil
local ESX = nil

local scenes = {}
local cooldowns = {}
local nextSceneId = 0

local function initFramework()
    if frameworkName == 'qbcore' and GetResourceState('qb-core') == 'started' then
        local success, coreObject = pcall(function()
            return exports['qb-core']:GetCoreObject()
        end)

        if success then
            QBCore = coreObject
        end
    elseif frameworkName == 'qbox' and GetResourceState('qbx_core') == 'started' then
        QubeFramework.debug('Using qbx_core exports for job checks')
    elseif frameworkName == 'esx' and GetResourceState('es_extended') == 'started' then
        local success, sharedObject = pcall(function()
            return exports.es_extended:getSharedObject()
        end)

        if success then
            ESX = sharedObject
        else
            TriggerEvent('esx:getSharedObject', function(object)
                ESX = object
            end)
        end
    end

    QubeFramework.debug('Detected framework: %s', frameworkName)
end

local function notify(source, message, notifyType)
    TriggerClientEvent('qube_scene:client:notify', source, message, notifyType or 'inform')
end

local function isFiniteNumber(value)
    return type(value) == 'number' and value == value and value ~= math.huge and value ~= -math.huge
end

local function clamp(value, minimum, maximum)
    value = tonumber(value) or minimum

    if not isFiniteNumber(value) then
        return minimum
    end

    if value < minimum then
        return minimum
    end

    if value > maximum then
        return maximum
    end

    return value
end

local function sanitizeText(text)
    if type(text) ~= 'string' then
        return nil
    end

    text = text:gsub('[\r\n\t]', ' '):gsub('%s+', ' ')
    text = text:match('^%s*(.-)%s*$')

    if text == '' or #text > Config.Text.maxLength then
        return nil
    end

    return text
end

local function normalizeCoords(coords)
    if type(coords) ~= 'table' then
        return nil
    end

    local x = tonumber(coords.x)
    local y = tonumber(coords.y)
    local z = tonumber(coords.z)

    if not isFiniteNumber(x) or not isFiniteNumber(y) or not isFiniteNumber(z) then
        return nil
    end

    local maxCoordinateAbs = Config.Placement.maxCoordinateAbs or 12000.0

    if math.abs(x) > maxCoordinateAbs or math.abs(y) > maxCoordinateAbs or math.abs(z) > maxCoordinateAbs then
        return nil
    end

    return {
        x = x + 0.0,
        y = y + 0.0,
        z = z + 0.0
    }
end

local function distanceBetween(first, second)
    local dx = first.x - second.x
    local dy = first.y - second.y
    local dz = first.z - second.z

    return math.sqrt((dx * dx) + (dy * dy) + (dz * dz))
end

local function getServerPlayerCoords(source)
    local ped = GetPlayerPed(source)

    if ped == 0 then
        return nil
    end

    local coords = GetEntityCoords(ped)

    return {
        x = coords.x,
        y = coords.y,
        z = coords.z
    }
end

local function getPlayerJob(source)
    if frameworkName == 'qbcore' and QBCore then
        local player = QBCore.Functions.GetPlayer(source)
        local job = player and player.PlayerData and player.PlayerData.job

        if not job then
            return nil, 0
        end

        local grade = job.grade

        if type(grade) == 'table' then
            grade = grade.level or grade.grade or 0
        end

        return job.name, tonumber(grade) or 0
    end

    if frameworkName == 'qbox' and GetResourceState('qbx_core') == 'started' then
        local success, player = pcall(function()
            return exports.qbx_core:GetPlayer(source)
        end)

        if success and player and player.PlayerData and player.PlayerData.job then
            local job = player.PlayerData.job
            local grade = job.grade

            if type(grade) == 'table' then
                grade = grade.level or grade.grade or 0
            end

            return job.name, tonumber(grade) or 0
        end
    end

    if frameworkName == 'esx' and ESX then
        local player = ESX.GetPlayerFromId(source)
        local job = player and player.getJob and player.getJob()

        if job then
            return job.name, tonumber(job.grade) or 0
        end
    end

    return nil, 0
end

local function hasPermission(source)
    if source == 0 or Config.Permissions.allowEveryone then
        return true
    end

    if Config.Permissions.ace and IsPlayerAceAllowed(source, Config.Permissions.ace) then
        return true
    end

    local jobName, grade = getPlayerJob(source)
    local requiredGrade = jobName and Config.Permissions.jobs[jobName]

    if requiredGrade ~= nil and grade >= requiredGrade then
        return true
    end

    return false
end

local function hasManagePermission(source)
    if source == 0 then
        return true
    end

    return Config.Permissions.manageAce and IsPlayerAceAllowed(source, Config.Permissions.manageAce)
end

local function isOnCooldown(source)
    local now = os.time()
    local availableAt = cooldowns[source] or 0

    if availableAt > now then
        return true
    end

    return false
end

local function setCooldown(source)
    cooldowns[source] = os.time() + Config.Placement.cooldownSeconds
end

local function countOwnScenes(source)
    local amount = 0

    for _, scene in pairs(scenes) do
        if scene.owner == source then
            amount = amount + 1
        end
    end

    return amount
end

local function countServerScenes()
    local amount = 0

    for _ in pairs(scenes) do
        amount = amount + 1
    end

    return amount
end

local function validateCreate(source, coords)
    if not hasPermission(source) then
        notify(source, QubeLocale('no_permission'), 'error')
        return false
    end

    if isOnCooldown(source) then
        notify(source, QubeLocale('cooldown'), 'error')
        return false
    end

    if countOwnScenes(source) >= Config.Placement.maxOwnScenes then
        notify(source, QubeLocale('max_reached'), 'error')
        return false
    end

    local maxServerScenes = Config.Placement.maxServerScenes or 256

    if maxServerScenes > 0 and countServerScenes() >= maxServerScenes then
        notify(source, QubeLocale('max_server_reached'), 'error')
        return false
    end

    local playerCoords = getServerPlayerCoords(source)

    if not playerCoords or distanceBetween(playerCoords, coords) > Config.Placement.serverMaxDistance then
        notify(source, QubeLocale('invalid_distance'), 'error')
        return false
    end

    setCooldown(source)
    return true
end

local function normalizeHeading(heading)
    heading = tonumber(heading) or 0.0

    if not isFiniteNumber(heading) then
        return 0.0
    end

    heading = heading % 360.0

    if heading < 0 then
        heading = heading + 360.0
    end

    return heading
end

local function broadcastScene(scene)
    TriggerClientEvent('qube_scene:client:addScene', -1, scene)
end

local function removeScene(sceneId, reason)
    local scene = scenes[sceneId]

    if not scene then
        return false
    end

    scenes[sceneId] = nil
    TriggerClientEvent('qube_scene:client:removeScene', -1, sceneId, reason or 'removed')
    return true
end

local function createScene(source, data)
    nextSceneId = nextSceneId + 1

    local duration = clamp(
        data.duration,
        Config.Placement.minDurationMinutes,
        Config.Placement.maxDurationMinutes
    )

    local scene = {
        id = nextSceneId,
        type = data.type,
        owner = source,
        ownerName = GetPlayerName(source) or ('ID %s'):format(source),
        createdAt = os.time(),
        expiresAt = os.time() + (duration * 60),
        duration = duration,
        coords = data.coords,
        heading = data.heading or 0.0,
        key = data.key,
        label = data.label,
        model = data.model,
        text = data.text
    }

    scenes[scene.id] = scene
    broadcastScene(scene)
    notify(source, QubeLocale('created'), 'success')
end

RegisterNetEvent('qube_scene:server:requestSync', function()
    TriggerClientEvent('qube_scene:client:syncScenes', source, scenes)
end)

RegisterNetEvent('qube_scene:server:createProp', function(key, coords, heading, duration)
    local source = source
    local prop = Config.Props[key]
    local normalizedCoords = normalizeCoords(coords)

    if not prop then
        notify(source, QubeLocale('invalid_prop'), 'error')
        return
    end

    if not normalizedCoords or not validateCreate(source, normalizedCoords) then
        return
    end

    createScene(source, {
        type = 'prop',
        key = key,
        label = prop.label,
        model = prop.model,
        coords = normalizedCoords,
        heading = normalizeHeading(heading),
        duration = duration
    })
end)

RegisterNetEvent('qube_scene:server:createText', function(text, coords, duration)
    local source = source
    local normalizedText = sanitizeText(text)
    local normalizedCoords = normalizeCoords(coords)

    if not normalizedText then
        notify(source, QubeLocale('invalid_text'), 'error')
        return
    end

    if not normalizedCoords or not validateCreate(source, normalizedCoords) then
        return
    end

    createScene(source, {
        type = 'text',
        label = normalizedText,
        text = normalizedText,
        coords = normalizedCoords,
        duration = duration
    })
end)

RegisterNetEvent('qube_scene:server:removeScene', function(sceneId)
    local source = source
    sceneId = tonumber(sceneId)

    if not sceneId or not scenes[sceneId] then
        return
    end

    local scene = scenes[sceneId]

    if scene.owner ~= source and not hasManagePermission(source) then
        notify(source, QubeLocale('no_permission'), 'error')
        return
    end

    if removeScene(sceneId) then
        notify(source, QubeLocale('removed'), 'success')
    end
end)

RegisterNetEvent('qube_scene:server:clearMine', function(radius)
    local source = source

    if not hasPermission(source) then
        notify(source, QubeLocale('no_permission'), 'error')
        return
    end

    radius = clamp(radius, 1.0, Config.Cleanup.maxClearRadius)

    local playerCoords = getServerPlayerCoords(source)

    if not playerCoords then
        return
    end

    local removed = 0
    local toRemove = {}

    for sceneId, scene in pairs(scenes) do
        if scene.owner == source and distanceBetween(playerCoords, scene.coords) <= radius then
            toRemove[#toRemove + 1] = sceneId
        end
    end

    for _, sceneId in ipairs(toRemove) do
        if removeScene(sceneId, 'removed') then
            removed = removed + 1
        end
    end

    notify(source, QubeLocale('clear_done', removed), 'success')
end)

AddEventHandler('playerDropped', function()
    if not Config.Cleanup.clearOnDrop then
        return
    end

    local source = source
    local toRemove = {}

    for sceneId, scene in pairs(scenes) do
        if scene.owner == source then
            toRemove[#toRemove + 1] = sceneId
        end
    end

    for _, sceneId in ipairs(toRemove) do
        removeScene(sceneId, 'removed')
    end

    cooldowns[source] = nil
end)

CreateThread(function()
    initFramework()

    while true do
        Wait(Config.Cleanup.expiredCheckSeconds * 1000)

        local now = os.time()
        local expired = {}

        for sceneId, scene in pairs(scenes) do
            if scene.expiresAt <= now then
                expired[#expired + 1] = sceneId
            end
        end

        for _, sceneId in ipairs(expired) do
            removeScene(sceneId, 'expired')
        end
    end
end)
