# QubeCode Scene Studio Free

Temporary RP scene tools for FiveM servers. Place cones, barriers, flares, work lights, evidence cases, road signs and short 3D scene text with server-side permissions, cooldowns and automatic cleanup.

This is designed as the first public QubeCode free resource: small, useful, polished and easy to extend into police, EMS, mechanic, dispatch or evidence systems.

## Features

- Temporary local scene props synced to all players
- Temporary 3D scene text
- `ox_lib` context menus, input dialogs, text UI and notifications
- Standalone, ESX, QBCore and Qbox job permission support
- ACE permission support
- Server-side prop whitelist, distance checks, cooldowns, per-player limits and global scene limit
- Automatic expiry cleanup
- English and German locales
- No database required

## Dependencies

- `ox_lib`

## Tested

- FXServer artifact `30707`
- Game build `3570`
- `ox_lib` `v3.37.0`
- Standalone local server

## Cfx.re Release Thread

https://forum.cfx.re/t/free-qubecode-scene-studio-temporary-rp-props-3d-text/5408380

## Installation

1. Put `qube_scene` into your server resources folder.
2. Make sure your framework core, if used, and `ox_lib` start before this resource.
3. Add this to your `server.cfg`:

```cfg
# ensure es_extended / qb-core / qbx_core first, if your server uses one
ensure ox_lib
ensure qube_scene
```

4. Configure permissions in `config.lua`.

For basic staff access via ACE:

```cfg
add_ace group.admin qubecode.scene allow
```

For moderator access to remove other players' scene items:

```cfg
add_ace group.admin qubecode.scene.manage allow
```

For job access, edit:

```lua
Config.Permissions.jobs = {
    police = 0,
    sheriff = 0,
    ambulance = 0,
    mechanic = 0
}
```

## Commands

- `/qscene` opens the main Scene Studio menu.
- `/scene your text here` creates 3D scene text in front of you.
- `/sceneprop cone` starts placement for a configured prop. Use `E` to place, arrow left/right to rotate and Backspace to cancel.
- `/sceneclear` clears your nearby scene items.

## Prop Keys

- `cone`
- `barrier`
- `arrow_barrier`
- `flare`
- `work_light`
- `evidence_case`
- `road_sign`

## Configuration Notes

Set `Config.Locale = 'de'` for German text.

By default, placement is permission-gated through jobs or ACE. Set `Config.Permissions.allowEveryone = true` only for testing or public sandbox servers.

Scene props are spawned as local client objects from server-approved scene data. That keeps the resource light and avoids unnecessary networked entity ownership issues.

Important limits:

```lua
Config.Placement.maxOwnScenes = 16
Config.Placement.maxServerScenes = 256
Config.Placement.serverMaxDistance = 8.0
Config.Cleanup.clearOnDrop = true
```

## Release Checklist

- Test `/qscene`
- Test `/scene testtext`
- Test every configured prop key with `/sceneprop key`
- Test `/sceneclear`
- Test late join sync with a second player
- Test job permissions on your framework, if used

## Roadmap Ideas

- Prop templates per department
- Discord logging
- Persistent incident scenes
- Evidence markers with IDs
- Dispatch and MDT integration
- Paid "Incident Suite Pro" upgrade path

## Credits

Made by QubeCode.

## License

See `LICENSE.md`.
