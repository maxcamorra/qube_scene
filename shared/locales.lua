Locales = {
    en = {
        menu_title = 'Scene Studio',
        menu_subtitle = 'Temporary RP scene tools',
        place_prop = 'Place prop',
        place_prop_desc = 'Pick and position a scene prop',
        create_text = 'Create 3D text',
        create_text_desc = 'Add temporary text in front of you',
        active_scenes = 'Active scenes',
        active_scenes_desc = 'Review or remove nearby scene items',
        clear_mine = 'Clear my scenes',
        clear_mine_desc = 'Remove your own scene items nearby',
        prop_menu_title = 'Scene Props',
        active_menu_title = 'Active Scene Items',
        text_dialog_title = 'New Scene Text',
        prop_dialog_title = 'Scene Duration',
        input_text = 'Text',
        input_duration = 'Duration in minutes',
        no_active_scenes = 'No active scene items nearby.',
        no_permission = 'You are not allowed to use scene tools.',
        cooldown = 'Please wait before creating another scene item.',
        max_reached = 'You reached the maximum amount of active scene items.',
        max_server_reached = 'The server reached the maximum amount of active scene items.',
        invalid_prop = 'This prop is not configured.',
        invalid_text = 'Please enter a shorter text.',
        invalid_distance = 'Move closer to the placement position.',
        created = 'Scene item created.',
        removed = 'Scene item removed.',
        clear_done = 'Removed %s scene item(s).',
        expired = 'Scene item expired.',
        placement_help = '[E] Place  [Arrow Left/Right] Rotate  [Backspace] Cancel',
        placement_cancelled = 'Placement cancelled.',
        model_failed = 'Could not load this prop model.',
        command_text_hint = 'Usage: /scene your temporary text',
        command_prop_hint = 'Usage: /sceneprop cone',
        minutes_suffix = '%sm',
        distance_suffix = '%sm away',
        owner_prefix = 'Owner',
        remove_scene = 'Remove scene item'
    },
    de = {
        menu_title = 'Scene Studio',
        menu_subtitle = 'Temporare RP-Szenenwerkzeuge',
        place_prop = 'Prop platzieren',
        place_prop_desc = 'Wahle und positioniere ein Szenen-Prop',
        create_text = '3D-Text erstellen',
        create_text_desc = 'Fuge temporaren Text vor dir ein',
        active_scenes = 'Aktive Szenen',
        active_scenes_desc = 'Nahe Szenen ansehen oder entfernen',
        clear_mine = 'Meine Szenen entfernen',
        clear_mine_desc = 'Entfernt deine eigenen Szenen in der Nahe',
        prop_menu_title = 'Szenen-Props',
        active_menu_title = 'Aktive Szenenobjekte',
        text_dialog_title = 'Neuer Szenen-Text',
        prop_dialog_title = 'Szenen-Dauer',
        input_text = 'Text',
        input_duration = 'Dauer in Minuten',
        no_active_scenes = 'Keine aktiven Szenenobjekte in der Nahe.',
        no_permission = 'Du darfst die Szenenwerkzeuge nicht benutzen.',
        cooldown = 'Bitte warte kurz, bevor du ein weiteres Szenenobjekt erstellst.',
        max_reached = 'Du hast die maximale Anzahl aktiver Szenenobjekte erreicht.',
        max_server_reached = 'Der Server hat die maximale Anzahl aktiver Szenenobjekte erreicht.',
        invalid_prop = 'Dieses Prop ist nicht konfiguriert.',
        invalid_text = 'Bitte gib einen kurzeren Text ein.',
        invalid_distance = 'Gehe naher an die Platzierungsposition.',
        created = 'Szenenobjekt erstellt.',
        removed = 'Szenenobjekt entfernt.',
        clear_done = '%s Szenenobjekt(e) entfernt.',
        expired = 'Szenenobjekt abgelaufen.',
        placement_help = '[E] Platzieren  [Pfeil links/rechts] Drehen  [Backspace] Abbrechen',
        placement_cancelled = 'Platzierung abgebrochen.',
        model_failed = 'Dieses Prop-Modell konnte nicht geladen werden.',
        command_text_hint = 'Nutzung: /scene dein temporarer Text',
        command_prop_hint = 'Nutzung: /sceneprop cone',
        minutes_suffix = '%sm',
        distance_suffix = '%sm entfernt',
        owner_prefix = 'Besitzer',
        remove_scene = 'Szenenobjekt entfernen'
    }
}

function QubeLocale(key, ...)
    local language = Config and Config.Locale or 'en'
    local dictionary = Locales[language] or Locales.en
    local value = dictionary[key] or Locales.en[key] or key

    if select('#', ...) > 0 then
        return string.format(value, ...)
    end

    return value
end
