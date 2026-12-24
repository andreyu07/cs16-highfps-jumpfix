# High FPS Jump Fix for Counter-Strike 1.6

This server-side AMX Mod X plugin was built to address the brief slowdown some players feel when landing at high FPS. It sets vertical speed to **250 units/s** on takeoff and leaves horizontal speed unchanged at that point. An optional cap limits horizontal speed in the air.

**Version 1.4** keeps jumps manual. If you press jump again in midair and hold it through landing, the plugin won't give you an extra hop. Release the key and press it again on the ground to jump.

## Upgrading from 1.0

Both versions use the same filename. **Check `#define VERSION` in the [Pawn source](csdm_high_fps_jump_fix.sma) before installing.** If it reads `1.0`, the build still uses the original limit and does not support the 1.4 cvars or parachute bypass.

| Version | Name shown by the plugin | Air speed configuration |
| --- | --- | --- |
| 1.0 | High FPS Jump Fix & Air Speed Limit | Edit `MAX_AIR_SPEED` and recompile |
| 1.4 | [CSDM] FPS Jump Fix & Air Velocity Limit | Change the two cvars in `amxx.cfg` |

If you customized the old limit, copy that value to `csdm_air_maxspeed` when you upgrade. Load only one copy of the plugin.

## Installing version 1.4

Version 1.4 requires [AMX Mod X](https://www.amxmodx.org/) 1.9 or later with the Engine module, [ReGameDLL_CS](https://github.com/rehlds/ReGameDLL_CS) and [ReAPI](https://github.com/rehlds/ReAPI) 5.20 or later.

1. Use [csdm_high_fps_jump_fix.amxx](csdm_high_fps_jump_fix.amxx) from a 1.4 revision, or compile the 1.4 [source](csdm_high_fps_jump_fix.sma) with the ReAPI include files for your server. Copy the resulting file to `cstrike/addons/amxmodx/plugins/`.
2. Make sure `cstrike/addons/amxmodx/configs/plugins.ini` contains a single line for `csdm_high_fps_jump_fix.amxx`.
3. Save the settings below in `cstrike/addons/amxmodx/configs/amxx.cfg`.
4. Change the map or restart the server. Run `amxx plugins` and check that version `1.4` is running.

## Configuration

Use these defaults in `amxx.cfg` for version 1.4.

```cfg
csdm_air_maxspeed "300.0"
csdm_air_para_bypass "1"
```

| Cvar | Effect |
| --- | --- |
| `csdm_air_maxspeed` | Maximum horizontal speed in units/s while rising or falling. Set to `0` to keep the jump fix with no air speed cap. |
| `csdm_air_para_bypass` | `1` suspends the cap while a compatible parachute is open. `0` keeps the cap active during parachute descents. |

The cap scales horizontal velocity without changing direction or vertical speed. It skips players on the ground and frames where vertical speed is zero. Changes to either cvar take effect without recompiling.

### Parachute compatibility

The optional bypass supports **Parachute+jump 2.0**. The player must be descending and holding `+use` (default **E**). The plugin also checks that `map_use_item` is `1` or `3`, player gravity is `0.1`, and a `parachute` entity belongs to and follows that player.

Holding **E** alone won't bypass the cap. Releasing it restores the cap while the player is still falling. This plugin leaves double jumps and map restrictions to other plugins.

## License

[MIT](LICENSE)
