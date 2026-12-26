#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdkhooks>

#define PLUGIN_VERSION "0.1.0"

public Plugin myinfo =
{
	name        = "[L4D2] 队友伤害管理",
	author      = "Custom",
	description = "管理员按玩家单独关闭/开启队友伤害",
	version     = PLUGIN_VERSION,
	url         = ""
};

// true = 该玩家已关闭队友伤害 (他打队友无伤害, 队友打他也无伤害)
bool g_bFFOff[MAXPLAYERS + 1];

public void OnPluginStart()
{
	LoadTranslations("common.phrases");

	CreateConVar("l4d2_ff_version", PLUGIN_VERSION, "队友伤害管理插件版本", FCVAR_NOTIFY | FCVAR_DONTRECORD);

	RegAdminCmd("sm_ff", Cmd_FF, ADMFLAG_GENERIC, "!ff <玩家|@all> [on|off] 开启或关闭队友伤害, 不写 on/off 则切换");
	RegAdminCmd("sm_fflist", Cmd_List, ADMFLAG_GENERIC, "查看所有玩家的队友伤害状态");

	// 插件中途加载时, 已经在服务器里的玩家也要挂钩子
	for (int i = 1; i <= MaxClients; i++)
	{
		g_bFFOff[i] = false;
		if (IsClientInGame(i))
			SDKHook(i, SDKHook_OnTakeDamage, OnTakeDamage);
	}
}

public void OnClientPutInServer(int client)
{
	g_bFFOff[client] = false;
	SDKHook(client, SDKHook_OnTakeDamage, OnTakeDamage);
}

public void OnClientDisconnect(int client)
{
	g_bFFOff[client] = false;
}

// 只有"生还者打生还者"这种伤害才归队友伤害管
public Action OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage,
	int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	if (victim < 1 || victim > MaxClients)
		return Plugin_Continue;
	if (attacker < 1 || attacker > MaxClients)
		return Plugin_Continue;
	if (attacker == victim)
		return Plugin_Continue;
	if (!IsClientInGame(victim) || !IsClientInGame(attacker))
		return Plugin_Continue;
	if (GetClientTeam(victim) != 2 || GetClientTeam(attacker) != 2)
		return Plugin_Continue;

	// 攻击方或被打的一方, 只要有一边关了队友伤害, 这次伤害就不生效
	if (g_bFFOff[attacker] || g_bFFOff[victim])
		return Plugin_Handled;

	return Plugin_Continue;
}

public Action Cmd_FF(int client, int args)
{
	if (args < 1)
	{
		ReplyToCommand(client, "用法: !ff <玩家|@all> [on|off]  — 不写 on/off 表示切换; 例: !ff Nick off");
		return Plugin_Handled;
	}

	char pattern[64];
	GetCmdArg(1, pattern, sizeof(pattern));

	int targets[MAXPLAYERS];
	char name[MAX_TARGET_LENGTH];
	bool multi;
	int count = ProcessTargetString(pattern, client, targets, sizeof(targets),
		COMMAND_FILTER_CONNECTED, name, sizeof(name), multi);

	if (count <= 0)
	{
		ReplyToTargetError(client, count);
		return Plugin_Handled;
	}
	if (count > 1 && !multi)
	{
		ReplyToCommand(client, "[队友伤害] 有多个玩家匹配 %s, 请写全名或 SteamID", pattern);
		return Plugin_Handled;
	}

	// -1 = 切换, 0 = 强制开启, 1 = 强制关闭
	int mode = -1;
	if (args >= 2)
	{
		char arg[16];
		GetCmdArg(2, arg, sizeof(arg));

		if (StrEqual(arg, "on", false) || StrEqual(arg, "1", false) || StrEqual(arg, "开", false))
			mode = 0;
		else if (StrEqual(arg, "off", false) || StrEqual(arg, "0", false) || StrEqual(arg, "关", false))
			mode = 1;
		else
		{
			ReplyToCommand(client, "[队友伤害] 第二个参数只能是 on 或 off");
			return Plugin_Handled;
		}
	}

	for (int i = 0; i < count; i++)
	{
		int target = targets[i];

		bool off = (mode == -1) ? !g_bFFOff[target] : (mode == 1);
		g_bFFOff[target] = off;

		if (off)
			PrintToChat(target, "\x04[队友伤害]\x01 已对你关闭: 你打队友不掉血, 队友打你也不掉血");
		else
			PrintToChat(target, "\x04[队友伤害]\x01 已对你开启");

		if (target != client)
			ReplyToCommand(client, "[队友伤害] %N: %s", target, off ? "已关闭" : "已开启");
	}

	return Plugin_Handled;
}

public Action Cmd_List(int client, int args)
{
	int shown = 0;
	for (int i = 1; i <= MaxClients; i++)
	{
		if (!IsClientInGame(i) || IsFakeClient(i))
			continue;

		ReplyToCommand(client, "[队友伤害] %N: %s", i, g_bFFOff[i] ? "关闭" : "开启");
		shown++;
	}

	if (shown == 0)
		ReplyToCommand(client, "[队友伤害] 当前没有真人玩家");

	return Plugin_Handled;
}
