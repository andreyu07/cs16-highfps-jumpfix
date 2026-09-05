/*
    Plugin: High FPS Jump Fix & Air Velocity Limit
    Version: 1.0

    Description:
    1. Fixes the ground slowdown ("stop") bug occurring at high FPS (100-1000 FPS),
       preserving classic CS 1.6 jump physics (as if running at 100 FPS).
    2. Disables auto-bhop (holding down jump) — jumping triggers only via single 
       button presses, keeping manual timing and strafe skill required.
    3. Caps horizontal velocity while airborne during dynamic flight, preventing 
       players from accelerating uncontrollably under high sv_airaccelerate settings.
*/

#include <amxmodx>
#include <reapi>

#define PLUGIN  "High FPS Jump Fix & Air Speed Limit"
#define VERSION "1.0"
#define AUTHOR  "!!br0ken!!"

// ==========================================
//                SETTINGS
// ==========================================
// Maximum allowed horizontal air speed (units/sec)
#define MAX_AIR_SPEED 300.0 

// Array tracking jump button state (prevents holding jump / auto-bhop)
new bool:g_bJumpPressed[33];

public plugin_init()
{
    register_plugin(PLUGIN, VERSION, AUTHOR);

    // Hook player jump and frame logic via ReAPI
    RegisterHookChain(RG_CBasePlayer_Jump, "OnPlayerJump", false);
    RegisterHookChain(RG_CBasePlayer_PreThink, "OnPlayerPreThink", false);
}

// Reset state on player connect and disconnect
public client_connect(id) g_bJumpPressed[id] = false;
public client_disconnected(id) g_bJumpPressed[id] = false;

/*
    Main player physics frame
    Handles resetting jump key state and enforcing air speed limits
*/
public OnPlayerPreThink(id)
{
    if (!is_user_alive(id))
        return HC_CONTINUE;

    new flags = get_entvar(id, var_flags);
    new button = get_entvar(id, var_button);

    // Reset lock once player releases the jump key
    if (!(button & IN_JUMP))
    {
        g_bJumpPressed[id] = false;
    }

    // Process airborne physics
    if (!(flags & FL_ONGROUND))
    {
        new Float:velocity[3];
        get_entvar(id, var_velocity, velocity);

        // velocity[2] != 0.0 ensures the player is actively rising or falling,
        // ignoring static elevation like moving platforms or ladders
        if (velocity[2] != 0.0)
        {
            // Calculate pure horizontal speed (XY vector)
            new Float:speed = floatsqroot(velocity[0] * velocity[0] + velocity[1] * velocity[1]);

            // If horizontal speed exceeds limit, scale down X and Y vectors proportionally
            if (speed > MAX_AIR_SPEED)
            {
                new Float:factor = MAX_AIR_SPEED / speed;
                velocity[0] *= factor;
                velocity[1] *= factor;

                set_entvar(id, var_velocity, velocity);
            }
        }
    }

    return HC_CONTINUE;
}

/*
    Hook triggered when a player attempts to jump
    Bypasses GoldSrc engine speed penalty on high FPS
*/
public OnPlayerJump(id)
{
    if (!is_user_alive(id))
        return HC_CONTINUE;

    // Block repeated execution while jump key is held down (disables auto-bhop)
    if (g_bJumpPressed[id])
        return HC_CONTINUE;

    // Trigger only if player is touching the ground at press time
    if (get_entvar(id, var_flags) & FL_ONGROUND)
    {
        // Register key press
        g_bJumpPressed[id] = true;

        new Float:velocity[3];
        get_entvar(id, var_velocity, velocity);

        // Directly apply standard jump vertical velocity (250.0)
        // Bypasses GoldSrc PM_PreventMegaBunnyspeed, preventing "stop" bug at 300+ FPS
        velocity[2] = 250.0;

        set_entvar(id, var_velocity, velocity);

        // Force correct jumping animation playback on player model
        set_entvar(id, var_gaitsequence, 6);
        set_entvar(id, var_frame, 0.0);
    }

    return HC_CONTINUE;
}
