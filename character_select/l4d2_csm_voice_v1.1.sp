// ============================================================
//  L4D2 !csm 角色/模型/配音 一体更换插件  v1.1.0
//  v1.1.0 新增: 玩家进服 15 秒后提示 "输入 !csm 可切换角色" (cvar: l4d2_csm_hint)
//  功能:
//    !csm          菜单: 模型 + 角色(m_survivorCharacter) + 配音 一起换
//    !csm <编号>   直接选择第 N 项, 例如 !csm 3
//    !csm <名称>   按显示名选择, 例如 !csm Zoey / !csm Nick
//    !csmv         只换配音/角色数据, 不换模型外观
//    !csm_reset    恢复成本局游戏开始时的原始角色
//    !csc <玩家> <编号>  管理员强制给别人换(ADMFLAG_GENERIC)
//  配置: addons/sourcemod/configs/l4d2_csm_models.cfg
//  角色ID: 0=Nick 1=Rochelle 2=Coach 3=Ellis 4=Bill 5=Zoey 6=Francis 7=Louis
//  声音名: Gambler Producer Coach Mechanic NamVet TeenGirl Biker Manager
//  注意: 不要和其它改角色的插件(如 ABM 的选模部分)同时开, 会互相覆盖.
// ============================================================

#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <admin>
#include <sdktools>
#include <clientprefs>

#define MAX_MODELS 64
#define PLUGIN_VERSION "1.1.0"

public Plugin myinfo =
{
    name = "[L4D2] !csm 角色/模型/配音",
    author = "CSM Voice Custom",
    description = "!csm 一起更换模型、角色ID与配音; !csmv 只换配音",
    version = PLUGIN_VERSION,
    url = ""
};

// ---------- 原版 8 角色表 ----------
char g_sVanillaName[8][]  = { "Nick", "Rochelle", "Coach", "Ellis", "Bill", "Zoey", "Francis", "Louis" };
char g_sVanillaVoice[8][] = { "Gambler", "Producer", "Coach", "Mechanic", "NamVet", "TeenGirl", "Biker", "Manager" };
char g_sVanillaModel[8][] = {
    "models/survivors/survivor_gambler.mdl",    // 0 Nick
    "models/survivors/survivor_producer.mdl",   // 1 Rochelle
    "models/survivors/survivor_coach.mdl",      // 2 Coach
    "models/survivors/survivor_mechanic.mdl",   // 3 Ellis
    "models/survivors/survivor_namvet.mdl",     // 4 Bill
    "models/survivors/survivor_teenangst.mdl",  // 5 Zoey
    "models/survivors/survivor_biker.mdl",      // 6 Francis
    "models/survivors/survivor_manager.mdl"     // 7 Louis
};

// ---------- 配置加载出的条目(平行数组, 兼容旧编译器) ----------
int  g_iModelCount;
char g_sModelDisplay[MAX_MODELS][64];
char g_sModelPath[MAX_MODELS][256];
char g_sModelVoice[MAX_MODELS][32];
int  g_iModelCharacter[MAX_MODELS];
bool g_bModelCustom[MAX_MODELS];
bool g_bModelAdminOnly[MAX_MODELS];

// ---------- 每玩家状态 ----------
int  g_iChosen[MAXPLAYERS + 1];
int  g_iVoiceOnly[MAXPLAYERS + 1];
int  g_iOriginalCharacter[MAXPLAYERS + 1];
bool g_bOriginalKnown[MAXPLAYERS + 1];
int  g_iPendingTarget[MAXPLAYERS + 1];

// ---------- Cvars ----------
ConVar g_cvEnabled;
ConVar g_cvAllowL4D1;
ConVar g_cvZoeyId;
ConVar g_cvSaveChoice;
ConVar g_cvHint;

Cookie g_hCookieChoice;

public void OnPluginStart()
{
    g_cvEnabled   = CreateConVar("l4d2_csm_enabled", "1", "1=开启 !csm / !csmv, 0=关闭", FCVAR_NOTIFY);
    g_cvAllowL4D1 = CreateConVar("l4d2_csm_allow_l4d1", "1", "1=允许在 L4D2 战役里用 Bill/Zoey/Francis/Louis(角色4-7), 0=隐藏", FCVAR_NOTIFY);
    g_cvZoeyId    = CreateConVar("l4d2_csm_zoey_id", "5", "Zoey 的角色ID: Linux 服务器填 5; Windows 服务器若选 Zoey 崩溃则填 1(Rochelle 代替, 模型与 TeenGirl 配音不变)", FCVAR_NOTIFY, true, 0.0, true, 7.0);
    g_cvSaveChoice = CreateConVar("l4d2_csm_save", "1", "1=用 Cookie 记住玩家上次的选择, 下次进服自动套用", FCVAR_NOTIFY);
    g_cvHint = CreateConVar("l4d2_csm_hint", "1", "1=玩家进服后提示可用 !csm 切换角色, 0=关闭", FCVAR_NOTIFY);
    AutoExecConfig(true, "l4d2_csm_voice");

    RegConsoleCmd("sm_csm", Command_Csm, "打开角色菜单; !csm <编号/名称> 直接选");
    RegConsoleCmd("sm_csmv", Command_CsmVoice, "只换配音: !csmv <编号/名称>");
    RegConsoleCmd("sm_csmvoice", Command_CsmVoice, "同 !csmv");
    RegConsoleCmd("sm_csm_reset", Command_CsmReset, "恢复原始角色");
    RegAdminCmd("sm_csc", Command_Csc, ADMFLAG_GENERIC, "管理员: !csc <玩家> [编号/名称] 强制更换他人角色");

    g_hCookieChoice = RegClientCookie("l4d2_csm_choice_v1", "玩家 !csm 选择的显示名", CookieAccess_Protected);

    HookEvent("player_spawn", Event_PlayerSpawn, EventHookMode_Post);

    LoadModelConfig();

    for (int client = 1; client <= MaxClients; client++)
    {
        g_iChosen[client] = -1;
        g_iVoiceOnly[client] = -1;
        g_iOriginalCharacter[client] = 0;
        g_bOriginalKnown[client] = false;
        g_iPendingTarget[client] = 0;
    }
    HookConVarChange(g_cvZoeyId, OnZoeyIdChanged);
}

public void OnZoeyIdChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    PrintToServer("[CSM] l4d2_csm_zoey_id 已改为 %s", newValue);
}

// ============================================================
//  配置: configs/l4d2_csm_models.cfg
// ============================================================
void LoadModelConfig()
{
    g_iModelCount = 0;
    char path[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, path, sizeof(path), "configs/l4d2_csm_models.cfg");

    if (!FileExists(path))
    {
        PrintToServer("[CSM] 未找到 %s, 使用原版 8 角色默认表", path);
        LoadVanillaDefaults();
        PrecacheAllModels();
        return;
    }

    KeyValues kv = new KeyValues("Models");
    if (!kv.ImportFromFile(path))
    {
        PrintToServer("[CSM] 配置解析失败(%s), 使用默认表", path);
        delete kv;
        LoadVanillaDefaults();
        PrecacheAllModels();
        return;
    }

    if (!kv.JumpToKey("Models") || !kv.GotoFirstSubKey(false))
    {
        PrintToServer("[CSM] 配置里没有条目, 使用默认表");
        delete kv;
        LoadVanillaDefaults();
        PrecacheAllModels();
        return;
    }

    do
    {
        if (g_iModelCount >= MAX_MODELS) break;

        char section[64];
        kv.GetSectionName(section, sizeof(section));

        char display[64];
        kv.GetString("display", display, sizeof(display), section);

        char model[256];
        kv.GetString("model", model, sizeof(model), "");
        if (model[0] == '\0') continue;

        int character = kv.GetNum("character", 0);
        if (character < 0 || character > 7) character = 0;

        char voice[32];
        kv.GetString("voice", voice, sizeof(voice), "");
        if (voice[0] == '\0') strcopy(voice, sizeof(voice), g_sVanillaVoice[character]);

        int idx = g_iModelCount;
        strcopy(g_sModelDisplay[idx], sizeof(g_sModelDisplay[]), display);
        strcopy(g_sModelPath[idx], sizeof(g_sModelPath[]), model);
        strcopy(g_sModelVoice[idx], sizeof(g_sModelVoice[]), voice);
        g_iModelCharacter[idx] = character;
        g_bModelCustom[idx] = kv.GetNum("custom", 0) != 0;
        g_bModelAdminOnly[idx] = kv.GetNum("admin", 0) != 0;
        g_iModelCount++;
    } while (kv.GotoNextKey(false));

    delete kv;

    if (g_iModelCount == 0)
    {
        PrintToServer("[CSM] 配置条目为空, 使用默认表");
        LoadVanillaDefaults();
    }
    PrecacheAllModels();
    PrintToServer("[CSM] 已加载 %d 个角色条目", g_iModelCount);
}

void LoadVanillaDefaults()
{
    g_iModelCount = 0;
    for (int i = 0; i < 8; i++)
    {
        int idx = g_iModelCount++;
        strcopy(g_sModelDisplay[idx], sizeof(g_sModelDisplay[]), g_sVanillaName[i]);
        strcopy(g_sModelPath[idx], sizeof(g_sModelPath[]), g_sVanillaModel[i]);
        strcopy(g_sModelVoice[idx], sizeof(g_sModelVoice[]), g_sVanillaVoice[i]);
        g_iModelCharacter[idx] = i;
        g_bModelCustom[idx] = false;
        g_bModelAdminOnly[idx] = false;
    }
}

void PrecacheAllModels()
{
    for (int i = 0; i < g_iModelCount; i++)
    {
        if (!PrecacheModel(g_sModelPath[i], true))
        {
            PrintToServer("[CSM] 警告: 模型预缓存失败: %s (请确认文件在服务器上)", g_sModelPath[i]);
            continue;
        }
        if (g_bModelCustom[i])
        {
            AddDownloadFile(g_sModelPath[i]);
            char ext[260];
            strcopy(ext, sizeof(ext), g_sModelPath[i]);
            int len = strlen(ext);
            if (len > 4)
            {
                ext[len - 3] = '\0';
                char tmp[280];
                char exts[][] = { "vtx", "vvd", "phy", "ani" };
                for (int e = 0; e < sizeof(exts); e++)
                {
                    Format(tmp, sizeof(tmp), "%s%s", ext, exts[e]);
                    AddDownloadFile(tmp);
                }
            }
        }
    }
}

void AddDownloadFile(const char[] path)
{
    if (FileExists(path))
        AddFileToDownloadsTable(path);
    else
        PrintToServer("[CSM] 自定义文件不在服务器上, 跳过下载表: %s", path);
}

// ============================================================
//  套用逻辑(核心)
// ============================================================
int ResolveZoeyCharacter(int character)
{
    if (character == 5)
    {
        int zid = GetConVarInt(g_cvZoeyId);
        if (zid < 0 || zid > 7) zid = 5;
        return zid;
    }
    return character;
}

bool IsL4D1Blocked(int character)
{
    return !GetConVarBool(g_cvAllowL4D1) && character >= 4;
}

void ApplyModelChoice(int client, int idx)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return;
    if (GetClientTeam(client) != 2)
        return;
    if (idx < 0 || idx >= g_iModelCount)
        return;

    int character = g_iModelCharacter[idx];
    if (IsL4D1Blocked(character))
        return;

    SetEntProp(client, Prop_Send, "m_survivorCharacter", ResolveZoeyCharacter(character));

    char who[64];
    Format(who, sizeof(who), "who:%s:0", g_sModelVoice[idx]);
    DispatchKeyValue(client, "targetname", g_sModelVoice[idx]);
    SetVariantString(who);
    AcceptEntityInput(client, "AddContext");

    SetEntityModel(client, g_sModelPath[idx]);
}

void ApplyVoiceOnly(int client, int voiceIdx)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return;
    if (GetClientTeam(client) != 2)
        return;
    if (voiceIdx < 0 || voiceIdx > 7)
        return;
    if (IsL4D1Blocked(voiceIdx))
        return;

    SetEntProp(client, Prop_Send, "m_survivorCharacter", ResolveZoeyCharacter(voiceIdx));

    char who[64];
    Format(who, sizeof(who), "who:%s:0", g_sVanillaVoice[voiceIdx]);
    DispatchKeyValue(client, "targetname", g_sVanillaVoice[voiceIdx]);
    SetVariantString(who);
    AcceptEntityInput(client, "AddContext");
}

void ApplyStoredChoice(int client)
{
    if (!GetConVarBool(g_cvEnabled))
        return;
    if (g_iChosen[client] >= 0)
        ApplyModelChoice(client, g_iChosen[client]);
    else if (g_iVoiceOnly[client] >= 0)
        ApplyVoiceOnly(client, g_iVoiceOnly[client]);
}

void RememberOriginal(int client)
{
    if (g_bOriginalKnown[client])
        return;
    if (!IsClientInGame(client) || GetClientTeam(client) != 2)
        return;
    int cur = GetEntProp(client, Prop_Send, "m_survivorCharacter");
    if (cur >= 0 && cur <= 7)
    {
        g_iOriginalCharacter[client] = cur;
        g_bOriginalKnown[client] = true;
    }
}

// ============================================================
//  事件与玩家生命周期
// ============================================================
public void OnClientPutInServer(int client)
{
    g_iChosen[client] = -1;
    g_iVoiceOnly[client] = -1;
    g_bOriginalKnown[client] = false;
    g_iPendingTarget[client] = 0;
    RememberOriginal(client);
}

public void OnClientDisconnect(int client)
{
    g_iChosen[client] = -1;
    g_iVoiceOnly[client] = -1;
    g_bOriginalKnown[client] = false;
    g_iPendingTarget[client] = 0;
}

public void OnClientPostAdminCheck(int client)
{
    if (!g_cvHint.BoolValue || !GetConVarBool(g_cvEnabled) || IsFakeClient(client))
        return;
    CreateTimer(15.0, Timer_CsmHint, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_CsmHint(Handle timer, int userid)
{
    int client = GetClientOfUserId(userid);
    if (client > 0 && IsClientInGame(client))
        PrintToChat(client, "\x04[提示]\x01 输入 \x03!csm\x01 可切换角色");
    return Plugin_Stop;
}

public void OnClientCookiesCached(int client)
{
    if (!GetConVarBool(g_cvSaveChoice))
        return;
    char value[64];
    value[0] = '\0';
    GetClientCookie(client, g_hCookieChoice, value, sizeof(value));
    if (value[0] == '\0')
        return;
    int idx = FindModelByDisplay(value);
    if (idx >= 0)
        g_iChosen[client] = idx;
}

public Action Event_PlayerSpawn(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    if (client < 1) return Plugin_Continue;
    RequestFrame(Frame_Reapply, client);
    return Plugin_Continue;
}

void Frame_Reapply(int client)
{
    if (client < 1 || client > MaxClients || !IsClientInGame(client))
        return;
    RememberOriginal(client);
    ApplyStoredChoice(client);
}

// ============================================================
//  查找条目
// ============================================================
int FindModelByArg(const char[] arg)
{
    int num = StringToInt(arg);
    bool isNumber = true;
    for (int i = 0; arg[i] != '\0'; i++)
    {
        if (!IsCharNumeric(arg[i]) && arg[i] != '-') { isNumber = false; break; }
    }
    if (isNumber && arg[0] != '\0')
    {
        int n = num;
        if (n == 0) n = 1;
        int idx = n - 1;
        if (idx >= 0 && idx < g_iModelCount) return idx;
        return -1;
    }
    for (int i = 0; i < g_iModelCount; i++)
    {
        if (StrEqual(g_sModelDisplay[i], arg, false) ||
            StrEqual(g_sModelVoice[i], arg, false))
            return i;
    }
    for (int i = 0; i < 8; i++)
    {
        if (StrEqual(g_sVanillaName[i], arg, false) || StrEqual(g_sVanillaVoice[i], arg, false))
        {
            for (int j = 0; j < g_iModelCount; j++)
            {
                if (g_iModelCharacter[j] == i) return j;
            }
        }
    }
    return -1;
}

int FindModelByDisplay(const char[] display)
{
    for (int i = 0; i < g_iModelCount; i++)
    {
        if (StrEqual(g_sModelDisplay[i], display, false)) return i;
    }
    return -1;
}

int FindVoiceByArg(const char[] arg)
{
    bool isNumber = true;
    for (int i = 0; arg[i] != '\0'; i++)
    {
        if (!IsCharNumeric(arg[i]) && arg[i] != '-') { isNumber = false; break; }
    }
    if (isNumber && arg[0] != '\0')
    {
        int n = StringToInt(arg);
        if (n >= 0 && n <= 7) return n;
        return -1;
    }
    for (int i = 0; i < 8; i++)
    {
        if (StrEqual(g_sVanillaName[i], arg, false) || StrEqual(g_sVanillaVoice[i], arg, false))
            return i;
    }
    return -1;
}

bool PlayerCanUseEntry(int client, int idx)
{
    if (idx < 0 || idx >= g_iModelCount) return false;
    if (g_bModelAdminOnly[idx] && !CheckCommandAccess(client, "l4d2_csm_entry", ADMFLAG_GENERIC, true))
        return false;
    if (IsL4D1Blocked(g_iModelCharacter[idx])) return false;
    return true;
}

// ============================================================
//  命令
// ============================================================
bool CheckEnabled(int client)
{
    if (!GetConVarBool(g_cvEnabled))
    {
        if (client > 0) PrintToChat(client, "[CSM] 插件已关闭 (l4d2_csm_enabled 0)");
        return false;
    }
    return true;
}

public Action Command_Csm(int client, int args)
{
    if (client < 1 || !IsClientInGame(client)) return Plugin_Handled;
    if (!CheckEnabled(client)) return Plugin_Handled;

    if (args >= 1)
    {
        char arg[64];
        GetCmdArg(1, arg, sizeof(arg));
        int idx = FindModelByArg(arg);
        if (idx >= 0 && PlayerCanUseEntry(client, idx))
        {
            ChooseModelForPlayer(client, idx);
            return Plugin_Handled;
        }
        PrintToChat(client, "[CSM] 没找到条目 '%s', 已打开菜单", arg);
    }
    OpenModelMenu(client, client);
    return Plugin_Handled;
}

public Action Command_CsmVoice(int client, int args)
{
    if (client < 1 || !IsClientInGame(client)) return Plugin_Handled;
    if (!CheckEnabled(client)) return Plugin_Handled;

    if (args >= 1)
    {
        char arg[64];
        GetCmdArg(1, arg, sizeof(arg));
        int v = FindVoiceByArg(arg);
        if (v >= 0 && !IsL4D1Blocked(v))
        {
            ChooseVoiceForPlayer(client, v);
            return Plugin_Handled;
        }
        PrintToChat(client, "[CSM] 没找到声音 '%s'(可选: Nick/Rochelle/Coach/Ellis/Bill/Zoey/Francis/Louis 或 0-7), 已打开菜单", arg);
    }
    OpenVoiceMenu(client);
    return Plugin_Handled;
}

public Action Command_CsmReset(int client, int args)
{
    if (client < 1 || !IsClientInGame(client)) return Plugin_Handled;
    g_iChosen[client] = -1;
    g_iVoiceOnly[client] = -1;
    if (GetConVarBool(g_cvSaveChoice))
        SetClientCookie(client, g_hCookieChoice, "");

    if (GetClientTeam(client) == 2 && g_bOriginalKnown[client])
    {
        int orig = g_iOriginalCharacter[client];
        for (int i = 0; i < g_iModelCount; i++)
        {
            if (g_iModelCharacter[i] == orig && !g_bModelCustom[i])
            {
                ApplyModelChoice(client, i);
                break;
            }
        }
    }
    PrintToChat(client, "[CSM] 已恢复原始角色");
    return Plugin_Handled;
}

public Action Command_Csc(int client, int args)
{
    if (args < 1)
    {
        PrintToChat(client, "用法: !csc <玩家> [编号/名称], 例如 !csc Nick 5");
        return Plugin_Handled;
    }

    char targetArg[64];
    GetCmdArg(1, targetArg, sizeof(targetArg));
    int target = FindTarget(client, targetArg, true, false);
    if (target <= 0) return Plugin_Handled;

    if (args >= 2)
    {
        char arg[64];
        GetCmdArg(2, arg, sizeof(arg));
        int idx = FindModelByArg(arg);
        if (idx < 0)
        {
            PrintToChat(client, "[CSM] 没找到条目 '%s'", arg);
            return Plugin_Handled;
        }
        ChooseModelForPlayer(target, idx);
        PrintToChat(client, "[CSM] 已强制 %N 使用 %s", target, g_sModelDisplay[idx]);
        return Plugin_Handled;
    }

    g_iPendingTarget[client] = GetClientUserId(target);
    OpenModelMenu(client, target);
    return Plugin_Handled;
}

void ChooseModelForPlayer(int client, int idx)
{
    g_iChosen[client] = idx;
    g_iVoiceOnly[client] = -1;
    RememberOriginal(client);

    if (GetConVarBool(g_cvSaveChoice) && !IsFakeClient(client))
        SetClientCookie(client, g_hCookieChoice, g_sModelDisplay[idx]);

    ApplyModelChoice(client, idx);
    PrintToChat(client, "[CSM] 已切换为 %s (模型+角色+配音), 声音: %s", g_sModelDisplay[idx], g_sModelVoice[idx]);
    if (GetClientTeam(client) != 2)
        PrintToChat(client, "[CSM] 你当前不在幸存者队伍, 下次作为幸存者出生时自动套用");
}

void ChooseVoiceForPlayer(int client, int voiceIdx)
{
    g_iVoiceOnly[client] = voiceIdx;
    g_iChosen[client] = -1;
    RememberOriginal(client);
    ApplyVoiceOnly(client, voiceIdx);
    PrintToChat(client, "[CSM] 配音已切换为 %s (%s), 模型保持不变", g_sVanillaName[voiceIdx], g_sVanillaVoice[voiceIdx]);
    if (GetClientTeam(client) != 2)
        PrintToChat(client, "[CSM] 你当前不在幸存者队伍, 下次作为幸存者出生时自动套用");
}

// ============================================================
//  菜单
// ============================================================
void OpenModelMenu(int client, int target)
{
    if (client < 1 || !IsClientInGame(client)) return;

    Menu menu = new Menu(MenuHandler_Models, MENU_ACTIONS_ALL);
    menu.SetTitle("选择角色 (模型+配音+角色一起换) - !csm");
    char info[16];
    char label[128];
    for (int i = 0; i < g_iModelCount; i++)
    {
        if (!PlayerCanUseEntry(client, i) && target == client)
            continue;
        Format(info, sizeof(info), "%d", i);
        Format(label, sizeof(label), "%s  [声音: %s]%s", g_sModelDisplay[i], g_sModelVoice[i], g_bModelAdminOnly[i] ? " [管理员]" : "");
        menu.AddItem(info, label);
    }
    menu.ExitButton = true;
    menu.Display(client, 30);
    g_iPendingTarget[client] = (target >= 1 && target <= MaxClients) ? GetClientUserId(target) : 0;
}

int MenuHandler_Models(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        int client = param1;
        char info[16];
        menu.GetItem(param2, info, sizeof(info));
        int idx = StringToInt(info);

        int targetUserId = g_iPendingTarget[client];
        int target = targetUserId > 0 ? GetClientOfUserId(targetUserId) : client;
        if (target < 1)
        {
            PrintToChat(client, "[CSM] 目标玩家已离开");
            return 0;
        }
        if (!PlayerCanUseEntry(client, idx) && target == client)
        {
            PrintToChat(client, "[CSM] 该条目不可用");
            return 0;
        }
        ChooseModelForPlayer(target, idx);
        if (target != client)
            PrintToChat(client, "[CSM] 已强制 %N 使用 %s", target, g_sModelDisplay[idx]);
    }
    else if (action == MenuAction_End)
    {
        g_iPendingTarget[param1] = 0;
    }
    return 0;
}

void OpenVoiceMenu(int client)
{
    if (client < 1 || !IsClientInGame(client)) return;
    Menu menu = new Menu(MenuHandler_Voice, MENU_ACTIONS_ALL);
    menu.SetTitle("只换配音 (不换模型) - !csmv");
    char info[8];
    char label[96];
    for (int i = 0; i < 8; i++)
    {
        if (IsL4D1Blocked(i)) continue;
        Format(info, sizeof(info), "%d", i);
        Format(label, sizeof(label), "%s  [声音: %s]", g_sVanillaName[i], g_sVanillaVoice[i]);
        menu.AddItem(info, label);
    }
    menu.ExitButton = true;
    menu.Display(client, 30);
}

int MenuHandler_Voice(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        int client = param1;
        char info[8];
        menu.GetItem(param2, info, sizeof(info));
        int v = StringToInt(info);
        if (v >= 0 && v <= 7)
            ChooseVoiceForPlayer(client, v);
    }
    return 0;
}
