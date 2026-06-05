local scenes = {}
local spawnedProps = {}
local placementActive = false

local function notify(message, notifyType)
    lib.notify({
        title = Config.Brand.shortName,
        description = message,
        type = notifyType or 'inform'
    })
end

RegisterNetEvent('qube_scene:client:notify', notify)

local function round(value, decimals)
    local multiplier = 10 ^ (decimals or 2)
    return math.floor((value * multiplier) + 0.5) / multiplier
end

local function packCoords(coords)
    return {
        x = round(coords.x, 3),
        y = round(coords.y, 3),
        z = round(coords.z, 3)
    }
end

local function sceneVector(scene)
    return vector3(scene.coords.x, scene.coords.y, scene.coords.z)
end

local function loadModel(model)
    local hash = GetHashKey(model)

    if not IsModelInCdimage(hash) or not IsModelValid(hash) then
        return nil
    end

    RequestModel(hash)

    local timeout = GetGameTimer() + 5000

    while not HasModelLoaded(hash) do
        Wait(10)

        if GetGameTimer() > timeout then
            return nil
        end
    end

    return hash
end

local function deleteProp(sceneId)
    local entity = spawnedProps[sceneId]

    if entity and DoesEntityExist(entity) then
        DeleteEntity(entity)
    end

    spawnedProps[sceneId] = nil
end

local function spawnProp(scene)
    deleteProp(scene.id)

    local hash = loadModel(scene.model)

    if not hash then
        return
    end

    local coords = sceneVector(scene)
    local entity = CreateObject(hash, coords.x, coords.y, coords.z, false, false, false)

    SetEntityHeading(entity, scene.heading or 0.0)
    FreezeEntityPosition(entity, true)
    SetEntityCollision(entity, true, true)
    SetEntityAsMissionEntity(entity, true, true)

    if Config.Placement.alignPropsToGround then
        PlaceObjectOnGroundProperly(entity)
    end

    spawnedProps[scene.id] = entity
    SetModelAsNoLongerNeeded(hash)
end

RegisterNetEvent('qube_scene:client:addScene', function(scene)
    scenes[scene.id] = scene

    if scene.type == 'prop' then
        spawnProp(scene)
    end
end)

RegisterNetEvent('qube_scene:client:removeScene', function(sceneId, reason)
    scenes[sceneId] = nil
    deleteProp(sceneId)

    if reason == 'expired' then
        notify(QubeLocale('expired'), 'inform')
    end
end)

RegisterNetEvent('qube_scene:client:syncScenes', function(serverScenes)
    for sceneId in pairs(spawnedProps) do
        deleteProp(sceneId)
    end

    scenes = serverScenes or {}

    for _, scene in pairs(scenes) do
        if scene.type == 'prop' then
            spawnProp(scene)
        end
    end
end)

local function rotationToDirection(rotation)
    local adjustedRotation = {
        x = (math.pi / 180) * rotation.x,
        y = (math.pi / 180) * rotation.y,
        z = (math.pi / 180) * rotation.z
    }

    return vector3(
        -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        math.sin(adjustedRotation.x)
    )
end

local function raycastFromCamera(distance)
    local cameraCoords = GetGameplayCamCoord()
    local cameraRotation = GetGameplayCamRot(2)
    local direction = rotationToDirection(cameraRotation)
    local destination = cameraCoords + (direction * distance)
    local rayHandle = StartShapeTestRay(
        cameraCoords.x,
        cameraCoords.y,
        cameraCoords.z,
        destination.x,
        destination.y,
        destination.z,
        -1,
        PlayerPedId(),
        0
    )
    local _, hit, endCoords = GetShapeTestResult(rayHandle)

    if hit == 1 then
        return endCoords
    end

    return destination
end

local function getTextCoords()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local forward = GetEntityForwardVector(ped)

    return coords + (forward * 1.35) + vector3(0.0, 0.0, Config.Text.defaultZOffset)
end

local function askDuration(title)
    local input = lib.inputDialog(title, {
        {
            type = 'number',
            label = QubeLocale('input_duration'),
            default = Config.Placement.defaultDurationMinutes,
            min = Config.Placement.minDurationMinutes,
            max = Config.Placement.maxDurationMinutes,
            required = true
        }
    })

    if not input then
        return nil
    end

    return input[1]
end

local function startPropPlacement(key, duration)
    if placementActive then
        return
    end

    local prop = Config.Props[key]

    if not prop then
        notify(QubeLocale('invalid_prop'), 'error')
        return
    end

    local hash = loadModel(prop.model)

    if not hash then
        notify(QubeLocale('model_failed'), 'error')
        return
    end

    placementActive = true

    local heading = GetEntityHeading(PlayerPedId())
    local startCoords = raycastFromCamera(Config.Placement.previewDistance)
    local preview = CreateObject(hash, startCoords.x, startCoords.y, startCoords.z, false, false, false)

    SetEntityAlpha(preview, 170, false)
    SetEntityCollision(preview, false, false)
    FreezeEntityPosition(preview, true)
    SetEntityHeading(preview, heading)
    lib.showTextUI(QubeLocale('placement_help'))

    CreateThread(function()
        while placementActive do
            Wait(0)

            local coords = raycastFromCamera(Config.Placement.previewDistance)

            SetEntityCoordsNoOffset(preview, coords.x, coords.y, coords.z, false, false, false)
            SetEntityHeading(preview, heading)

            if Config.Placement.alignPropsToGround then
                PlaceObjectOnGroundProperly(preview)
            end

            if IsControlPressed(0, 174) then
                heading = heading - 1.5
            elseif IsControlPressed(0, 175) then
                heading = heading + 1.5
            end

            if IsControlJustReleased(0, 38) then
                local placedCoords = GetEntityCoords(preview)

                DeleteEntity(preview)
                lib.hideTextUI()
                placementActive = false
                TriggerServerEvent(
                    'qube_scene:server:createProp',
                    key,
                    packCoords(placedCoords),
                    heading,
                    duration or Config.Placement.defaultDurationMinutes
                )
            elseif IsControlJustReleased(0, 177) then
                DeleteEntity(preview)
                lib.hideTextUI()
                placementActive = false
                notify(QubeLocale('placement_cancelled'), 'inform')
            end
        end

        if DoesEntityExist(preview) then
            DeleteEntity(preview)
        end

        SetModelAsNoLongerNeeded(hash)
    end)
end

local function openPropMenu()
    local options = {}

    for _, key in ipairs(Config.PropOrder) do
        local prop = Config.Props[key]

        if prop then
            options[#options + 1] = {
                title = prop.label,
                icon = prop.icon,
                onSelect = function()
                    local duration = askDuration(prop.label)

                    if duration then
                        startPropPlacement(key, duration)
                    end
                end
            }
        end
    end

    lib.registerContext({
        id = 'qube_scene_props',
        title = QubeLocale('prop_menu_title'),
        menu = 'qube_scene_main',
        options = options
    })

    lib.showContext('qube_scene_props')
end

local function createText(text, duration)
    text = text and text:gsub('[\r\n\t]', ' '):gsub('%s+', ' ')
    text = text and text:match('^%s*(.-)%s*$')

    if not text or text == '' or #text > Config.Text.maxLength then
        notify(QubeLocale('invalid_text'), 'error')
        return
    end

    TriggerServerEvent(
        'qube_scene:server:createText',
        text,
        packCoords(getTextCoords()),
        duration or Config.Placement.defaultDurationMinutes
    )
end

local function openTextDialog()
    local input = lib.inputDialog(QubeLocale('text_dialog_title'), {
        {
            type = 'input',
            label = QubeLocale('input_text'),
            required = true,
            min = 1,
            max = Config.Text.maxLength
        },
        {
            type = 'number',
            label = QubeLocale('input_duration'),
            default = Config.Placement.defaultDurationMinutes,
            min = Config.Placement.minDurationMinutes,
            max = Config.Placement.maxDurationMinutes,
            required = true
        }
    })

    if not input then
        return
    end

    createText(input[1], input[2])
end

local function openActiveScenes()
    local playerCoords = GetEntityCoords(PlayerPedId())
    local options = {}

    for sceneId, scene in pairs(scenes) do
        local distance = #(playerCoords - sceneVector(scene))

        if distance <= Config.Cleanup.maxClearRadius then
            local title = scene.label or scene.text or ('#' .. sceneId)

            options[#options + 1] = {
                title = title,
                description = ('%s: %s | %s'):format(
                    QubeLocale('owner_prefix'),
                    scene.ownerName or 'Unknown',
                    QubeLocale('distance_suffix', math.floor(distance))
                ),
                icon = scene.type == 'text' and 'font' or 'box',
                onSelect = function()
                    TriggerServerEvent('qube_scene:server:removeScene', sceneId)
                end
            }
        end
    end

    if #options == 0 then
        options[#options + 1] = {
            title = QubeLocale('no_active_scenes'),
            disabled = true
        }
    end

    lib.registerContext({
        id = 'qube_scene_active',
        title = QubeLocale('active_menu_title'),
        menu = 'qube_scene_main',
        options = options
    })

    lib.showContext('qube_scene_active')
end

local function openMainMenu()
    lib.registerContext({
        id = 'qube_scene_main',
        title = QubeLocale('menu_title'),
        options = {
            {
                title = QubeLocale('place_prop'),
                description = QubeLocale('place_prop_desc'),
                icon = 'box',
                onSelect = openPropMenu
            },
            {
                title = QubeLocale('create_text'),
                description = QubeLocale('create_text_desc'),
                icon = 'font',
                onSelect = openTextDialog
            },
            {
                title = QubeLocale('active_scenes'),
                description = QubeLocale('active_scenes_desc'),
                icon = 'list',
                onSelect = openActiveScenes
            },
            {
                title = QubeLocale('clear_mine'),
                description = QubeLocale('clear_mine_desc'),
                icon = 'trash',
                onSelect = function()
                    TriggerServerEvent('qube_scene:server:clearMine', Config.Cleanup.defaultClearRadius)
                end
            }
        }
    })

    lib.showContext('qube_scene_main')
end

local function drawText3d(coords, text)
    local onScreen, screenX, screenY = World3dToScreen2d(coords.x, coords.y, coords.z)

    if not onScreen then
        return
    end

    SetTextScale(Config.Text.size, Config.Text.size)
    SetTextFont(Config.Text.font)
    SetTextProportional(true)
    SetTextColour(255, 255, 255, 235)
    SetTextCentre(true)
    SetTextOutline()

    if Config.Text.background then
        local factor = math.min(#text / 370, 0.22)
        DrawRect(screenX, screenY + 0.012, 0.018 + factor, 0.033, 12, 16, 24, 145)
    end

    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(screenX, screenY)
end

RegisterCommand(Config.Commands.menu, openMainMenu, false)

RegisterCommand(Config.Commands.text, function(_, args)
    if #args == 0 then
        notify(QubeLocale('command_text_hint'), 'inform')
        openTextDialog()
        return
    end

    createText(table.concat(args, ' '), Config.Placement.defaultDurationMinutes)
end, false)

RegisterCommand(Config.Commands.prop, function(_, args)
    local key = args[1]

    if not key then
        notify(QubeLocale('command_prop_hint'), 'inform')
        openPropMenu()
        return
    end

    startPropPlacement(key, tonumber(args[2]) or Config.Placement.defaultDurationMinutes)
end, false)

RegisterCommand(Config.Commands.clear, function(_, args)
    TriggerServerEvent(
        'qube_scene:server:clearMine',
        tonumber(args[1]) or Config.Cleanup.defaultClearRadius
    )
end, false)

CreateThread(function()
    TriggerServerEvent('qube_scene:server:requestSync')

    while true do
        local waitTime = 1000
        local playerCoords = GetEntityCoords(PlayerPedId())

        for _, scene in pairs(scenes) do
            if scene.type == 'text' then
                local coords = sceneVector(scene)
                local distance = #(playerCoords - coords)

                if distance <= Config.Text.drawDistance then
                    waitTime = 0
                    drawText3d(coords, scene.text)
                end
            end
        end

        Wait(waitTime)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    if placementActive then
        lib.hideTextUI()
    end

    for sceneId in pairs(spawnedProps) do
        deleteProp(sceneId)
    end
end)
