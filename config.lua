Config = {}

Config.Brand = {
    name = 'QubeCode Scene Studio',
    shortName = 'QubeScene'
}

Config.Locale = 'en' -- en, de
Config.Debug = false

-- auto, standalone, qbcore, qbox, esx
Config.Framework = 'auto'

Config.Commands = {
    menu = 'qscene',
    text = 'scene',
    prop = 'sceneprop',
    clear = 'sceneclear'
}

Config.Permissions = {
    -- For a public freebie demo you can set this to true.
    -- For RP servers, keep it false and use jobs or ACE permissions.
    allowEveryone = false,

    -- Add this to your server.cfg for staff:
    -- add_ace group.admin qubecode.scene allow
    ace = 'qubecode.scene',

    -- Optional moderator permission for removing scene items owned by other players.
    -- add_ace group.admin qubecode.scene.manage allow
    manageAce = 'qubecode.scene.manage',

    -- Minimum grade per job. Works with ESX, QBCore and Qbox style player data.
    jobs = {
        police = 0,
        sheriff = 0,
        ambulance = 0,
        mechanic = 0
    }
}

Config.Placement = {
    defaultDurationMinutes = 30,
    minDurationMinutes = 1,
    maxDurationMinutes = 180,
    maxOwnScenes = 16,
    maxServerScenes = 256,
    cooldownSeconds = 2,
    serverMaxDistance = 8.0,
    maxCoordinateAbs = 12000.0,
    previewDistance = 6.0,
    alignPropsToGround = true
}

Config.Cleanup = {
    expiredCheckSeconds = 30,
    clearOnDrop = true,
    defaultClearRadius = 25.0,
    maxClearRadius = 75.0
}

Config.Text = {
    maxLength = 90,
    drawDistance = 18.0,
    size = 0.34,
    font = 4,
    background = true,
    defaultZOffset = 0.45
}

Config.Props = {
    cone = {
        label = 'Traffic Cone',
        model = 'prop_roadcone02a',
        icon = 'triangle-exclamation'
    },
    barrier = {
        label = 'Work Barrier',
        model = 'prop_barrier_work05',
        icon = 'road'
    },
    arrow_barrier = {
        label = 'Arrow Barrier',
        model = 'prop_mp_arrow_barrier_01',
        icon = 'arrow-right'
    },
    flare = {
        label = 'Road Flare',
        model = 'prop_flare_01',
        icon = 'flame'
    },
    work_light = {
        label = 'Work Light',
        model = 'prop_worklight_03b',
        icon = 'lightbulb'
    },
    evidence_case = {
        label = 'Evidence Case',
        model = 'prop_ld_case_01',
        icon = 'briefcase'
    },
    road_sign = {
        label = 'Road Sign',
        model = 'prop_sign_road_03a',
        icon = 'sign-hanging'
    }
}

Config.PropOrder = {
    'cone',
    'barrier',
    'arrow_barrier',
    'flare',
    'work_light',
    'evidence_case',
    'road_sign'
}
