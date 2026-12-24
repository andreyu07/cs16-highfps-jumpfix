#include <amxmodx>
#include <engine>
#include <reapi>

#define PLUGIN  "[CSDM] FPS Jump Fix & Air Velocity Limit"
#define VERSION "1.4.2"
#define AUTHOR  "DadoDz & Assistant"

// cstrike/addons/amxmodx/configs/amxx.cfg
// csdm_air_maxspeed "300.0"       // Обычный лимит по XY. 0 — без ограничения.
// csdm_air_para_bypass "1"        // 1 — отдельный лимит с парашютом, 0 — общий.
// csdm_air_para_maxspeed "600.0"  // Лимит по XY с парашютом при bypass 1. 0 — без ограничения.

new Float:g_flAirMaxSpeed;
new Float:g_flParaMaxSpeed;
new g_iParaBypass;
new g_iParachute[33];
new Float:g_flNextSearch[33];

public plugin_init()
{
    register_plugin(PLUGIN, VERSION, AUTHOR);

    bind_pcvar_float(create_cvar("csdm_air_maxspeed", "300.0", FCVAR_NONE,
        "Maximum horizontal air speed. 0 disables the cap.", true, 0.0),
        g_flAirMaxSpeed);

    bind_pcvar_num(create_cvar("csdm_air_para_bypass", "1", FCVAR_NONE,
        "Use the separate parachute speed cap instead of the normal air cap.", true, 0.0, true, 1.0),
        g_iParaBypass);

    bind_pcvar_float(create_cvar("csdm_air_para_maxspeed", "600.0", FCVAR_NONE,
        "Horizontal parachute speed limit when csdm_air_para_bypass is 1. 0 means unlimited.", true, 0.0),
        g_flParaMaxSpeed);

    RegisterHookChain(RG_CBasePlayer_Jump, "OnPlayerJump", false);
    RegisterHookChain(RG_CBasePlayer_PreThink, "OnPlayerPreThink", false);
}

public client_connect(id)
{
    g_iParachute[id] = 0;
    g_flNextSearch[id] = 0.0;
}

// У Parachute+jump объект остаётся на игроке ещё некоторое время после посадки.
// 0 и 1 — раскрытие и полёт. При быстром повторном прыжке код парашюта может
// возобновить спуск с gravity 0.1, не успев сбросить анимацию складывания (2).
stock bool:IsOpen(id, ent)
{
    if (get_entvar(ent, var_aiment) != id || get_entvar(ent, var_movetype) != MOVETYPE_FOLLOW
        || (get_entvar(ent, var_flags) & FL_KILLME))
        return false;

    // Если owner не задан, привязку к игроку уже подтверждает aiment + FOLLOW.
    new owner = get_entvar(ent, var_owner);
    if (owner > 0 && owner != id)
        return false;

    new seq = get_entvar(ent, var_sequence);
    if (seq == 0 || seq == 1)
        return true;

    return seq == 2 && floatabs(Float:get_entvar(id, var_gravity) - 0.1) < 0.001;
}

stock FindOpenParachute(id, Float:now)
{
    new ent = g_iParachute[id];
    if (ent && is_entity(ent) && FClassnameIs(ent, "parachute")
        && IsOpen(id, ent))
        return ent;

    g_iParachute[id] = 0;
    if (now < g_flNextSearch[id] && floatabs(Float:get_entvar(id, var_gravity) - 0.1) >= 0.001)
        return 0;

    // На картах без парашюта не сканируем список объектов каждый кадр.
    ent = 0;
    while ((ent = find_ent_by_class(ent, "parachute")) > 0)
    {
        if (IsOpen(id, ent))
        {
            g_iParachute[id] = ent;
            return ent;
        }
    }

    g_flNextSearch[id] = now + 0.05;
    return 0;
}

public OnPlayerPreThink(id)
{
    if (!is_user_alive(id))
        return HC_CONTINUE;

    if (get_entvar(id, var_flags) & FL_ONGROUND)
    {
        g_flNextSearch[id] = 0.0;
        return HC_CONTINUE;
    }

    if (g_flAirMaxSpeed <= 0.0 && (!g_iParaBypass || g_flParaMaxSpeed <= 0.0))
        return HC_CONTINUE;

    new Float:velocity[3];
    get_entvar(id, var_velocity, velocity);
    if (velocity[2] == 0.0)
        return HC_CONTINUE;

    new bool:useHeld = (get_entvar(id, var_button) & IN_USE) != 0;
    if (!useHeld || velocity[2] > 0.0)
        g_flNextSearch[id] = 0.0;

    new Float:speedSq = velocity[0] * velocity[0] + velocity[1] * velocity[1];
    new bool:overAir = g_flAirMaxSpeed > 0.0 && speedSq > g_flAirMaxSpeed * g_flAirMaxSpeed;
    new bool:overPara = g_flParaMaxSpeed > 0.0 && speedSq > g_flParaMaxSpeed * g_flParaMaxSpeed;

    // Ищем парашют только когда от него зависит решение об ограничении.
    if (!overAir && !(g_iParaBypass && overPara))
        return HC_CONTINUE;

    new Float:limit = g_flAirMaxSpeed;
    if (g_iParaBypass && useHeld && velocity[2] < 0.0 && FindOpenParachute(id, get_gametime()))
    {
        if (!overPara)
            return HC_CONTINUE;

        limit = g_flParaMaxSpeed;
    }
    else if (!overAir)
        return HC_CONTINUE;

    new Float:factor = limit / floatsqroot(speedSq);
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
