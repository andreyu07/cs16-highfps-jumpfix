# High FPS Jump Fix & Air Velocity Limit for CS 1.6

An AMX Mod X plugin for Counter-Strike 1.6 (ReAPI) that fixes the GoldSrc engine ground slowdown ("stop") bug occurring at high FPS (100–1000 FPS) while maintaining classic jump mechanics and skill requirements.

## 📌 Problem & Solution

* **The Problem:** In GoldSrc (CS 1.6), running at high FPS (`fps_max 300+`) causes the engine's `PM_PreventMegaBunnyspeed` function to trigger more frequently upon landing. This aggressively cuts horizontal velocity, making bunnyhopping or single jumps feel heavy and "sticky".
* **The Solution:** This plugin bypasses the engine penalty by setting vertical velocity directly upon ground contact. It removes the high-FPS slowdown, disables automatic jump holding (no auto-bhop), and caps maximum air speed to prevent players from over-accelerating under high `sv_airaccelerate` configurations.

---

## ✨ Features

* **High FPS Fix:** Smooth, non-sticky jumps at any FPS rate (100 to 1000 FPS).
* **No Auto-Bhop:** Holding down the jump key will not continuously hop. Players must manually time their jump presses and strafes.
* **Air Velocity Cap:** Caps horizontal airborne speed (configurable via `#define MAX_AIR_SPEED`), keeping high `sv_airaccelerate` settings balanced.
* **Lightweight:** Written with ReAPI for maximum server performance and minimal hook overhead.

---

## 🛠️ Requirements

* [AMX Mod X 1.9.0](https://www.amxmodx.org/) or higher
* [ReAPI Module](https://github.com/s1lentq/reapi)

---

## 📥 Installation

1. Download the source file `high_fps_jump_fix.sma`.
2. Compile it locally or using an online AMX Mod X compiler with ReAPI headers.
3. Move `high_fps_jump_fix.amxx` to your server's `cstrike/addons/amxmodx/plugins/` directory.
4. Open `cstrike/addons/amxmodx/configs/plugins.ini` and add:
   ```text
   high_fps_jump_fix.amxx
   ```
5. Restart your server or change the map.

---

## ⚙️ Configuration

You can adjust the maximum air speed limit directly in the source code before compiling:

```pawn
// Maximum allowed horizontal air speed (units/sec)
#define MAX_AIR_SPEED 300.0
```

