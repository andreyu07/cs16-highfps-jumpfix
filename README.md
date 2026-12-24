# High FPS Jump Fix for Counter-Strike 1.6

**Version 1.4.2** targets the brief slowdown players can feel when landing at high FPS. This server-side AMX Mod X plugin keeps jumps manual and lets admins set separate horizontal speed limits for normal jumps and parachute descents.

[Download the compiled plugin](https://raw.githubusercontent.com/andreyu07/cs16-highfps-jumpfix/main/csdm_high_fps_jump_fix.amxx) · [View the Pawn source](csdm_high_fps_jump_fix.sma)

## Why limit air speed?

Reducing the slowdown on landing lets players carry more momentum into the next jump. Without a cap, a skilled player can gain speed with each well-timed jump and air strafe. In GunGame, that can mean crossing an arena before opponents have time to react. The default **300 units/s** cap keeps manual bunny hopping and double jumps useful while limiting how much horizontal speed players can carry through the air.

On tall maps, a player can spend several seconds gaining speed by strafing under an open parachute. The separate **600 units/s** cap gives them room to steer and cover more ground while keeping long descents under control. For example, a player strafing at 500 units/s with an open parachute keeps that speed. Releasing **E** while still falling brings the player back to 300 units/s.

## Configuration

Add these defaults to `cstrike/addons/amxmodx/configs/amxx.cfg`. All three cvars can also be changed in the server console without recompiling.

```cfg
csdm_air_maxspeed "300.0"
csdm_air_para_bypass "1"
csdm_air_para_maxspeed "600.0"
```

| Cvar | Default | Effect |
| --- | ---: | --- |
| `csdm_air_maxspeed` | `300.0` | Normal horizontal air speed limit in units/s. Set to `0` to disable this limit. A separate parachute limit can still apply. |
| `csdm_air_para_bypass` | `1` | `1` selects the separate limit during a parachute descent. `0` applies the normal limit to everyone and ignores `csdm_air_para_maxspeed`. |
| `csdm_air_para_maxspeed` | `600.0` | Horizontal speed limit in units/s with an open parachute when bypass is `1`. Set to `0` for unlimited parachute speed. It does not change fall speed. |

**Upgrading from 1.4 or 1.4.1?** With `csdm_air_para_bypass "1"`, the new parachute limit defaults to 600 units/s even if your config only contains the two older cvars. To keep the previous unlimited parachute behavior, add `csdm_air_para_maxspeed "0"`.

### Example settings

| Desired behavior | `csdm_air_maxspeed` | `csdm_air_para_bypass` | `csdm_air_para_maxspeed` |
| --- | ---: | ---: | ---: |
| 300 normally, 600 with a parachute | 300 | 1 | 600 |
| 300 in both cases | 300 | 0 | Ignored |
| 300 normally, unlimited with a parachute | 300 | 1 | 0 |
| Jump fix only, both limits off | 0 | 0 | Ignored |

## How movement works

- A **fresh jump press on the ground** sets vertical speed to 250 units/s and preserves horizontal velocity at takeoff. If you press jump again in midair and hold it through landing, the plugin won’t give you an extra hop.
- While you rise or fall, the plugin scales the X and Y components together if your **horizontal speed** exceeds the active limit. This preserves direction and vertical speed. The limiter skips grounded players and frames with zero vertical speed.
- The **parachute limit** applies only while you descend with `+use` (default **E**) held and an open `parachute` entity attached to your player. Holding **E** alone keeps the normal limit. Releasing it restores that limit immediately during descent.

The plugin recognizes **Parachute+jump 2.0**. Keep your existing plugins for parachutes, double jumps and map restrictions. The jump fix and normal air speed limit work without them.

## Installation

Requires [AMX Mod X](https://www.amxmodx.org/) 1.9 or later with the Engine module, [ReGameDLL_CS](https://github.com/rehlds/ReGameDLL_CS) and [ReAPI](https://github.com/rehlds/ReAPI) 5.20 or later.

1. Copy [csdm_high_fps_jump_fix.amxx](csdm_high_fps_jump_fix.amxx) to `cstrike/addons/amxmodx/plugins/`, replacing the previous build. To compile it yourself, use the [Pawn source](csdm_high_fps_jump_fix.sma) with the ReAPI includes for your server.
2. List `csdm_high_fps_jump_fix.amxx` once in `cstrike/addons/amxmodx/configs/plugins.ini`. Disable any older copy installed under a different name.
3. Save your [configuration](#configuration) in `amxx.cfg`. If upgrading from 1.0, copy your old `MAX_AIR_SPEED` value to `csdm_air_maxspeed`.
4. Change the map or restart the server. Run `amxx plugins` in the server console and confirm that version `1.4.2` is running.

## License

[MIT](LICENSE)
