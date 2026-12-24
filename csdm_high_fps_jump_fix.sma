#include <amxmodx>
#include <engine>
#include <reapi>

#define PLUGIN  "[CSDM] FPS Jump Fix & Air Velocity Limit"
#define VERSION "1.4"
#define AUTHOR  "DadoDz & Assistant"

// cstrike/addons/amxmodx/configs/amxx.cfg
// csdm_air_maxspeed "300.0"        // Лимит скорости по XY. 0 отключает лимит.
// csdm_air_para_bypass "1"         // 1 — без лимита с парашютом, 0 — лимит действует.

new Float:g_flAirMaxSpeed;
new g_iParaBypass;
new g_pMapUseItem;
new g_iParachute[33];

public plugin_init()
{
    register_plugin(PLUGIN, VERSION, AUTHOR);

    bind_pcvar_float(create_cvar("csdm_air_maxspeed", "300.0", FCVAR_NONE,
        "Maximum horizontal air speed. 0 disables the cap.", true, 0.0),
        g_flAirMaxSpeed);

    bind_pcvar_num(create_cvar("csdm_air_para_bypass", "1", FCVAR_NONE,
        "Ignore the air speed cap while parachuting.", true, 0.0, true, 1.0),
        g_iParaBypass);

    RegisterHookChain(RG_CBasePlayer_Jump, "OnPlayerJump", false);
    RegisterHookChain(RG_CBasePlayer_PreThink, "OnPlayerPreThink", false);
}

public plugin_cfg()
{
    // К этому моменту Parachute+jump уже зарегистрировал свой квар.
    g_pMapUseItem = get_cvar_pointer("map_use_item");
}

public client_connect(id)
{
    g_iParachute[id] = 0;
}

public client_disconnected(id)
{
    g_iParachute[id] = 0;
}

// Parachute+jump 2.0 создаёт info_target с классом parachute,
// задаёт ему owner и aiment, а игроку при спуске задаёт гравитацию 0.1.
stock bool:IsParachuting(id)
{
    if (!g_pMapUseItem)
        return false;

    new mode = get_pcvar_num(g_pMapUseItem);
    if (mode != 1 && mode != 3)
        return false;

    if (Float:get_entvar(id, var_gravity) != 0.1)
        return false;

    // Не обходим все объекты каждый кадр. Повторно проверяем индекс,
    // так как движок может выдать его другому объекту после удаления.
    new ent = g_iParachute[id];
    if (!ent || !is_entity(ent) || !FClassnameIs(ent, "parachute")
        || get_entvar(ent, var_owner) != id)
    {
        ent = find_ent_by_owner(-1, "parachute", id);
        g_iParachute[id] = ent;
    }

    return (ent > 0 && get_entvar(ent, var_aiment) == id
        && get_entvar(ent, var_movetype) == MOVETYPE_FOLLOW);
}

public OnPlayerPreThink(id)
{
    if (!is_user_alive(id))
        return HC_CONTINUE;

    if (g_flAirMaxSpeed <= 0.0 || (get_entvar(id, var_flags) & FL_ONGROUND))
        return HC_CONTINUE;

    new Float:velocity[3];
    get_entvar(id, var_velocity, velocity);

    // Сохраняем условие из версии 1.3 для нулевой вертикальной скорости.
    if (velocity[2] == 0.0)
        return HC_CONTINUE;

    new Float:speedSq = velocity[0] * velocity[0] + velocity[1] * velocity[1];
    if (speedSq <= g_flAirMaxSpeed * g_flAirMaxSpeed)
        return HC_CONTINUE;

    // Само нажатие +use не освобождает от ограничения.
    new buttons = get_entvar(id, var_button);
    if (g_iParaBypass && (buttons & IN_USE) && velocity[2] < 0.0 && IsParachuting(id))
        return HC_CONTINUE;

    new Float:factor = g_flAirMaxSpeed / floatsqroot(speedSq);
    velocity[0] *= factor;
    velocity[1] *= factor;
    set_entvar(id, var_velocity, velocity);

    return HC_CONTINUE;
}

public OnPlayerJump(id)
{
    if (!is_user_alive(id) || !(get_entvar(id, var_flags) & FL_ONGROUND))
        return HC_CONTINUE;

    // На этом этапе PreThink уже вычислил новые нажатия за текущий кадр.
    // Если пробел зажали в воздухе, при посадке нового нажатия нет.
    // Сами кнопки не меняем, чтобы не мешать двойному прыжку.
    if (!(get_member(id, m_afButtonPressed) & IN_JUMP))
        return HC_CONTINUE;

    new Float:velocity[3];
    get_entvar(id, var_velocity, velocity);
    velocity[2] = 250.0;

    set_entvar(id, var_velocity, velocity);
    set_entvar(id, var_gaitsequence, 6);
    set_entvar(id, var_frame, 0.0);

    return HC_CONTINUE;
}
