#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>

#define BJ_OFFSET 28800
#define ITEM_COUNT 12
#define SHOP_COUNT 43
#define MELEE_COUNT 13
#define AMMOCLS_COUNT 8
#define SUPPORT_WAIT 30.0
#define TEMP_CAP 20
#define TEMP_SEC 600

public Plugin myinfo =
{
    name = "[L4D2] QW 核心(存档、仓库、余烬商行、近战解锁)",
    author = "Custom",
    description = "SteamID 存档、计时、WT、仓库、临时仓库、余烬商行、弹药支援、近战解锁",
    version = "0.6.2-dev1",
    url = ""
};

char g_ItemKey[ITEM_COUNT][24] = {
    "pipe_bomb", "molotov", "vomitjar", "first_aid_kit", "pain_pills", "adrenaline",
    "gascan", "propanetank", "oxygentank", "fireworkcrate", "gnome", "cola_bottles"
};
char g_ItemName[ITEM_COUNT][24] = {
    "管状炸弹", "燃烧瓶", "胆汁瓶", "急救包", "止痛药", "肾上腺素",
    "煤气罐", "丙烷气罐", "氧气瓶", "烟花盒", "小矮人侏儒", "可乐瓶"
};
int g_ItemCat[ITEM_COUNT] = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1 };
int g_ItemSub[ITEM_COUNT] = { 0, 0, 0, 1, 1, 1, 2, 2, 2, 2, 3, 4 };
int g_ItemCap[ITEM_COUNT] = { 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 1, 2 };
int g_ItemSlot[ITEM_COUNT] = { 2, 2, 2, 3, 4, 4, 5, 5, 5, 5, 5, 5 };
char g_CatName[2][16] = { "常用物品", "特殊物品" };
char g_SubName[5][16] = { "投掷物", "医疗物", "爆炸物", "功能性", "一次性" };
int g_SubCat[5] = { 0, 0, 0, 1, 1 };

char g_ShKey[SHOP_COUNT][32] = {
    "smg", "smg_silenced", "smg_mp5",
    "pumpshotgun", "shotgun_chrome", "autoshotgun", "shotgun_spas",
    "rifle", "rifle_ak47", "rifle_desert",
    "hunting_rifle", "sniper_military", "sniper_scout",
    "baseball_bat", "cricket_bat", "frying_pan", "tonfa", "shovel", "pitchfork",
    "machete", "fireaxe", "katana", "knife", "electric_guitar", "golfclub",
    "pain_pills", "adrenaline", "first_aid_kit", "defibrillator",
    "molotov", "pipe_bomb", "vomitjar",
    "laser_sight", "upgradepack_incendiary", "upgradepack_explosive",
    "gascan", "propanetank", "oxygentank", "fireworkcrate", "gnome", "cola_bottles",
    "pistol", "crowbar"
};
char g_ShName[SHOP_COUNT][40] = {
    "UZI 微型冲锋枪", "消音冲锋枪", "MP5 冲锋枪",
    "木质泵动霰弹枪", "铁质泵动霰弹枪(Chrome)", "自动霰弹枪", "SPAS-12 战斗霰弹枪",
    "M16 突击步枪", "AK-47 突击步枪", "SCAR 战斗步枪",
    "猎枪", "军用狙击步枪", "Scout 狙击步枪",
    "棒球棍", "板球棒", "平底锅", "警棍", "铁锹", "草叉",
    "大砍刀", "消防斧", "武士刀", "战斗刀", "电吉他", "高尔夫球杆",
    "止痛药", "肾上腺素", "急救包", "电击除颤器",
    "燃烧瓶", "管状炸弹", "胆汁瓶",
    "激光瞄准器", "燃烧弹药升级包", "高爆弹药升级包",
    "煤气罐", "丙烷气罐", "氧气瓶", "烟花盒", "小矮人侏儒", "可乐瓶",
    "手枪", "撬棍"
};
int g_ShType[SHOP_COUNT] = {
    1, 1, 1,
    1, 1, 1, 1,
    1, 1, 1,
    1, 1, 1,
    3, 3, 3, 3, 3, 3,
    3, 3, 3, 3, 3, 3,
    0, 0, 0, 6,
    0, 0, 0,
    7, 6, 6,
    5, 5, 5, 5, 0, 0,
    2, 3
};
int g_ShPrice[SHOP_COUNT] = {
    1500, 1800, 2200,
    1800, 2500, 3500, 4000,
    6500, 5000, 4500,
    3500, 7500, 4500,
    500, 350, 1000, 1000, 1200, 1000,
    1800, 2000, 3500, 2200, 1500, 1000,
    1500, 2000, 5000, 20000,
    2000, 2500, 3000,
    2500, 4000, 5500,
    1000, 1500, 1200, 300, 5000, 800,
    0, 0
};
int g_ShGrp[SHOP_COUNT] = {
    0, 0, 0,
    1, 1, 1, 1,
    2, 2, 2,
    3, 3, 3,
    4, 4, 4, 4, 4, 4,
    4, 4, 4, 4, 4, 4,
    5, 5, 5, 5,
    6, 6, 6,
    7, 7, 7,
    8, 8, 8, 8, 10, 10,
    9, 9
};
char g_GrpName[11][48] = {
    "冲锋枪", "霰弹枪", "突击步枪", "狙击步枪", "近战武器",
    "医疗物资", "投掷物", "升级", "爆炸物", "免费物资", "特殊物品"
};
int g_AmmoAmt[5] = { 50, 100, 250, 350, 450 };
int g_iAmmoPrice = 1;
int g_iRewardChapter = 800;
int g_iRewardCampaign = 3500;
int g_iRewardAmmo = 500;
int g_iRewardPlay = 100;
bool g_bFree = false;
int g_iBuyer = 0;
int g_iTeamOk = 0;
int g_iBuySel[MAXPLAYERS + 1];

char g_AmmoKey[AMMOCLS_COUNT][24] = {
    "max_smg", "max_rifle", "max_shotgun", "max_autoshotgun",
    "max_huntingrifle", "max_sniper", "max_grenadelauncher", "max_m60"
};
char g_AmmoCv[AMMOCLS_COUNT][32] = {
    "ammo_smg_max", "ammo_assaultrifle_max", "ammo_shotgun_max", "ammo_autoshotgun_max",
    "ammo_huntingrifle_max", "ammo_sniperrifle_max", "ammo_grenadelauncher_max", "ammo_m60_max"
};
int g_AmmoMax[AMMOCLS_COUNT];

char g_MeleeScript[MELEE_COUNT][24] = {
    "baseball_bat", "cricket_bat", "crowbar", "electric_guitar", "fireaxe", "frying_pan", "golfclub",
    "katana", "knife", "machete", "pitchfork", "shovel", "tonfa"
};
char g_MeleeWorld[MELEE_COUNT][64] = {
    "models/weapons/melee/w_bat.mdl",
    "models/weapons/melee/w_cricket_bat.mdl",
    "models/weapons/melee/w_crowbar.mdl",
    "models/weapons/melee/w_electric_guitar.mdl",
    "models/weapons/melee/w_fireaxe.mdl",
    "models/weapons/melee/w_frying_pan.mdl",
    "models/weapons/melee/w_golfclub.mdl",
    "models/weapons/melee/w_katana.mdl",
    "models/w_models/weapons/w_knife_t.mdl",
    "models/weapons/melee/w_machete.mdl",
    "models/weapons/melee/w_pitchfork.mdl",
    "models/weapons/melee/w_shovel.mdl",
    "models/weapons/melee/w_tonfa.mdl"
};
char g_MeleeView[MELEE_COUNT][64] = {
    "models/weapons/melee/v_bat.mdl",
    "models/weapons/melee/v_cricket_bat.mdl",
    "models/weapons/melee/v_crowbar.mdl",
    "models/weapons/melee/v_electric_guitar.mdl",
    "models/weapons/melee/v_fireaxe.mdl",
    "models/weapons/melee/v_frying_pan.mdl",
    "models/weapons/melee/v_golfclub.mdl",
    "models/weapons/melee/v_katana.mdl",
    "models/v_models/weapons/v_knife_t.mdl",
    "models/weapons/melee/v_machete.mdl",
    "models/weapons/melee/v_pitchfork.mdl",
    "models/weapons/melee/v_shovel.mdl",
    "models/weapons/melee/v_tonfa.mdl"
};

Database g_DB = null;
ConVar g_cvIdle;
ConVar g_cvReward;
ConVar g_cvMelee;
ConVar g_cvSteamMonitor;
ConVar g_cvAdminMonitor;

bool g_bLoaded[MAXPLAYERS + 1];
bool g_bLoading[MAXPLAYERS + 1];
bool g_bItemsReady[MAXPLAYERS + 1];
bool g_bTempReady[MAXPLAYERS + 1];
bool g_bBadId[MAXPLAYERS + 1];
bool g_bSteamReady[MAXPLAYERS + 1];
bool g_bAdminCheckDone[MAXPLAYERS + 1];
int g_iLastAdminBits[MAXPLAYERS + 1];
bool g_bDebug[MAXPLAYERS + 1];
char g_sSteam[MAXPLAYERS + 1][24];

int g_iPoints[MAXPLAYERS + 1];
int g_iLevel[MAXPLAYERS + 1];
int g_iPlayTotal[MAXPLAYERS + 1];
int g_iPlayProgress[MAXPLAYERS + 1];
int g_iDay[MAXPLAYERS + 1];
int g_iOnlineToday[MAXPLAYERS + 1];
int g_iCause[MAXPLAYERS + 1];

float g_fLastAct[MAXPLAYERS + 1];
float g_fLastAng[MAXPLAYERS + 1][3];
float g_fPos[MAXPLAYERS + 1][3];
int g_iLastButtons[MAXPLAYERS + 1];
int g_iPosTick[MAXPLAYERS + 1];

int g_Inv[MAXPLAYERS + 1][ITEM_COUNT];
int g_iMenuCat[MAXPLAYERS + 1];
int g_iMenuSub[MAXPLAYERS + 1];
int g_iTempSel[MAXPLAYERS + 1];
int g_iShopGrp[MAXPLAYERS + 1];
int g_iPend[MAXPLAYERS + 1];
int g_iAmmoSel[MAXPLAYERS + 1];
int g_iAmmoStore[MAXPLAYERS + 1];
int g_iCrowbarRef[MAXPLAYERS + 1];
float g_fPromptUntil[MAXPLAYERS + 1];
int g_iGiftIdx[MAXPLAYERS + 1];
float g_fGiftUntil[MAXPLAYERS + 1];
ArrayList g_TmpIdx[MAXPLAYERS + 1];
ArrayList g_TmpExp[MAXPLAYERS + 1];

float g_fZeroSince[MAXPLAYERS + 1];
int g_iAmmoWeaponRef[MAXPLAYERS + 1];

bool g_bMapChanging = false;
float g_fResumeAt = 0.0;

public void OnPluginStart()
{
    LoadTranslations("common.phrases");

    g_cvIdle = CreateConVar("qw_idle_limit", "60.0", "无操作多少秒后不再计入有效游玩", _, true, 5.0);
    g_cvReward = CreateConVar("qw_play_reward_sec", "600", "每累计多少秒有效游玩触发一次福利", _, true, 10.0);
    g_cvMelee = CreateConVar("qw_melee_unlock", "1", "每张地图自动解锁全部官方近战武器(1=开 0=关)", _, true, 0.0, true, 1.0);
    g_cvSteamMonitor = CreateConVar("qw_steam_monitor", "1", "监测 Steam 身份验证状态并在恢复后重试存档加载(1=开 0=关)", _, true, 0.0, true, 1.0);
    g_cvAdminMonitor = CreateConVar("qw_admin_monitor", "1", "监测 SourceMod 管理员权限状态并记录变化(1=开 0=关)", _, true, 0.0, true, 1.0);
    AutoExecConfig(true, "l4d2_qw_core");

    LoadPrices();

    HookEvent("map_transition", Event_Chapter, EventHookMode_PostNoCopy);
    HookEvent("finale_win", Event_Campaign, EventHookMode_PostNoCopy);

    Database.Connect(OnDbConnect, "storage-local");
    CreateTimer(1.0, Timer_Tick, _, TIMER_REPEAT);
    CreateTimer(60.0, Timer_Save, _, TIMER_REPEAT);

    RegConsoleCmd("sm_qwme", Cmd_Me, "查看自己的存档与计时");
    RegConsoleCmd("sm_qwstatus", Cmd_Status, "查看 QW Steam 与管理员状态");
    RegConsoleCmd("sm_qw", Cmd_Menu, "打开末世生存站菜单");
    RegAdminCmd("sm_qwtest", Cmd_Test, ADMFLAG_GENERIC, "检查所有玩家的 SteamID 状态");
    RegAdminCmd("sm_qwdebug", Cmd_Debug, ADMFLAG_GENERIC, "开关实时调试面板");
    RegAdminCmd("sm_qwgive", Cmd_GiveItem, ADMFLAG_CHEATS, "!qwgive <目标> <物品> [数量]");
    RegAdminCmd("sm_qwwt", Cmd_GiveWT, ADMFLAG_CHEATS, "!qwwt <目标> <数量>");
    RegAdminCmd("sm_qwitems", Cmd_Items, ADMFLAG_GENERIC, "列出仓库物品代号");
    RegAdminCmd("sm_qwreload", Cmd_Reload, ADMFLAG_GENERIC, "重新读取余烬商行价格配置");
    RegAdminCmd("sm_qwmelee", Cmd_Melee, ADMFLAG_GENERIC, "列出当前地图已加载的近战武器");
    RegAdminCmd("sm_system", Cmd_System, ADMFLAG_GENERIC, "管理员系统菜单");
    RegAdminCmd("sm_god", Cmd_God, ADMFLAG_CHEATS, "切换无敌");
    CreateTimer(1.0, Timer_God, _, TIMER_REPEAT);

    AddCommandListener(Cmd_Say, "say");
    AddCommandListener(Cmd_Say, "say_team");
}

void LoadPrices()
{
    char path[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, path, sizeof(path), "configs/qw_shop.cfg");

    KeyValues kv = new KeyValues("QWShop");
    bool had = kv.ImportFromFile(path);

    for (int i = 0; i < SHOP_COUNT; i++)
    {
        if (had)
        {
            g_ShPrice[i] = kv.GetNum(g_ShKey[i], g_ShPrice[i]);
            if (g_ShPrice[i] < 0)
                g_ShPrice[i] = 0;
        }
        kv.SetNum(g_ShKey[i], g_ShPrice[i]);
    }

    if (had)
    {
        g_iAmmoPrice = kv.GetNum("ammo_per_round", g_iAmmoPrice);
        if (g_iAmmoPrice < 1)
            g_iAmmoPrice = 1;
        g_iRewardChapter = kv.GetNum("reward_chapter", g_iRewardChapter);
        if (g_iRewardChapter < 0)
            g_iRewardChapter = 0;
        g_iRewardCampaign = kv.GetNum("reward_campaign", g_iRewardCampaign);
        if (g_iRewardCampaign < 0)
            g_iRewardCampaign = 0;
    }
    if (had)
    {
        g_iRewardAmmo = kv.GetNum("reward_ammo", g_iRewardAmmo);
        if (g_iRewardAmmo < 0)
            g_iRewardAmmo = 0;
    }
    if (had)
    {
        g_iRewardPlay = kv.GetNum("reward_play", g_iRewardPlay);
        if (g_iRewardPlay < 0)
            g_iRewardPlay = 0;
    }
    kv.SetNum("reward_play", g_iRewardPlay);
    kv.SetNum("reward_ammo", g_iRewardAmmo);
    kv.SetNum("ammo_per_round", g_iAmmoPrice);
    kv.SetNum("reward_chapter", g_iRewardChapter);
    kv.SetNum("reward_campaign", g_iRewardCampaign);

    for (int j = 0; j < AMMOCLS_COUNT; j++)
    {
        if (had)
        {
            g_AmmoMax[j] = kv.GetNum(g_AmmoKey[j], g_AmmoMax[j]);
            if (g_AmmoMax[j] < 0)
                g_AmmoMax[j] = 0;
        }
        kv.SetNum(g_AmmoKey[j], g_AmmoMax[j]);
    }

    kv.Rewind();
    kv.ExportToFile(path);
    if (!had)
        LogMessage("[提示] 已生成默认价格文件: %s", path);
    delete kv;
}

public Action Cmd_Reload(int client, int args)
{
    LoadPrices();
    ReplyToCommand(client, "[提示] 余烬商行价格、章节奖励与备弹上限已重新读取");
    return Plugin_Handled;
}

void RewardAll(int amount, const char[] what)
{
    if (amount <= 0)
        return;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i) || !g_bLoaded[i] || GetClientTeam(i) != 2)
            continue;
        AddWT(i, amount);
        PrintToChat(i, "[提示] %s,奖励 %d WT,当前 %d WT", what, amount, g_iPoints[i]);
    }
    LogMessage("[提示] %s 奖励 %d WT", what, amount);
}

public void Event_Chapter(Event event, const char[] name, bool dontBroadcast)
{
    RewardAll(g_iRewardChapter, "完成一个章节");
}

public void Event_Campaign(Event event, const char[] name, bool dontBroadcast)
{
    GiveRescueReward();
}

void GiveRescueReward()
{
    RewardAll(g_iRewardCampaign, "通过救援关");
    if (g_iRewardAmmo <= 0)
        return;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i) || !g_bLoaded[i] || GetClientTeam(i) != 2)
            continue;
        g_iAmmoStore[i] += g_iRewardAmmo;
        SaveAmmo(i);
        PrintToChat(i, "[提示] 救援奖励备弹 +%d 发,仓库共 %d 发", g_iRewardAmmo, g_iAmmoStore[i]);
    }
}

void PrecacheMeleeAssets(int i)
{
    if (FileExists(g_MeleeWorld[i], true) && !IsModelPrecached(g_MeleeWorld[i]))
        PrecacheModel(g_MeleeWorld[i], true);
    if (FileExists(g_MeleeView[i], true) && !IsModelPrecached(g_MeleeView[i]))
        PrecacheModel(g_MeleeView[i], true);

    char sp[PLATFORM_MAX_PATH];
    Format(sp, sizeof(sp), "scripts/melee/%s.txt", g_MeleeScript[i]);
    if (FileExists(sp, true))
        PrecacheGeneric(sp, true);
}

void UnlockMelee()
{
    if (!g_cvMelee.BoolValue)
        return;

    for (int i = 0; i < MELEE_COUNT; i++)
        PrecacheMeleeAssets(i);

    int tbl = FindStringTable("MeleeWeapons");
    if (tbl == INVALID_STRING_TABLE)
    {
        LogError("[提示] 找不到 MeleeWeapons 字符串表,无法解锁近战");
        return;
    }

    bool save = LockStringTables(false);
    int added = 0;
    for (int i = 0; i < MELEE_COUNT; i++)
    {
        if (FindStringIndex(tbl, g_MeleeScript[i]) == INVALID_STRING_INDEX)
        {
            AddToStringTable(tbl, g_MeleeScript[i]);
            added++;
        }
    }
    LockStringTables(save);
    LogMessage("[提示] 近战解锁:本图新增 %d 种,字符串表共 %d 项", added, GetStringTableNumStrings(tbl));
}

public Action Cmd_Melee(int client, int args)
{
    int tbl = FindStringTable("MeleeWeapons");
    if (tbl == INVALID_STRING_TABLE)
    {
        ReplyToCommand(client, "[提示] 找不到 MeleeWeapons 字符串表");
        return Plugin_Handled;
    }
    int n = GetStringTableNumStrings(tbl);
    ReplyToCommand(client, "[提示] 当前地图已加载近战 %d 种:", n);
    for (int i = 0; i < n; i++)
    {
        char name[32];
        ReadStringTable(tbl, i, name, sizeof(name));
        ReplyToCommand(client, "[提示]  %d. %s", i + 1, name);
    }
    return Plugin_Handled;
}

public void OnDbConnect(Database db, const char[] error, any data)
{
    if (db == null)
    {
        LogError("[提示] 数据库连接失败: %s", error);
        return;
    }
    g_DB = db;
    g_DB.Query(OnGeneric,
        "CREATE TABLE IF NOT EXISTS qw_players (steamid TEXT PRIMARY KEY, name TEXT, points INTEGER DEFAULT 0, level INTEGER DEFAULT 1, play_total INTEGER DEFAULT 0, play_progress INTEGER DEFAULT 0, day INTEGER DEFAULT 0, online_today INTEGER DEFAULT 0, updated INTEGER DEFAULT 0)");
    g_DB.Query(OnGeneric,
        "CREATE TABLE IF NOT EXISTS qw_items (steamid TEXT, item TEXT, qty INTEGER DEFAULT 0, PRIMARY KEY (steamid, item))");
    g_DB.Query(OnGeneric,
        "CREATE TABLE IF NOT EXISTS qw_temp_items (steamid TEXT NOT NULL, item TEXT NOT NULL, expires INTEGER NOT NULL)");
}

public void OnGeneric(Database db, DBResultSet results, const char[] error, any data)
{
    if (error[0] != '\0')
        LogError("[提示] SQL 错误: %s", error);
}

int GetBJDay()
{
    return (GetTime() + BJ_OFFSET) / 86400;
}

int FindItem(const char[] key)
{
    for (int i = 0; i < ITEM_COUNT; i++)
    {
        if (StrEqual(key, g_ItemKey[i], false))
            return i;
    }
    return -1;
}

bool IsSurvivorAlive(int client)
{
    return client > 0 && client <= MaxClients && IsClientInGame(client) && GetClientTeam(client) == 2 && IsPlayerAlive(client);
}

void CauseName(int cause, char[] buf, int len)
{
    switch (cause)
    {
        case 1: strcopy(buf, len, "按键变化");
        case 2: strcopy(buf, len, "鼠标移动");
        case 3: strcopy(buf, len, "视角变化");
        case 4: strcopy(buf, len, "位置位移");
        default: strcopy(buf, len, "无");
    }
}

public void OnMapStart()
{
    g_bMapChanging = false;
    g_fResumeAt = GetEngineTime() + 10.0;
    for (int i = 1; i <= MaxClients; i++)
    {
        g_fZeroSince[i] = 0.0;
        g_iAmmoWeaponRef[i] = INVALID_ENT_REFERENCE;
    }
    UnlockMelee();
}

public void OnMapEnd()
{
    g_bMapChanging = true;
    SaveAll();
}

public void OnClientPutInServer(int client)
{
    if (IsFakeClient(client))
        return;
    g_fLastAct[client] = GetEngineTime();
    g_iCause[client] = 0;
    g_iPosTick[client] = 0;
    g_bGod[client] = false;
    g_bLoaded[client] = false;
    g_bLoading[client] = false;
    g_bItemsReady[client] = false;
    g_bTempReady[client] = false;
    g_fZeroSince[client] = 0.0;
    g_iAmmoWeaponRef[client] = INVALID_ENT_REFERENCE;
    g_bSteamReady[client] = false;
    g_bAdminCheckDone[client] = false;
    g_iLastAdminBits[client] = 0;
}

// Steam 身份验证回调。数据库可能尚未连接，Timer_Tick 会继续重试。
public void OnClientAuthorized(int client, const char[] auth)
{
    if (client < 1 || client > MaxClients || IsFakeClient(client))
        return;

    if (g_cvSteamMonitor != null && g_cvSteamMonitor.BoolValue)
    {
        char id[24];
        if (GetClientAuthId(client, AuthId_SteamID64, id, sizeof(id), true))
        {
            g_bSteamReady[client] = true;
            LogMessage("[QW Steam] %N 身份验证回调完成，SteamID64=%s", client, id);
            TryLoad(client);
        }
    }
}

// SourceMod 已完成该玩家的管理员检查。这里只读取并监测权限，不擅自授予权限。
public void OnClientPostAdminCheck(int client)
{
    if (client < 1 || client > MaxClients || IsFakeClient(client))
        return;

    g_bAdminCheckDone[client] = true;
    g_iLastAdminBits[client] = GetUserFlagBits(client);
    if (g_cvAdminMonitor != null && g_cvAdminMonitor.BoolValue)
        LogMessage("[QW Admin] %N 管理员检查完成，权限位=%d，Root=%d，Generic=%d，Cheats=%d",
            client, g_iLastAdminBits[client],
            (g_iLastAdminBits[client] & ADMFLAG_ROOT) != 0,
            (g_iLastAdminBits[client] & ADMFLAG_GENERIC) != 0,
            (g_iLastAdminBits[client] & ADMFLAG_CHEATS) != 0);
}

public void OnClientDisconnect(int client)
{
    if (g_bLoaded[client])
        SaveClient(client);

    delete g_TmpIdx[client];
    delete g_TmpExp[client];
    g_bGod[client] = false;
    g_bItemsReady[client] = false;
    g_bTempReady[client] = false;
    g_iAmmoWeaponRef[client] = INVALID_ENT_REFERENCE;
    g_fPromptUntil[client] = 0.0;
    g_iGiftIdx[client] = 0;
    g_fGiftUntil[client] = 0.0;
    g_iCrowbarRef[client] = -1;
    g_iAmmoStore[client] = 0;
    g_iPend[client] = 0;

    g_bLoaded[client] = false;
    g_bLoading[client] = false;
    g_bBadId[client] = false;
    g_bSteamReady[client] = false;
    g_bAdminCheckDone[client] = false;
    g_iLastAdminBits[client] = 0;
    g_bDebug[client] = false;
    g_sSteam[client][0] = '\0';
    g_iPoints[client] = 0;
    g_iLevel[client] = 1;
    g_iPlayTotal[client] = 0;
    g_iPlayProgress[client] = 0;
    g_iDay[client] = 0;
    g_iOnlineToday[client] = 0;
    g_fZeroSince[client] = 0.0;
    for (int i = 0; i < ITEM_COUNT; i++)
        g_Inv[client][i] = 0;
}

void TryLoad(int client)
{
    if (g_DB == null || g_bLoading[client])
        return;

    char id[24];
    if (!GetClientAuthId(client, AuthId_SteamID64, id, sizeof(id), true))
        return;

    if (strlen(id) != 17 || strncmp(id, "7656119", 7) != 0)
    {
        if (!g_bBadId[client])
        {
            g_bBadId[client] = true;
            LogError("[提示] 玩家 %N 的 SteamID 无效: %s,不会读写存档", client, id);
        }
        return;
    }

    strcopy(g_sSteam[client], sizeof(g_sSteam[]), id);
    g_bLoading[client] = true;

    char q[256];
    Format(q, sizeof(q), "SELECT points, level, play_total, play_progress, day, online_today FROM qw_players WHERE steamid = '%s'", id);
    g_DB.Query(OnLoadDone, q, GetClientUserId(client));
}

public void OnLoadDone(Database db, DBResultSet results, const char[] error, any userid)
{
    int client = GetClientOfUserId(userid);
    if (client == 0)
        return;

    if (results == null || error[0] != '\0')
    {
        g_bLoading[client] = false;
        LogError("[提示] 读取存档失败: %s", error);
        return;
    }

    int today = GetBJDay();

    if (results.FetchRow())
    {
        g_iPoints[client] = results.FetchInt(0);
        g_iLevel[client] = results.FetchInt(1);
        g_iPlayTotal[client] = results.FetchInt(2);
        g_iPlayProgress[client] = results.FetchInt(3);
        g_iDay[client] = results.FetchInt(4);
        g_iOnlineToday[client] = results.FetchInt(5);
    }
    else
    {
        char name[MAX_NAME_LENGTH], esc[MAX_NAME_LENGTH * 2 + 1], q[256];
        GetClientName(client, name, sizeof(name));
        g_DB.Escape(name, esc, sizeof(esc));
        Format(q, sizeof(q), "INSERT OR IGNORE INTO qw_players (steamid, name) VALUES ('%s', '%s')", g_sSteam[client], esc);
        g_DB.Query(OnGeneric, q);

        g_iPoints[client] = 0;
        g_iLevel[client] = 1;
        g_iPlayTotal[client] = 0;
        g_iPlayProgress[client] = 0;
        g_iDay[client] = today;
        g_iOnlineToday[client] = 0;
    }

    if (g_iDay[client] != today)
    {
        g_iDay[client] = today;
        g_iOnlineToday[client] = 0;
    }

    g_bItemsReady[client] = false;
    g_bTempReady[client] = false;
    g_fLastAct[client] = GetEngineTime();
    GetClientAbsOrigin(client, g_fPos[client]);

    char q2[256], q3[256];
    Format(q2, sizeof(q2), "SELECT item, qty FROM qw_items WHERE steamid = '%s'", g_sSteam[client]);
    Format(q3, sizeof(q3), "SELECT item, expires FROM qw_temp_items WHERE steamid = '%s' ORDER BY rowid ASC", g_sSteam[client]);
    g_DB.Query(OnItemsLoaded, q2, GetClientUserId(client));
    g_DB.Query(OnTempLoaded, q3, GetClientUserId(client));
}

public void OnItemsLoaded(Database db, DBResultSet results, const char[] error, any userid)
{
    int client = GetClientOfUserId(userid);
    if (client == 0)
        return;
    if (results == null || error[0] != '\0')
    {
        g_bLoading[client] = false;
        LogError("[提示] 读取仓库失败: %s", error);
        return;
    }

    for (int i = 0; i < ITEM_COUNT; i++)
        g_Inv[client][i] = 0;
    g_iAmmoStore[client] = 0;

    while (results.FetchRow())
    {
        char it[24];
        results.FetchString(0, it, sizeof(it));
        if (StrEqual(it, "ammo"))
        {
            g_iAmmoStore[client] = results.FetchInt(1);
            continue;
        }
        int idx = FindItem(it);
        if (idx >= 0)
            g_Inv[client][idx] = results.FetchInt(1);
    }
    g_bItemsReady[client] = true;
    FinishPlayerLoad(client);
}

public void OnTempLoaded(Database db, DBResultSet results, const char[] error, any userid)
{
    int client = GetClientOfUserId(userid);
    if (client == 0)
        return;
    if (results == null || error[0] != '\0')
    {
        g_bLoading[client] = false;
        LogError("[提示] 读取临时仓库失败: %s", error);
        return;
    }

    delete g_TmpIdx[client];
    delete g_TmpExp[client];
    g_TmpIdx[client] = new ArrayList();
    g_TmpExp[client] = new ArrayList();
    int now = GetTime();
    while (results.FetchRow())
    {
        char key[24];
        results.FetchString(0, key, sizeof(key));
        int idx = FindItem(key);
        int expires = results.FetchInt(1);
        if (idx < 0 || expires <= now)
            continue;
        g_TmpIdx[client].Push(idx);
        g_TmpExp[client].Push(expires);
    }
    char cleanup[160];
    Format(cleanup, sizeof(cleanup), "DELETE FROM qw_temp_items WHERE steamid='%s' AND expires<=%d", g_sSteam[client], now);
    g_DB.Query(OnGeneric, cleanup);
    g_bTempReady[client] = true;
    FinishPlayerLoad(client);
}

void FinishPlayerLoad(int client)
{
    if (!g_bItemsReady[client] || !g_bTempReady[client])
        return;
    g_bLoading[client] = false;
    g_bLoaded[client] = true;
    CreateTimer(15.0, Timer_Welcome, GetClientUserId(client), TIMER_FLAG_NO_MAPCHANGE);
}

void SaveItem(int client, int idx)
{
    if (g_DB == null || !g_bLoaded[client])
        return;
    char q[256];
    Format(q, sizeof(q), "INSERT OR REPLACE INTO qw_items (steamid, item, qty) VALUES ('%s', '%s', %d)",
        g_sSteam[client], g_ItemKey[idx], g_Inv[client][idx]);
    g_DB.Query(OnGeneric, q);
}

void SaveAmmo(int client)
{
    if (g_DB == null || !g_bLoaded[client])
        return;
    char q[256];
    Format(q, sizeof(q), "INSERT OR REPLACE INTO qw_items (steamid, item, qty) VALUES ('%s', 'ammo', %d)",
        g_sSteam[client], g_iAmmoStore[client]);
    g_DB.Query(OnGeneric, q);
}

void SaveClient(int client)
{
    if (g_DB == null || !g_bLoaded[client])
        return;

    char name[MAX_NAME_LENGTH], esc[MAX_NAME_LENGTH * 2 + 1], q[512];
    GetClientName(client, name, sizeof(name));
    g_DB.Escape(name, esc, sizeof(esc));
    Format(q, sizeof(q),
        "UPDATE qw_players SET name='%s', points=%d, level=%d, play_total=%d, play_progress=%d, day=%d, online_today=%d, updated=%d WHERE steamid='%s'",
        esc, g_iPoints[client], g_iLevel[client], g_iPlayTotal[client], g_iPlayProgress[client],
        g_iDay[client], g_iOnlineToday[client], GetTime(), g_sSteam[client]);
    g_DB.Query(OnGeneric, q);
}
void SaveAll()
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsClientConnected(i) && !IsFakeClient(i) && g_bLoaded[i])
            SaveClient(i);
    }
}

public Action Timer_Save(Handle timer)
{
    SaveAll();
    return Plugin_Continue;
}

void AddWT(int client, int amount)
{
    if (!g_bLoaded[client])
        return;
    g_iPoints[client] += amount;
    if (g_iPoints[client] < 0)
        g_iPoints[client] = 0;
}

public Action OnPlayerRunCmd(int client, int &buttons, int &impulse, float vel[3], float angles[3], int &weapon, int &subtype, int &cmdnum, int &tickcount, int &seed, int mouse[2])
{
    if (client < 1 || client > MaxClients || IsFakeClient(client))
        return Plugin_Continue;

    int cause = 0;

    if (buttons != g_iLastButtons[client])
        cause = 1;
    else if (mouse[0] > 2 || mouse[0] < -2 || mouse[1] > 2 || mouse[1] < -2)
        cause = 2;
    else if (FloatAbs(angles[0] - g_fLastAng[client][0]) > 2.0 || FloatAbs(angles[1] - g_fLastAng[client][1]) > 2.0)
        cause = 3;

    g_iLastButtons[client] = buttons;
    g_fLastAng[client][0] = angles[0];
    g_fLastAng[client][1] = angles[1];
    g_fLastAng[client][2] = angles[2];

    if (cause != 0)
    {
        g_fLastAct[client] = GetEngineTime();
        g_iCause[client] = cause;
    }

    return Plugin_Continue;
}

int GetBlockReason(int client, float now)
{
    if (g_bMapChanging || now < g_fResumeAt)
        return 1;
    int team = GetClientTeam(client);
    if (team != 2 && team != 3)
        return 2;
    if (!IsPlayerAlive(client))
        return 3;
    if (now - g_fLastAct[client] > g_cvIdle.FloatValue)
        return 4;
    return 0;
}

void ReasonName(int reason, char[] buf, int len)
{
    switch (reason)
    {
        case 0: strcopy(buf, len, "计时中");
        case 1: strcopy(buf, len, "暂停(换图/加载)");
        case 2: strcopy(buf, len, "暂停(不在队伍中)");
        case 3: strcopy(buf, len, "暂停(已死亡)");
        case 4: strcopy(buf, len, "暂停(无操作)");
    }
}

public Action Timer_Tick(Handle timer)
{
    int today = GetBJDay();
    float now = GetEngineTime();
    int rewardSec = g_cvReward.IntValue;

    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i))
            continue;

        if (g_cvSteamMonitor.BoolValue)
        {
            char currentId[24];
            bool authenticated = GetClientAuthId(i, AuthId_SteamID64, currentId, sizeof(currentId), true);
            if (authenticated && !g_bSteamReady[i])
            {
                g_bSteamReady[i] = true;
                LogMessage("[QW Steam] %N Steam 身份验证已恢复，开始检查存档", i);
                TryLoad(i);
            }
            else if (!authenticated && g_bSteamReady[i])
            {
                g_bSteamReady[i] = false;
                LogError("[QW Steam] %N 当前无法取得已验证的 SteamID64", i);
            }
        }

        if (g_cvAdminMonitor.BoolValue && g_bAdminCheckDone[i])
        {
            int currentFlags = GetUserFlagBits(i);
            if (currentFlags != g_iLastAdminBits[i])
            {
                LogMessage("[QW Admin] %N 权限位发生变化：%d -> %d", i, g_iLastAdminBits[i], currentFlags);
                g_iLastAdminBits[i] = currentFlags;
            }
        }

        if (!g_bLoaded[i])
        {
            TryLoad(i);
            continue;
        }

        if (g_iDay[i] != today)
        {
            g_iDay[i] = today;
            g_iOnlineToday[i] = 0;
        }
        g_iOnlineToday[i]++;

        TempExpire(i);
        RefillAll(i);

        g_iPosTick[i]++;
        if (g_iPosTick[i] >= 10)
        {
            g_iPosTick[i] = 0;
            float pos[3];
            GetClientAbsOrigin(i, pos);
            if (GetVectorDistance(pos, g_fPos[i]) > 100.0)
            {
                g_fLastAct[i] = now;
                g_iCause[i] = 4;
            }
            g_fPos[i] = pos;
        }

        int reason = GetBlockReason(i, now);

        if (reason == 0)
        {
            g_iPlayTotal[i]++;
            g_iPlayProgress[i]++;

            if (g_iPlayProgress[i] >= rewardSec)
            {
                g_iPlayProgress[i] = 0;
                AddWT(i, g_iRewardPlay);
                PrintToChat(i, "[提示] 累计有效游玩 %d 分钟,奖励 %d WT,当前 %d WT", rewardSec / 60, g_iRewardPlay, g_iPoints[i]);
            }
        }

        if (!g_bMapChanging && now >= g_fResumeAt)
            AmmoSupportTick(i, now);

        if (g_bDebug[i])
        {
            char rs[32], cs[16];
            ReasonName(reason, rs, sizeof(rs));
            CauseName(g_iCause[i], cs, sizeof(cs));
            int idleSec = RoundToFloor(now - g_fLastAct[i]);
            PrintHintText(i, "[QW 调试]\n状态: %s\n已无操作: %d 秒(超过 %d 秒停止计时)\n最近活动来源: %s\n本轮进度: %d / %d\n今日在线 %d 分,有效 %d 分",
                rs, idleSec, RoundToFloor(g_cvIdle.FloatValue),
                cs,
                g_iPlayProgress[i], rewardSec,
                g_iOnlineToday[i] / 60, g_iPlayTotal[i] / 60);
        }
    }
    return Plugin_Continue;
}

int GetSupportAmount(const char[] cls)
{
    if (StrEqual(cls, "weapon_rifle_m60") || StrEqual(cls, "weapon_grenade_launcher"))
        return 0;
    if (StrEqual(cls, "weapon_pumpshotgun") || StrEqual(cls, "weapon_shotgun_chrome"))
        return 16;
    if (StrEqual(cls, "weapon_autoshotgun") || StrEqual(cls, "weapon_shotgun_spas"))
        return 20;
    if (StrEqual(cls, "weapon_sniper_awp"))
        return 10;
    if (StrEqual(cls, "weapon_hunting_rifle") || StrEqual(cls, "weapon_sniper_military") || StrEqual(cls, "weapon_sniper_scout"))
        return 20;
    if (StrContains(cls, "weapon_smg") == 0 || StrContains(cls, "weapon_rifle") == 0)
        return 50;
    return 0;
}

int GetClipSize(const char[] cls)
{
    if (StrEqual(cls, "weapon_smg") || StrEqual(cls, "weapon_smg_silenced") || StrEqual(cls, "weapon_smg_mp5"))
        return 50;
    if (StrEqual(cls, "weapon_rifle") || StrEqual(cls, "weapon_rifle_sg552"))
        return 50;
    if (StrEqual(cls, "weapon_rifle_ak47"))
        return 40;
    if (StrEqual(cls, "weapon_rifle_desert"))
        return 60;
    if (StrEqual(cls, "weapon_pumpshotgun") || StrEqual(cls, "weapon_shotgun_chrome"))
        return 8;
    if (StrEqual(cls, "weapon_autoshotgun") || StrEqual(cls, "weapon_shotgun_spas"))
        return 10;
    if (StrEqual(cls, "weapon_hunting_rifle") || StrEqual(cls, "weapon_sniper_scout"))
        return 15;
    if (StrEqual(cls, "weapon_sniper_military"))
        return 30;
    if (StrEqual(cls, "weapon_sniper_awp"))
        return 20;
    return 0;
}

void AmmoSupportTick(int client, float now)
{
    if (!IsSurvivorAlive(client))
    {
        g_fZeroSince[client] = 0.0;
        return;
    }

    int w = GetPlayerWeaponSlot(client, 0);
    if (w <= MaxClients)
    {
        g_fZeroSince[client] = 0.0;
        return;
    }

    int weaponRef = EntIndexToEntRef(w);
    if (g_iAmmoWeaponRef[client] != weaponRef)
    {
        g_iAmmoWeaponRef[client] = weaponRef;
        g_fZeroSince[client] = 0.0;
    }

    char cls[40];
    GetEdictClassname(w, cls, sizeof(cls));
    int clip = GetClipSize(cls);
    if (clip <= 0)
    {
        g_fZeroSince[client] = 0.0;
        return;
    }

    int at = GetEntProp(w, Prop_Send, "m_iPrimaryAmmoType");
    if (at < 0)
        return;

    int reserve = GetEntProp(client, Prop_Send, "m_iAmmo", _, at);
    if (reserve > 0)
    {
        g_fZeroSince[client] = 0.0;
        return;
    }


    if (g_fZeroSince[client] == 0.0)
    {
        g_fZeroSince[client] = now;
        PrintToChat(client, "[提示] 备弹已耗尽,%d 秒后自动补给 %d 发(先用仓库备弹,不足部分由支援补上)", RoundToFloor(SUPPORT_WAIT), clip * 3);
        return;
    }

    if (now - g_fZeroSince[client] >= SUPPORT_WAIT)
    {
        int need = clip * 3;
        int fromStore = (g_iAmmoStore[client] < need) ? g_iAmmoStore[client] : need;
        int freeAmt = need - fromStore;
        int total = fromStore + freeAmt;

        SetEntProp(client, Prop_Send, "m_iAmmo", total, _, at);
        if (fromStore > 0)
        {
            g_iAmmoStore[client] -= fromStore;
            SaveAmmo(client);
        }
        g_fZeroSince[client] = 0.0;
        PrintToChat(client, "[提示] 弹药支援: +%d 发(仓库 %d,支援 %d)", total, fromStore, freeAmt);
    }
}

bool SlotFree(int client, int idx)
{
    return GetPlayerWeaponSlot(client, g_ItemSlot[idx]) == -1;
}

bool GiveToHand(int client, int idx)
{
    char cls[40];
    Format(cls, sizeof(cls), "weapon_%s", g_ItemKey[idx]);
    int ent = GivePlayerItem(client, cls);
    return ent > MaxClients;
}

int SpawnAtFeet(int client, const char[] cls)
{
    int ent = CreateEntityByName(cls);
    if (ent <= 0)
        return -1;
    float pos[3];
    GetClientAbsOrigin(client, pos);
    pos[2] += 20.0;
    DispatchSpawn(ent);
    if (!IsValidEntity(ent))
        return -1;
    TeleportEntity(ent, pos, NULL_VECTOR, NULL_VECTOR);
    return IsValidEntity(ent) ? ent : -1;
}

bool DropAt(int client, int idx)
{
    char cls[40];
    Format(cls, sizeof(cls), "weapon_%s", g_ItemKey[idx]);
    int ent = SpawnAtFeet(client, cls);
    if (ent <= MaxClients || !IsValidEntity(ent))
    {
        LogError("[提示] 无法创建实体 %s", cls);
        PrintToChat(client, "[提示] 放置失败,物品仍保留");
        return false;
    }
    PrintToChat(client, "[提示] %s 已放在你的脚下", g_ItemName[idx]);
    return true;
}

int TempTotal(int client)
{
    return (g_TmpIdx[client] != null) ? g_TmpIdx[client].Length : 0;
}

int TempCount(int client, int idx)
{
    if (g_TmpIdx[client] == null)
        return 0;
    int n = 0;
    for (int i = 0; i < g_TmpIdx[client].Length; i++)
    {
        if (g_TmpIdx[client].Get(i) == idx)
            n++;
    }
    return n;
}

int TempFindFirst(int client, int idx)
{
    if (g_TmpIdx[client] == null)
        return -1;
    for (int i = 0; i < g_TmpIdx[client].Length; i++)
    {
        if (g_TmpIdx[client].Get(i) == idx)
            return i;
    }
    return -1;
}

bool TempAdd(int client, int idx)
{
    if (TempCount(client, idx) >= TEMP_CAP)
        return false;
    if (g_TmpIdx[client] == null)
    {
        g_TmpIdx[client] = new ArrayList();
        g_TmpExp[client] = new ArrayList();
    }
    int expires = GetTime() + TEMP_SEC;
    g_TmpIdx[client].Push(idx);
    g_TmpExp[client].Push(expires);
    if (g_DB != null && g_sSteam[client][0] != '\0')
    {
        char q[256];
        Format(q, sizeof(q), "INSERT INTO qw_temp_items (steamid, item, expires) VALUES ('%s', '%s', %d)",
            g_sSteam[client], g_ItemKey[idx], expires);
        g_DB.Query(OnGeneric, q);
    }
    return true;
}

void TempDeleteRecord(int client, int idx, int expires)
{
    if (g_DB == null || g_sSteam[client][0] == '\0')
        return;
    char q[320];
    Format(q, sizeof(q), "DELETE FROM qw_temp_items WHERE rowid = (SELECT rowid FROM qw_temp_items WHERE steamid='%s' AND item='%s' AND expires=%d ORDER BY rowid LIMIT 1)",
        g_sSteam[client], g_ItemKey[idx], expires);
    g_DB.Query(OnGeneric, q);
}

void TempExpire(int client)
{
    if (g_TmpIdx[client] == null)
        return;
    int now = GetTime();
    int removed = 0;
    for (int i = g_TmpIdx[client].Length - 1; i >= 0; i--)
    {
        if (g_TmpExp[client].Get(i) <= now)
        {
            TempDeleteRecord(client, g_TmpIdx[client].Get(i), g_TmpExp[client].Get(i));
            g_TmpIdx[client].Erase(i);
            g_TmpExp[client].Erase(i);
            removed++;
        }
    }
    if (removed > 0)
        PrintToChat(client, "[提示] 临时仓库中有 %d 件物品已过期并被清除", removed);
}

void RefillFromTemp(int client, int idx)
{
    int moved = 0;
    while (g_Inv[client][idx] < g_ItemCap[idx])
    {
        int pos = TempFindFirst(client, idx);
        if (pos < 0)
            break;
        TempDeleteRecord(client, idx, g_TmpExp[client].Get(pos));
        g_TmpIdx[client].Erase(pos);
        g_TmpExp[client].Erase(pos);
        g_Inv[client][idx]++;
        moved++;
    }
    if (moved > 0)
    {
        SaveItem(client, idx);
        PrintToChat(client, "[提示] 临时仓库的 %s x%d 已自动补入仓库(%d/%d)", g_ItemName[idx], moved, g_Inv[client][idx], g_ItemCap[idx]);
    }
}

void RefillAll(int client)
{
    if (TempTotal(client) == 0)
        return;
    for (int i = 0; i < ITEM_COUNT; i++)
        RefillFromTemp(client, i);
}

bool GrantItem(int client, int idx)
{
    if (!g_bLoaded[client])
        return false;

    if (g_Inv[client][idx] < g_ItemCap[idx])
    {
        g_Inv[client][idx]++;
        SaveItem(client, idx);
        PrintToChat(client, "[提示] %s 已存入仓库(%d/%d)", g_ItemName[idx], g_Inv[client][idx], g_ItemCap[idx]);
        return true;
    }

    if (TempAdd(client, idx))
    {
        g_fPromptUntil[client] = GetEngineTime() + 60.0;
        PrintToChat(client, "[提示] 仓库内的%s已满,%s 已放入临时仓库(%d/%d,%d 分钟后清除)",
            g_CatName[g_ItemCat[idx]], g_ItemName[idx], TempCount(client, idx), TEMP_CAP, TEMP_SEC / 60);
        PrintToChat(client, "[提示] 60 秒内在聊天框输入 1=现在使用  2=放在当前位置  3=随机赠送真人(处理最早的一件),或输入 !qw 打开临时仓库");
        LogMessage("[提示] 临时仓库入库: %N %s (共 %d 件)", client, g_ItemKey[idx], TempTotal(client));
        return true;
    }

    PrintToChat(client, "[提示] 临时仓库的%s也已满(%d 个)", g_ItemName[idx], TEMP_CAP);
    if (IsSurvivorAlive(client))
        return DropAt(client, idx);
    return false;
}

bool ActUse(int client, int idx)
{
    if (!IsSurvivorAlive(client))
    {
        PrintToChat(client, "[提示] 只有存活的生还者可以取出物品");
        return false;
    }
    if (!SlotFree(client, idx))
    {
        PrintCenterText(client, "物品栏已满");
        return false;
    }
    if (!GiveToHand(client, idx))
    {
        PrintToChat(client, "[提示] 取出失败,物品仍保留");
        return false;
    }
    PrintToChat(client, "[提示] 已取出 %s", g_ItemName[idx]);
    return true;
}

bool ActDrop(int client, int idx)
{
    if (!IsSurvivorAlive(client))
    {
        PrintToChat(client, "[提示] 只有存活的生还者可以放置物品");
        return false;
    }
    return DropAt(client, idx);
}

bool ActGift(int client, int idx)
{
    if (!IsSurvivorAlive(client))
    {
        PrintToChat(client, "[提示] 只有存活的生还者可以赠送物品");
        return false;
    }

    int cand[MAXPLAYERS + 1];
    int n = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (i != client && IsSurvivorAlive(i) && !IsFakeClient(i) && SlotFree(i, idx))
            cand[n++] = i;
    }

    if (n == 0)
    {
        PrintToChat(client, "[提示] 没有可赠送的真人玩家,物品仍保留");
        return false;
    }

    int target = cand[GetRandomInt(0, n - 1)];
    if (!GiveToHand(target, idx))
    {
        PrintToChat(client, "[提示] 赠送失败,物品仍保留");
        return false;
    }
    PrintToChat(client, "[提示] 你把 %s 赠送给了 %N", g_ItemName[idx], target);
    PrintToChat(target, "[提示] %N 赠送了你 %s", client, g_ItemName[idx]);
    LogMessage("[提示] 赠送: %N -> %N %s", client, target, g_ItemKey[idx]);
    return true;
}

bool ActStore(int client, int idx)
{
    if (g_Inv[client][idx] >= g_ItemCap[idx])
    {
        PrintToChat(client, "[提示] 仓库内的%s仍然是满的", g_CatName[g_ItemCat[idx]]);
        return false;
    }
    g_Inv[client][idx]++;
    SaveItem(client, idx);
    PrintToChat(client, "[提示] %s 已转入仓库(%d/%d)", g_ItemName[idx], g_Inv[client][idx], g_ItemCap[idx]);
    return true;
}

bool DoAct(int client, int idx, int choice)
{
    if (choice != 3)
        g_iGiftIdx[client] = 0;

    switch (choice)
    {
        case 1: return ActUse(client, idx);
        case 2: return ActDrop(client, idx);
        case 3:
        {
            float now = GetEngineTime();
            if (g_iGiftIdx[client] == idx + 1 && now <= g_fGiftUntil[client])
            {
                g_iGiftIdx[client] = 0;
                return ActGift(client, idx);
            }
            g_iGiftIdx[client] = idx + 1;
            g_fGiftUntil[client] = now + 10.0;
            PrintToChat(client, "[提示] 将把 %s 随机赠送给一名真人玩家。10 秒内再选一次「赠送」确认,选其他则取消", g_ItemName[idx]);
            return false;
        }
        case 4: return ActStore(client, idx);
    }
    return false;
}

bool ResolveTempPos(int client, int pos, int choice, const char[] src)
{
    if (g_TmpIdx[client] == null || pos < 0 || pos >= g_TmpIdx[client].Length)
        return false;

    int idx = g_TmpIdx[client].Get(pos);
    if (!DoAct(client, idx, choice))
        return false;

    TempDeleteRecord(client, idx, g_TmpExp[client].Get(pos));
    g_TmpIdx[client].Erase(pos);
    g_TmpExp[client].Erase(pos);
    LogMessage("[提示] 临时仓库处理: %N %s 选项=%d 来源=%s", client, g_ItemKey[idx], choice, src);
    return true;
}

public Action Cmd_Say(int client, const char[] command, int argc)
{
    if (client < 1 || client > MaxClients)
        return Plugin_Continue;
    if (TempTotal(client) == 0 || GetEngineTime() > g_fPromptUntil[client])
        return Plugin_Continue;

    char t[8];
    GetCmdArgString(t, sizeof(t));
    StripQuotes(t);
    TrimString(t);

    if (StrEqual(t, "1") || StrEqual(t, "2") || StrEqual(t, "3"))
    {
        ResolveTempPos(client, 0, StringToInt(t), "聊天");
        return Plugin_Handled;
    }
    return Plugin_Continue;
}

bool WithdrawItem(int client, int idx)
{
    if (g_Inv[client][idx] <= 0)
        return false;

    if (!ActUse(client, idx))
        return false;

    g_Inv[client][idx]--;
    SaveItem(client, idx);
    RefillFromTemp(client, idx);
    PrintToChat(client, "[提示] 仓库剩余 %s %d 个", g_ItemName[idx], g_Inv[client][idx]);
    return true;
}

public Action Cmd_Menu(int client, int args)
{
    if (client < 1)
        return Plugin_Handled;
    if (!g_bLoaded[client])
    {
        PrintToChat(client, "[提示] 存档尚未加载,请稍后再试");
        return Plugin_Handled;
    }
    ShowMain(client);
    return Plugin_Handled;
}

void ShowMain(int client)
{
    TempExpire(client);

    char tlabel[40];
    Format(tlabel, sizeof(tlabel), "临时仓库(%d)", TempTotal(client));

    Menu m = new Menu(MainHandler);
    m.SetTitle("末世生存站\nWT: %d    等级: %d", g_iPoints[client], g_iLevel[client]);
    m.AddItem("wh", "仓库");
    m.AddItem("temp", tlabel);
    m.AddItem("free", "免费物资");
    m.AddItem("shop", "余烬商行");
    m.AddItem("daily", "福利导航(尚未开放)", ITEMDRAW_DISABLED);
    m.Display(client, 60);
}

public int MainHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[16];
        menu.GetItem(param2, info, sizeof(info));
        if (StrEqual(info, "wh"))
            ShowWarehouse(param1);
        else if (StrEqual(info, "temp"))
            ShowTemp(param1);
        else if (StrEqual(info, "free"))
        {
            g_iShopGrp[param1] = 9;
            ShowShopList(param1);
        }
        else if (StrEqual(info, "shop"))
            ShowShop(param1);
    }
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowWarehouse(int client)
{
    char alabel[40];
    Format(alabel, sizeof(alabel), "备弹存储(%d 发)", g_iAmmoStore[client]);

    Menu m = new Menu(WarehouseHandler);
    m.SetTitle("仓库\nWT: %d", g_iPoints[client]);
    m.AddItem("0", "常用物品");
    m.AddItem("1", "特殊物品");
    m.AddItem("ammo", alabel);
    m.ExitBackButton = true;
    m.Display(client, 60);
}

public int WarehouseHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[8];
        menu.GetItem(param2, info, sizeof(info));
        if (StrEqual(info, "ammo"))
        {
            ShowAmmoStore(param1);
        }
        else
        {
            g_iMenuCat[param1] = StringToInt(info);
            ShowSubMenu(param1);
        }
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        ShowMain(param1);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowSubMenu(int client)
{
    int cat = g_iMenuCat[client];
    Menu m = new Menu(SubHandler);
    m.SetTitle("仓库 - %s", g_CatName[cat]);
    for (int s = 0; s < 5; s++)
    {
        if (g_SubCat[s] != cat)
            continue;
        int total = 0;
        for (int i = 0; i < ITEM_COUNT; i++)
        {
            if (g_ItemSub[i] == s)
                total += g_Inv[client][i];
        }
        char info[8], label[40];
        IntToString(s, info, sizeof(info));
        Format(label, sizeof(label), "%s(%d 件)", g_SubName[s], total);
        m.AddItem(info, label);
    }
    m.ExitBackButton = true;
    m.Display(client, 60);
}
public int SubHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[8];
        menu.GetItem(param2, info, sizeof(info));
        g_iMenuSub[param1] = StringToInt(info);
        ShowCat(param1);
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        ShowWarehouse(param1);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowCat(int client)
{
    int cat = g_iMenuCat[client];
    int sub = g_iMenuSub[client];
    Menu m = new Menu(CatHandler);
    m.SetTitle("仓库 - %s·%s\n选择物品取出 1 个", g_CatName[cat], g_SubName[sub]);
    for (int i = 0; i < ITEM_COUNT; i++)
    {
        if (g_ItemSub[i] != sub)
            continue;
        char label[48];
        Format(label, sizeof(label), "%s  %d/%d", g_ItemName[i], g_Inv[client][i], g_ItemCap[i]);
        m.AddItem(g_ItemKey[i], label, g_Inv[client][i] > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    }
    m.ExitBackButton = true;
    m.Display(client, 60);
}

public int CatHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[24];
        menu.GetItem(param2, info, sizeof(info));
        int idx = FindItem(info);
        if (idx >= 0)
            WithdrawItem(param1, idx);
        ShowCat(param1);
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        ShowSubMenu(param1);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowTemp(int client)
{
    TempExpire(client);

    Menu m = new Menu(TempHandler);
    m.SetTitle("临时仓库\n每种最多 %d 个,%d 分钟后清除", TEMP_CAP, TEMP_SEC / 60);

    int shown = 0;
    int now = GetTime();
    for (int i = 0; i < ITEM_COUNT; i++)
    {
        int c = TempCount(client, i);
        if (c <= 0)
            continue;
        int pos = TempFindFirst(client, i);
        int left = g_TmpExp[client].Get(pos) - now;
        if (left < 0)
            left = 0;
        char label[64];
        Format(label, sizeof(label), "%s x%d(最早 %d:%02d 后清除)", g_ItemName[i], c, left / 60, left % 60);
        m.AddItem(g_ItemKey[i], label);
        shown++;
    }
    if (shown == 0)
        m.AddItem("none", "临时仓库是空的", ITEMDRAW_DISABLED);

    m.ExitBackButton = true;
    m.Display(client, 60);
}

public int TempHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[24];
        menu.GetItem(param2, info, sizeof(info));
        int idx = FindItem(info);
        if (idx >= 0)
        {
            g_iTempSel[param1] = idx;
            ShowTempAct(param1);
        }
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        ShowMain(param1);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowTempAct(int client)
{
    int idx = g_iTempSel[client];
    int c = TempCount(client, idx);
    if (c <= 0)
    {
        ShowTemp(client);
        return;
    }

    Menu m = new Menu(TempActHandler);
    m.SetTitle("临时仓库 - %s x%d\n处理最早的一件", g_ItemName[idx], c);
    m.AddItem("1", "取出到手上");
    m.AddItem("2", "放在当前位置");
    m.AddItem("3", "随机赠送真人");
    m.AddItem("4", "转入仓库", g_Inv[client][idx] < g_ItemCap[idx] ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.ExitBackButton = true;
    m.Display(client, 60);
}

public int TempActHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[8];
        menu.GetItem(param2, info, sizeof(info));
        int choice = StringToInt(info);
        int pos = TempFindFirst(param1, g_iTempSel[param1]);
        if (pos >= 0)
            ResolveTempPos(param1, pos, choice, "菜单");
        ShowTempAct(param1);
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        ShowTemp(param1);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

bool MeleeAvailable(const char[] name)
{
    int tbl = FindStringTable("MeleeWeapons");
    if (tbl == INVALID_STRING_TABLE)
        return false;
    return FindStringIndex(tbl, name) != INVALID_STRING_INDEX;
}

void WeaponDisplayName(int w, char[] buf, int len)
{
    char cls[40];
    GetEdictClassname(w, cls, sizeof(cls));
    if (StrEqual(cls, "weapon_pistol"))
    {
        if (GetEntProp(w, Prop_Send, "m_hasDualWeapons") > 0)
            strcopy(buf, len, "双持手枪");
        else
            strcopy(buf, len, "手枪");
        return;
    }
    if (StrEqual(cls, "weapon_pistol_magnum"))
    {
        strcopy(buf, len, "马格南");
        return;
    }
    if (StrEqual(cls, "weapon_melee") || StrEqual(cls, "weapon_chainsaw"))
    {
        strcopy(buf, len, "近战武器");
        return;
    }
    for (int i = 0; i < SHOP_COUNT; i++)
    {
        if (g_ShType[i] != 1 && g_ShType[i] != 2)
            continue;
        char c2[48];
        Format(c2, sizeof(c2), "weapon_%s", g_ShKey[i]);
        if (StrEqual(cls, c2))
        {
            strcopy(buf, len, g_ShName[i]);
            return;
        }
    }
    strcopy(buf, len, cls);
}

void RemoveSlot(int client, int slot)
{
    int w = GetPlayerWeaponSlot(client, slot);
    if (w > MaxClients)
    {
        RemovePlayerItem(client, w);
        AcceptEntityInput(w, "Kill");
    }
}

bool GiveMelee(int client, const char[] name)
{
    bool crow = StrEqual(name, "crowbar");
    if (crow)
    {
        int old = EntRefToEntIndex(g_iCrowbarRef[client]);
        if (old > MaxClients && IsValidEntity(old))
        {
            if (GetEntPropEnt(old, Prop_Send, "m_hOwner") == client)
                RemovePlayerItem(client, old);
            AcceptEntityInput(old, "Kill");
        }
    }

    int ent = CreateEntityByName("weapon_melee");
    if (ent <= MaxClients)
    {
        PrintToChat(client, "[提示] 近战武器创建失败");
        return false;
    }
    DispatchKeyValue(ent, "melee_script_name", name);
    DispatchSpawn(ent);
    EquipPlayerWeapon(client, ent);
    if (crow)
        g_iCrowbarRef[client] = EntIndexToEntRef(ent);
    return true;
}

bool GiveWeapon(int client, int s)
{
    if (g_ShType[s] == 3)
        return GiveMelee(client, g_ShKey[s]);

    char cls[48];
    Format(cls, sizeof(cls), "weapon_%s", g_ShKey[s]);
    if (GivePlayerItem(client, cls) > MaxClients)
        return true;
    PrintToChat(client, "[提示] 发放失败");
    return false;
}

void Charge(int client, int s)
{
    if (g_bFree)
    {
        g_iTeamOk++;
        if (client != g_iBuyer)
            PrintToChat(client, "[提示] 队友为你购买了 %s", g_ShName[s]);
        return;
    }
    int price = g_ShPrice[s];
    if (price > 0)
    {
        AddWT(client, -price);
        PrintToChat(client, "[提示] 已购买 %s,花费 %d WT,剩余 %d WT", g_ShName[s], price, g_iPoints[client]);
        LogMessage("[提示] 购买: %N %s %d WT", client, g_ShKey[s], price);
    }
    else
        PrintToChat(client, "[提示] 已领取 %s", g_ShName[s]);
}

bool CanDeliver(int client, int idx)
{
    if (IsFakeClient(client))
        return SlotFree(client, idx);
    if (SlotFree(client, idx))
        return true;
    if (g_Inv[client][idx] < g_ItemCap[idx])
        return true;
    return TempCount(client, idx) < TEMP_CAP;
}

bool BuyItem(int client, int s)
{
    int idx = FindItem(g_ShKey[s]);
    if (idx < 0)
        return true;

    if (!CanDeliver(client, idx))
    {
        PrintToChat(client, "[提示] 物品栏、仓库和临时仓库的该物品都已满,无法购买");
        return true;
    }

    if (!(SlotFree(client, idx) && GiveToHand(client, idx)))
    {
        if (IsFakeClient(client))
            return true;
        if (!GrantItem(client, idx))
            return true;
    }

    Charge(client, s);
    return true;
}

bool BuyExplosive(int client, int s)
{
    char cls[48];
    Format(cls, sizeof(cls), "weapon_%s", g_ShKey[s]);
    int ent = -1;
    if (GetPlayerWeaponSlot(client, 5) == -1)
        ent = GivePlayerItem(client, cls);
    if (ent <= MaxClients)
        ent = SpawnAtFeet(client, cls);
    if (ent <= MaxClients)
    {
        PrintToChat(client, "[提示] 发放失败");
        return true;
    }

    Charge(client, s);
    return true;
}

bool BuySpecial(int client, int s)
{
    char cls[48];
    Format(cls, sizeof(cls), "weapon_%s", g_ShKey[s]);
    int ent = -1;
    if (GetPlayerWeaponSlot(client, 3) == -1)
        ent = GivePlayerItem(client, cls);
    if (ent <= MaxClients)
        ent = SpawnAtFeet(client, cls);
    if (ent <= MaxClients)
    {
        PrintToChat(client, "[提示] 发放失败");
        return true;
    }

    Charge(client, s);
    return true;
}

void CheatCmd(int client, const char[] cmd, const char[] arg)
{
    int flags = GetCommandFlags(cmd);
    SetCommandFlags(cmd, flags & ~FCVAR_CHEAT);
    FakeClientCommand(client, "%s %s", cmd, arg);
    SetCommandFlags(cmd, flags);
}

bool BuyLaser(int client, int s)
{
    int w = GetPlayerWeaponSlot(client, 0);
    if (w <= MaxClients)
    {
        PrintToChat(client, "[提示] 需要先装备主武器才能安装激光瞄准器");
        return true;
    }
    if (GetEntProp(w, Prop_Send, "m_upgradeBitVec") & 4)
    {
        PrintToChat(client, "[提示] 当前主武器已经装有激光瞄准器");
        return true;
    }

    CheatCmd(client, "upgrade_add", "LASER_SIGHT");
    Charge(client, s);
    return true;
}

bool TryBuy(int client, int s)
{
    if (!g_bLoaded[client] && !(g_bFree && IsFakeClient(client)))
        return true;
    if (!IsSurvivorAlive(client))
    {
        PrintToChat(client, "[提示] 只有存活的生还者可以购买");
        return true;
    }
    if (!g_bFree && g_iPoints[client] < g_ShPrice[s])
    {
        PrintToChat(client, "[提示] WT 不足(需要 %d,当前 %d)", g_ShPrice[s], g_iPoints[client]);
        return true;
    }

    if (g_ShType[s] == 0)
        return BuyItem(client, s);
    if (g_ShType[s] == 5)
        return BuyExplosive(client, s);
    if (g_ShType[s] == 6)
        return BuySpecial(client, s);
    if (g_ShType[s] == 7)
        return BuyLaser(client, s);

    if (g_ShType[s] == 3)
    {
        if (!MeleeAvailable(g_ShKey[s]))
        {
            PrintToChat(client, "[提示] 当前地图没有加载 %s,暂时无法购买(管理员可输入 !qwmelee 查看已加载的近战)", g_ShName[s]);
            return true;
        }
        if (StrEqual(g_ShKey[s], "crowbar"))
        {
            int old = EntRefToEntIndex(g_iCrowbarRef[client]);
            if (old > MaxClients && IsValidEntity(old) && GetEntPropEnt(old, Prop_Send, "m_hOwner") == client)
            {
                PrintToChat(client, "[提示] 你已经有一把撬棍了");
                return true;
            }
        }
    }

    int slot = (g_ShType[s] == 1) ? 0 : 1;
    int w = GetPlayerWeaponSlot(client, slot);
    if (w > MaxClients)
    {
        if (g_bFree)
        {
            PrintToChat(client, "[提示] 你的武器栏位已被占用,本次团队购买已跳过你");
            return true;
        }
        g_iPend[client] = s;
        ShowReplace(client, w);
        return false;
    }

    if (GiveWeapon(client, s))
        Charge(client, s);
    return true;
}

void ShowReplace(int client, int w)
{
    char cur[40], cls[40], label[96];
    WeaponDisplayName(w, cur, sizeof(cur));
    GetEdictClassname(w, cls, sizeof(cls));
    int s = g_iPend[client];

    Menu m = new Menu(ReplaceHandler);
    m.SetTitle("栏位已有「%s」\n获取「%s」(%d WT)将替换它", cur, g_ShName[s], g_ShPrice[s]);
    Format(label, sizeof(label), "替换为%s(原武器会消失)", g_ShName[s]);
    m.AddItem("replace", label);
    if (StrEqual(g_ShKey[s], "pistol") && StrEqual(cls, "weapon_pistol") && GetEntProp(w, Prop_Send, "m_hasDualWeapons") == 0)
        m.AddItem("dual", "再领一把,变成双持手枪");
    m.AddItem("cancel", "取消");
    m.Display(client, 30);
}

public int ReplaceHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[16];
        menu.GetItem(param2, info, sizeof(info));
        int s = g_iPend[param1];

        if (!IsSurvivorAlive(param1))
        {
            PrintToChat(param1, "[提示] 只有存活的生还者可以购买");
        }
        else if (StrEqual(info, "replace"))
        {
            if (g_iPoints[param1] < g_ShPrice[s])
            {
                PrintToChat(param1, "[提示] WT 不足");
            }
            else
            {
                RemoveSlot(param1, (g_ShType[s] == 1) ? 0 : 1);
                if (GiveWeapon(param1, s))
                    Charge(param1, s);
            }
        }
        else if (StrEqual(info, "dual"))
        {
            int w = GetPlayerWeaponSlot(param1, 1);
            char cls[40];
            if (w > MaxClients)
                GetEdictClassname(w, cls, sizeof(cls));
            else
                cls[0] = '\0';

            if (StrEqual(cls, "weapon_pistol") && GivePlayerItem(param1, "weapon_pistol") > MaxClients)
                PrintToChat(param1, "[提示] 已领取第二把手枪");
            else
                PrintToChat(param1, "[提示] 无法双持,请选择替换");
        }
        ShowShopList(param1);
    }
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowShop(int client)
{
    Menu m = new Menu(ShopHandler);
    m.SetTitle("余烬商行\nWT: %d", g_iPoints[client]);
    for (int g = 0; g < 9; g++)
    {
        char info[8];
        IntToString(g, info, sizeof(info));
        m.AddItem(info, g_GrpName[g]);
    }
    m.AddItem("10", g_GrpName[10]);
    m.AddItem("ammo", "弹药");
    m.ExitBackButton = true;
    m.Display(client, 60);
}

public int ShopHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[8];
        menu.GetItem(param2, info, sizeof(info));
        if (StrEqual(info, "ammo"))
            ShowAmmo(param1);
        else
        {
            g_iShopGrp[param1] = StringToInt(info);
            ShowShopList(param1);
        }
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        ShowMain(param1);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowShopList(int client)
{
    int g = g_iShopGrp[client];
    Menu m = new Menu(ShopListHandler);
    m.SetTitle("余烬商行 - %s\nWT: %d", g_GrpName[g], g_iPoints[client]);
    for (int i = 0; i < SHOP_COUNT; i++)
    {
        if (g_ShGrp[i] != g)
            continue;
        char info[8], label[96];
        IntToString(i, info, sizeof(info));
        if (g_ShPrice[i] > 0)
            Format(label, sizeof(label), "%s - %d WT", g_ShName[i], g_ShPrice[i]);
        else
            Format(label, sizeof(label), "%s - 免费", g_ShName[i]);
        m.AddItem(info, label, g_ShPrice[i] > g_iPoints[client] ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
    }
    m.ExitBackButton = true;
    m.Display(client, 60);
}

public int ShopListHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[8];
        menu.GetItem(param2, info, sizeof(info));
        int s = StringToInt(info);
        if (s >= 0 && s < SHOP_COUNT)
        {
            if (IsUpgradeItem(s))
            {
                g_iBuySel[param1] = s;
                ShowBuyMode(param1, s);
            }
            else if (TryBuy(param1, s))
                ShowShopList(param1);
        }
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
    {
        if (g_iShopGrp[param1] == 9)
            ShowMain(param1);
        else
            ShowShop(param1);
    }
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

int AmmoClassOf(const char[] cls)
{
    if (StrEqual(cls, "weapon_rifle_m60"))
        return 7;
    if (StrContains(cls, "weapon_smg") == 0)
        return 0;
    if (StrContains(cls, "weapon_rifle") == 0)
        return 1;
    if (StrEqual(cls, "weapon_pumpshotgun") || StrEqual(cls, "weapon_shotgun_chrome"))
        return 2;
    if (StrEqual(cls, "weapon_autoshotgun") || StrEqual(cls, "weapon_shotgun_spas"))
        return 3;
    if (StrEqual(cls, "weapon_hunting_rifle"))
        return 4;
    if (StrContains(cls, "weapon_sniper") == 0)
        return 5;
    if (StrEqual(cls, "weapon_grenade_launcher"))
        return 6;
    return -1;
}

int GetMaxReserve(const char[] cls)
{
    int ci = AmmoClassOf(cls);
    if (ci < 0)
        return 0;
    if (g_AmmoMax[ci] > 0)
        return g_AmmoMax[ci];

    ConVar c = FindConVar(g_AmmoCv[ci]);
    if (c == null)
        return 0;
    return c.IntValue;
}

int FillAmmo(int client, int amount)
{
    int w = GetPlayerWeaponSlot(client, 0);
    if (w <= MaxClients)
        return -1;

    char cls[40];
    GetEdictClassname(w, cls, sizeof(cls));
    int mx = GetMaxReserve(cls);
    if (mx <= 0)
        return -1;

    int at = GetEntProp(w, Prop_Send, "m_iPrimaryAmmoType");
    if (at < 0)
        return -1;

    int cur = GetEntProp(client, Prop_Send, "m_iAmmo", _, at);
    int space = mx - cur;
    if (space < 0)
        space = 0;
    int add = (amount < space) ? amount : space;
    if (add > 0)
        SetEntProp(client, Prop_Send, "m_iAmmo", cur + add, _, at);
    return add;
}

void ShowAmmo(int client)
{
    Menu m = new Menu(AmmoHandler);
    m.SetTitle("购买备弹\n每发 %d WT    WT: %d", g_iAmmoPrice, g_iPoints[client]);
    for (int i = 0; i < 5; i++)
    {
        char info[8], label[40];
        IntToString(g_AmmoAmt[i], info, sizeof(info));
        Format(label, sizeof(label), "%d 发 - %d WT", g_AmmoAmt[i], g_AmmoAmt[i] * g_iAmmoPrice);
        m.AddItem(info, label, g_AmmoAmt[i] * g_iAmmoPrice > g_iPoints[client] ? ITEMDRAW_DISABLED : ITEMDRAW_DEFAULT);
    }
    m.ExitBackButton = true;
    m.Display(client, 60);
}

public int AmmoHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[8];
        menu.GetItem(param2, info, sizeof(info));
        g_iAmmoSel[param1] = StringToInt(info);
        ShowAmmoMode(param1);
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        ShowShop(param1);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowAmmoMode(int client)
{
    Menu m = new Menu(AmmoModeHandler);
    m.SetTitle("购买 %d 发备弹(%d WT)\n仓库已存 %d 发", g_iAmmoSel[client], g_iAmmoSel[client] * g_iAmmoPrice, g_iAmmoStore[client]);
    m.AddItem("fill", "填充当前武器(装不下的存入仓库)");
    m.AddItem("store", "直接存入仓库");
    m.AddItem("team", "团队购买(每人同样数量,Bot 只装填)");
    m.ExitBackButton = true;
    m.Display(client, 60);
}
void BuyAmmo(int client, int amount, bool fill)
{
    int cost = amount * g_iAmmoPrice;
    if (g_iPoints[client] < cost)
    {
        PrintToChat(client, "[提示] WT 不足(需要 %d,当前 %d)", cost, g_iPoints[client]);
        return;
    }

    if (fill)
    {
        if (!IsSurvivorAlive(client))
        {
            PrintToChat(client, "[提示] 只有存活的生还者可以直接装填");
            return;
        }
        int add = FillAmmo(client, amount);
        if (add < 0)
        {
            PrintToChat(client, "[提示] 当前主武器无法装填备弹,请选择存入仓库");
            return;
        }
        int overflow = amount - add;
        g_iAmmoStore[client] += overflow;
        AddWT(client, -cost);
        SaveAmmo(client);
        PrintToChat(client, "[提示] 购买 %d 发备弹:装填 %d 发,存入仓库 %d 发(花费 %d WT)", amount, add, overflow, cost);
    }
    else
    {
        g_iAmmoStore[client] += amount;
        AddWT(client, -cost);
        SaveAmmo(client);
        PrintToChat(client, "[提示] 已存入仓库 %d 发备弹(花费 %d WT,仓库共 %d 发)", amount, cost, g_iAmmoStore[client]);
    }
    LogMessage("[提示] 购买备弹: %N %d 发 %s", client, amount, fill ? "装填" : "存仓库");
}

public int AmmoModeHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[8];
        menu.GetItem(param2, info, sizeof(info));
        if (StrEqual(info, "team"))
            TeamAmmo(param1, g_iAmmoSel[param1]);
        else
            BuyAmmo(param1, g_iAmmoSel[param1], StrEqual(info, "fill"));
        ShowAmmo(param1);
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        ShowAmmo(param1);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowAmmoStore(int client)
{
    Menu m = new Menu(AmmoStoreHandler);
    m.SetTitle("备弹存储: %d 发\n取出到当前主武器", g_iAmmoStore[client]);
    m.AddItem("50", "取出 50 发", g_iAmmoStore[client] > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.AddItem("100", "取出 100 发", g_iAmmoStore[client] > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.AddItem("250", "取出 250 发", g_iAmmoStore[client] > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.AddItem("all", "尽量全部取出", g_iAmmoStore[client] > 0 ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.ExitBackButton = true;
    m.Display(client, 60);
}

public int AmmoStoreHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[8];
        menu.GetItem(param2, info, sizeof(info));
        int req = StrEqual(info, "all") ? g_iAmmoStore[param1] : StringToInt(info);
        if (req > g_iAmmoStore[param1])
            req = g_iAmmoStore[param1];

        if (!IsSurvivorAlive(param1))
            PrintToChat(param1, "[提示] 只有存活的生还者可以取出备弹");
        else if (req <= 0)
            PrintToChat(param1, "[提示] 仓库没有备弹");
        else
        {
            int add = FillAmmo(param1, req);
            if (add < 0)
                PrintToChat(param1, "[提示] 当前主武器无法装填备弹");
            else if (add == 0)
                PrintToChat(param1, "[提示] 当前武器备弹已满");
            else
            {
                g_iAmmoStore[param1] -= add;
                SaveAmmo(param1);
                PrintToChat(param1, "[提示] 已取出 %d 发备弹,仓库剩余 %d 发", add, g_iAmmoStore[param1]);
            }
        }
        ShowAmmoStore(param1);
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        ShowWarehouse(param1);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

public Action Cmd_Items(int client, int args)
{
    for (int i = 0; i < ITEM_COUNT; i++)
        ReplyToCommand(client, "[提示] %s = %s(%s·%s,上限 %d)", g_ItemKey[i], g_ItemName[i], g_CatName[g_ItemCat[i]], g_SubName[g_ItemSub[i]], g_ItemCap[i]);
    return Plugin_Handled;
}

public Action Cmd_GiveItem(int client, int args)
{
    if (args < 2)
    {
        ReplyToCommand(client, "用法: !qwgive <玩家|@me|@all> <物品代号> [数量],代号见 !qwitems");
        return Plugin_Handled;
    }

    char pat[64], key[24], cnt[8];
    GetCmdArg(1, pat, sizeof(pat));
    GetCmdArg(2, key, sizeof(key));

    int n = 1;
    if (args >= 3)
    {
        GetCmdArg(3, cnt, sizeof(cnt));
        n = StringToInt(cnt);
        if (n < 1) n = 1;
        if (n > 30) n = 30;
    }

    int idx = FindItem(key);
    if (idx < 0)
    {
        ReplyToCommand(client, "未知物品代号,输入 !qwitems 查看");
        return Plugin_Handled;
    }

    int list[MAXPLAYERS];
    char tname[MAX_TARGET_LENGTH];
    bool ml;
    int count = ProcessTargetString(pat, client, list, MAXPLAYERS, COMMAND_FILTER_NO_BOTS, tname, sizeof(tname), ml);
    if (count <= 0)
    {
        ReplyToTargetError(client, count);
        return Plugin_Handled;
    }

    for (int i = 0; i < count; i++)
    {
        for (int j = 0; j < n; j++)
            GrantItem(list[i], idx);
    }
    ReplyToCommand(client, "[提示] 已向 %d 名玩家发放 %s x%d", count, g_ItemName[idx], n);
    return Plugin_Handled;
}

public Action Cmd_GiveWT(int client, int args)
{
    if (args < 2)
    {
        ReplyToCommand(client, "用法: !qwwt <玩家|@me|@all> <数量>");
        return Plugin_Handled;
    }

    char pat[64], num[16];
    GetCmdArg(1, pat, sizeof(pat));
    GetCmdArg(2, num, sizeof(num));
    int amount = StringToInt(num);

    int list[MAXPLAYERS];
    char tname[MAX_TARGET_LENGTH];
    bool ml;
    int count = ProcessTargetString(pat, client, list, MAXPLAYERS, COMMAND_FILTER_NO_BOTS, tname, sizeof(tname), ml);
    if (count <= 0)
    {
        ReplyToTargetError(client, count);
        return Plugin_Handled;
    }

    for (int i = 0; i < count; i++)
    {
        AddWT(list[i], amount);
        PrintToChat(list[i], "[提示] WT %s%d,当前 %d", amount >= 0 ? "+" : "", amount, g_iPoints[list[i]]);
    }
    return Plugin_Handled;
}

public Action Cmd_Debug(int client, int args)
{
    if (client < 1)
        return Plugin_Handled;
    g_bDebug[client] = !g_bDebug[client];
    PrintToChat(client, "[提示] 调试面板: %s", g_bDebug[client] ? "开启" : "关闭");
    return Plugin_Handled;
}

public Action Cmd_Me(int client, int args)
{
    if (client < 1)
        return Plugin_Handled;

    if (!g_bLoaded[client])
    {
        PrintToChat(client, "[提示] 存档尚未加载,可能是 SteamID 无效,请联系管理员");
        return Plugin_Handled;
    }

    int idle = RoundToFloor(GetEngineTime() - g_fLastAct[client]);
    PrintToChat(client, "[提示] SteamID: %s", g_sSteam[client]);
    PrintToChat(client, "[提示] WT: %d  等级: %d", g_iPoints[client], g_iLevel[client]);
    PrintToChat(client, "[提示] 累计有效游玩: %d 分钟,本轮进度 %d/%d 秒", g_iPlayTotal[client] / 60, g_iPlayProgress[client], g_cvReward.IntValue);
    PrintToChat(client, "[提示] 今日在线: %d 分钟,已无操作 %d 秒", g_iOnlineToday[client] / 60, idle);
    return Plugin_Handled;
}

public Action Cmd_Status(int client, int args)
{
    if (client < 1 || !IsClientInGame(client))
        return Plugin_Handled;

    char id[24];
    bool auth = GetClientAuthId(client, AuthId_SteamID64, id, sizeof(id), true);
    int flags = GetUserFlagBits(client);
    ReplyToCommand(client, "[QW 状态] Steam 验证：%s | SteamID64：%s", auth ? "通过" : "等待/失败", auth ? id : "暂不可用");
    ReplyToCommand(client, "[QW 状态] 存档：%s | 管理员检查：%s | 权限位：%d", g_bLoaded[client] ? "已加载" : (g_bLoading[client] ? "加载中" : "未加载"), g_bAdminCheckDone[client] ? "已完成" : "未完成", flags);
    ReplyToCommand(client, "[QW 状态] Root=%s Generic=%s Cheats=%s", (flags & ADMFLAG_ROOT) ? "是" : "否", (flags & ADMFLAG_GENERIC) ? "是" : "否", (flags & ADMFLAG_CHEATS) ? "是" : "否");
    return Plugin_Handled;
}

public Action Cmd_Test(int client, int args)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsFakeClient(i))
            continue;

        char id[24], idv[24];
        bool ok = GetClientAuthId(i, AuthId_SteamID64, id, sizeof(id), false);
        bool valid = GetClientAuthId(i, AuthId_SteamID64, idv, sizeof(idv), true);
        ReplyToCommand(client, "[提示] %N | ID: %s | Steam 验证: %s | 存档: %s",
            i, ok ? id : "无法获取", valid ? "通过" : "未通过", g_bLoaded[i] ? "已加载" : "未加载");
    }
    return Plugin_Handled;
}


int CountTeam()
{
    int n = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (IsSurvivorAlive(i) && (IsFakeClient(i) || g_bLoaded[i]))
            n++;
    }
    return n;
}

bool TeamCanReceive(int client, int s)
{
    if (!IsSurvivorAlive(client) || (!IsFakeClient(client) && !g_bLoaded[client]))
        return false;

    if (g_ShType[s] == 7)
    {
        int weapon = GetPlayerWeaponSlot(client, 0);
        if (weapon <= MaxClients)
            return false;
        if (GetEntProp(weapon, Prop_Send, "m_upgradeBitVec") & 4)
            return false;
    }
    return true;
}

int CountTeamFor(int s)
{
    int n = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (TeamCanReceive(i, s))
            n++;
    }
    return n;
}

void ShowBuyMode(int client, int s)
{
    int n = CountTeamFor(s);
    char l1[64], l2[96];
    Format(l1, sizeof(l1), "个人购买(%d WT)", g_ShPrice[s]);
    Format(l2, sizeof(l2), "团队购买(%d 人,共 %d WT,由你付款)", n, g_ShPrice[s] * n);

    Menu m = new Menu(BuyModeHandler);
    m.SetTitle("%s\n选择购买方式", g_ShName[s]);
    m.AddItem("p", l1);
    m.AddItem("t", l2);
    m.ExitBackButton = true;
    m.Display(client, 30);
}

public int BuyModeHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[8];
        menu.GetItem(param2, info, sizeof(info));
        int s = g_iBuySel[param1];
        if (StrEqual(info, "p"))
        {
            if (TryBuy(param1, s))
                ShowShopList(param1);
        }
        else
        {
            TeamBuy(param1, s);
            ShowShopList(param1);
        }
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        ShowShopList(param1);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void TeamBuy(int client, int s)
{
    if (!g_bLoaded[client] || !IsSurvivorAlive(client))
    {
        PrintToChat(client, "[提示] 只有存活的生还者可以购买");
        return;
    }
    int n = CountTeamFor(s);
    if (n <= 0)
    {
        PrintToChat(client, "[提示] 当前没有符合条件的队友可以接收该物品");
        return;
    }
    int total = g_ShPrice[s] * n;
    if (g_iPoints[client] < total)
    {
        PrintToChat(client, "[提示] WT 不足(团队购买需要 %d = %d 人 x %d,当前 %d)", total, n, g_ShPrice[s], g_iPoints[client]);
        return;
    }

    g_bFree = true;
    g_iBuyer = client;
    g_iTeamOk = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (TeamCanReceive(i, s))
            TryBuy(i, s);
    }
    g_bFree = false;

    int cost = g_ShPrice[s] * g_iTeamOk;
    if (cost > 0)
        AddWT(client, -cost);
    PrintToChat(client, "[提示] 团队购买 %s:成功 %d/%d 人,花费 %d WT,剩余 %d WT", g_ShName[s], g_iTeamOk, n, cost, g_iPoints[client]);
    LogMessage("[提示] 团队购买: %N %s 成功 %d/%d 人 花费 %d WT", client, g_ShKey[s], g_iTeamOk, n, cost);
}

#define SP_COUNT 49

char g_SpKey[SP_COUNT][28] = {
    "smg", "smg_silenced", "smg_mp5", "pumpshotgun", "shotgun_chrome", "autoshotgun", "shotgun_spas",
    "rifle", "rifle_ak47", "rifle_desert", "rifle_sg552", "hunting_rifle", "sniper_military",
    "sniper_scout", "sniper_awp", "grenade_launcher", "rifle_m60", "pistol", "pistol_magnum",
    "baseball_bat", "cricket_bat", "crowbar", "electric_guitar", "fireaxe", "frying_pan", "golfclub",
    "katana", "knife", "machete", "pitchfork", "shovel", "tonfa", "chainsaw",
    "first_aid_kit", "defibrillator", "pain_pills", "adrenaline",
    "molotov", "pipe_bomb", "vomitjar",
    "laser_sight", "upgradepack_incendiary", "upgradepack_explosive", "gascan", "propanetank",
    "oxygentank", "fireworkcrate", "gnome", "cola_bottles"
};
char g_SpName[SP_COUNT][24] = {
    "UZI 冲锋枪", "消音冲锋枪", "MP5 冲锋枪", "木质泵动霰弹枪", "铁质泵动霰弹枪", "自动霰弹枪", "SPAS-12",
    "M16 突击步枪", "AK-47", "SCAR", "SG552", "猎枪", "军用狙击枪",
    "Scout 狙击枪", "AWP", "榴弹发射器", "M60", "手枪", "马格南",
    "棒球棍", "板球棒", "撬棍", "电吉他", "消防斧", "平底锅", "高尔夫球杆",
    "武士刀", "战斗刀", "大砍刀", "草叉", "铁锹", "警棍", "电锯",
    "急救包", "电击除颤器", "止痛药", "肾上腺素",
    "燃烧瓶", "管状炸弹", "胆汁瓶",
    "激光瞄准器", "燃烧弹药升级包", "高爆弹药升级包", "煤气罐", "丙烷气罐",
    "氧气瓶", "烟花盒", "小矮人侏儒", "可乐瓶"
};
int g_SpCat[SP_COUNT] = {
    0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0,
    1, 1, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1,
    2, 2, 2, 2,
    3, 3, 3,
    4, 4, 4, 4, 4,
    4, 4, 4, 4
};
char g_SpCatName[5][12] = { "枪械", "近战", "医疗", "投掷物", "其他" };

bool g_bGod[MAXPLAYERS + 1];
int g_iSpCat[MAXPLAYERS + 1];

bool HasPower(int client, int flag)
{
    if (client < 1)
        return false;
    int bits = GetUserFlagBits(client);
    return (bits & ADMFLAG_ROOT) != 0 || (bits & flag) != 0;
}

void SetGod(int client, bool on)
{
    g_bGod[client] = on;
    if (IsClientInGame(client) && IsPlayerAlive(client))
        SetEntProp(client, Prop_Data, "m_takedamage", on ? 0 : 2, 1);
    PrintToChat(client, "[提示] 无敌已%s", on ? "开启" : "关闭");
}

public Action Timer_God(Handle timer)
{
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!g_bGod[i])
            continue;
        if (!IsClientInGame(i))
        {
            g_bGod[i] = false;
            continue;
        }
        if (IsPlayerAlive(i))
            SetEntProp(i, Prop_Data, "m_takedamage", 0, 1);
    }
    return Plugin_Continue;
}

public Action Cmd_God(int client, int args)
{
    if (client < 1)
        return Plugin_Handled;
    SetGod(client, !g_bGod[client]);
    return Plugin_Handled;
}

bool SpawnItemFor(int client, int i)
{
    if (g_SpCat[i] == 1 && !StrEqual(g_SpKey[i], "chainsaw"))
        return GiveMelee(client, g_SpKey[i]);

    if (StrEqual(g_SpKey[i], "laser_sight"))
    {
        int weapon = GetPlayerWeaponSlot(client, 0);
        if (weapon <= MaxClients || (GetEntProp(weapon, Prop_Send, "m_upgradeBitVec") & 4))
            return false;
        CheatCmd(client, "upgrade_add", "LASER_SIGHT");
        return true;
    }

    char cls[48];
    Format(cls, sizeof(cls), "weapon_%s", g_SpKey[i]);
    int ent = GivePlayerItem(client, cls);
    if (ent > MaxClients)
        return true;
    ent = SpawnAtFeet(client, cls);
    return ent > MaxClients && IsValidEntity(ent);
}

public Action Cmd_System(int client, int args)
{
    if (client < 1)
        return Plugin_Handled;
    ShowSystem(client);
    return Plugin_Handled;
}

void ShowSystem(int client)
{
    bool cheat = HasPower(client, ADMFLAG_CHEATS);
    bool root = HasPower(client, ADMFLAG_ROOT);
    char label[48];

    Menu m = new Menu(SystemHandler);
    m.SetTitle("管理员系统 [!system]\n你的 WT: %d", g_iPoints[client]);

    Format(label, sizeof(label), "无敌: %s", g_bGod[client] ? "开" : "关");
    m.AddItem("god", label, cheat ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.AddItem("spawn", "刷物品", cheat ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.AddItem("heal", "全员回满血", cheat ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.AddItem("wt_me", "自己 +10000 WT", root ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.AddItem("wt_all", "全体真人 +10000 WT", root ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.AddItem("inv_fill", "自己仓库全部补满", root ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.AddItem("ammo", "自己备弹存储 +500", root ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.AddItem("rch", "发放章节奖励", root ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.AddItem("rcm", "发放救援奖励", root ? ITEMDRAW_DEFAULT : ITEMDRAW_DISABLED);
    m.AddItem("reload", "重读价格配置");
    m.AddItem("debug", "开关计时调试面板");
    m.AddItem("shop", "打开余烬商行");
    m.Display(client, 120);
}

public int SystemHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[16];
        menu.GetItem(param2, info, sizeof(info));
        int c = param1;

        if (StrEqual(info, "shop"))
        {
            ShowShop(c);
            return 0;
        }
        if (StrEqual(info, "spawn"))
        {
            if (HasPower(c, ADMFLAG_CHEATS))
                ShowSpawnCat(c);
            return 0;
        }

        if (StrEqual(info, "god") && HasPower(c, ADMFLAG_CHEATS))
        {
            SetGod(c, !g_bGod[c]);
        }
        else if (StrEqual(info, "heal") && HasPower(c, ADMFLAG_CHEATS))
        {
            for (int i = 1; i <= MaxClients; i++)
            {
                if (IsSurvivorAlive(i))
                    CheatCmd(i, "give", "health");
            }
            PrintToChat(c, "[提示] 已为全体存活生还者回满血");
        }
        else if (StrEqual(info, "wt_me") && HasPower(c, ADMFLAG_ROOT))
        {
            AddWT(c, 10000);
            PrintToChat(c, "[提示] WT +10000,当前 %d", g_iPoints[c]);
        }
        else if (StrEqual(info, "wt_all") && HasPower(c, ADMFLAG_ROOT))
        {
            for (int i = 1; i <= MaxClients; i++)
            {
                if (IsClientInGame(i) && !IsFakeClient(i) && g_bLoaded[i])
                    AddWT(i, 10000);
            }
            PrintToChat(c, "[提示] 已给全体真人 +10000 WT");
        }
        else if (StrEqual(info, "inv_fill") && HasPower(c, ADMFLAG_ROOT))
        {
            for (int i = 0; i < ITEM_COUNT; i++)
            {
                g_Inv[c][i] = g_ItemCap[i];
                SaveItem(c, i);
            }
            PrintToChat(c, "[提示] 仓库已全部补满");
        }
        else if (StrEqual(info, "ammo") && HasPower(c, ADMFLAG_ROOT))
        {
            g_iAmmoStore[c] += 500;
            SaveAmmo(c);
            PrintToChat(c, "[提示] 备弹存储 +500,共 %d 发", g_iAmmoStore[c]);
        }
        else if (StrEqual(info, "rch") && HasPower(c, ADMFLAG_ROOT))
        {
            RewardAll(g_iRewardChapter, "管理员发放章节奖励");
        }
        else if (StrEqual(info, "rcm") && HasPower(c, ADMFLAG_ROOT))
        {
            GiveRescueReward();
        }
        else if (StrEqual(info, "reload"))
        {
            LoadPrices();
            PrintToChat(c, "[提示] 价格配置已重新读取");
        }
        else if (StrEqual(info, "debug"))
        {
            g_bDebug[c] = !g_bDebug[c];
            PrintToChat(c, "[提示] 调试面板: %s", g_bDebug[c] ? "开启" : "关闭");
        }
        ShowSystem(c);
    }
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowSpawnCat(int client)
{
    Menu m = new Menu(SpawnCatHandler);
    m.SetTitle("刷物品 - 选择分类");
    for (int i = 0; i < 5; i++)
    {
        char info[8];
        IntToString(i, info, sizeof(info));
        m.AddItem(info, g_SpCatName[i]);
    }
    m.ExitBackButton = true;
    m.Display(client, 60);
}

public int SpawnCatHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[8];
        menu.GetItem(param2, info, sizeof(info));
        g_iSpCat[param1] = StringToInt(info);
        ShowSpawnList(param1);
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        ShowSystem(param1);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

void ShowSpawnList(int client)
{
    int cat = g_iSpCat[client];
    Menu m = new Menu(SpawnListHandler);
    m.SetTitle("刷物品 - %s", g_SpCatName[cat]);
    for (int i = 0; i < SP_COUNT; i++)
    {
        if (g_SpCat[i] != cat)
            continue;
        char info[8];
        IntToString(i, info, sizeof(info));
        m.AddItem(info, g_SpName[i]);
    }
    m.ExitBackButton = true;
    m.Display(client, 60);
}

public int SpawnListHandler(Menu menu, MenuAction action, int param1, int param2)
{
    if (action == MenuAction_Select)
    {
        char info[8];
        menu.GetItem(param2, info, sizeof(info));
        int i = StringToInt(info);
        if (!HasPower(param1, ADMFLAG_CHEATS))
            PrintToChat(param1, "[提示] 没有权限");
        else if (!IsSurvivorAlive(param1))
            PrintToChat(param1, "[提示] 需要存活的生还者");
        else if (i >= 0 && i < SP_COUNT)
        {
            if (SpawnItemFor(param1, i))
                PrintToChat(param1, "[提示] 已获得 %s", g_SpName[i]);
            else
                PrintToChat(param1, "[提示] %s 发放失败", g_SpName[i]);
        }
        ShowSpawnList(param1);
    }
    else if (action == MenuAction_Cancel && param2 == MenuCancel_ExitBack)
        ShowSpawnCat(param1);
    else if (action == MenuAction_End)
        delete menu;
    return 0;
}

bool IsUpgradeItem(int s)
{
    return g_ShType[s] == 7 || StrContains(g_ShKey[s], "upgradepack") == 0;
}

public Action Timer_Welcome(Handle timer, any userid)
{
    int c = GetClientOfUserId(userid);
    if (c > 0 && IsClientInGame(c) && g_bLoaded[c])
        PrintToChat(c, "[提示] 存档已加载,WT: %d,输入 !qw 打开菜单", g_iPoints[c]);
    return Plugin_Stop;
}

void TeamAmmo(int client, int amount)
{
    if (!g_bLoaded[client] || !IsSurvivorAlive(client))
    {
        PrintToChat(client, "[提示] 只有存活的生还者可以购买");
        return;
    }
    int n = CountTeam();
    int maxCost = amount * g_iAmmoPrice * n;
    if (g_iPoints[client] < maxCost)
    {
        PrintToChat(client, "[提示] WT 不足(团队备弹最多需要 %d,当前 %d)", maxCost, g_iPoints[client]);
        return;
    }

    int cost = 0;
    int ok = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsSurvivorAlive(i) || !(IsFakeClient(i) || g_bLoaded[i]))
            continue;

        int add = FillAmmo(i, amount);
        if (IsFakeClient(i))
        {
            if (add > 0)
            {
                cost += add * g_iAmmoPrice;
                ok++;
            }
            continue;
        }

        if (add < 0)
            add = 0;
        int overflow = amount - add;
        g_iAmmoStore[i] += overflow;
        SaveAmmo(i);
        cost += amount * g_iAmmoPrice;
        ok++;
        if (i != client)
            PrintToChat(i, "[提示] 队友为你购买了 %d 发备弹(装填 %d,存入仓库 %d)", amount, add, overflow);
    }

    if (cost > 0)
        AddWT(client, -cost);
    PrintToChat(client, "[提示] 团队备弹:%d/%d 人收到,花费 %d WT,剩余 %d WT", ok, n, cost, g_iPoints[client]);
    LogMessage("[提示] 团队备弹: %N 每人 %d 发 成功 %d/%d 花费 %d WT", client, amount, ok, n, cost);
}
