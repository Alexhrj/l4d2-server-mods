#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>

#define PLUGIN_VERSION "1.0.0"
#define HOSTNAME_FILE  "configs/hostname/hostname.txt"
#define NAME_MAX       256

public Plugin myinfo =
{
	name        = "[L4D2] 中文服务器名",
	author      = "Custom",
	description = "从 UTF-8 文本读取服务器名, 支持中文",
	version     = PLUGIN_VERSION,
	url         = ""
};

ConVar g_cvHostname;

public void OnPluginStart()
{
	CreateConVar("l4d2_cnhostname_version", PLUGIN_VERSION, "中文服务器名插件版本", FCVAR_NOTIFY | FCVAR_DONTRECORD);

	g_cvHostname = FindConVar("hostname");
	if (g_cvHostname == null)
	{
		SetFailState("找不到 hostname 这个 ConVar");
		return;
	}

	RegAdminCmd("sm_hostname_reload", Cmd_Reload, ADMFLAG_RCON, "重新读取中文服务器名配置");

	ApplyHostname();
}

public void OnMapStart()
{
	ApplyHostname();

	// server.cfg 有可能在 OnMapStart 之后才执行, 延迟再设一次
	CreateTimer(10.0, Timer_Reapply, _, TIMER_FLAG_NO_MAPCHANGE);
}

public Action Timer_Reapply(Handle timer)
{
	ApplyHostname();
	return Plugin_Stop;
}

public Action Cmd_Reload(int client, int args)
{
	if (ApplyHostname())
		ReplyToCommand(client, "[CNHostname] 已重新读取服务器名");
	else
		ReplyToCommand(client, "[CNHostname] 读取失败, 请检查 %s", HOSTNAME_FILE);
	return Plugin_Handled;
}

bool ApplyHostname()
{
	char name[NAME_MAX];
	if (!ReadHostnameFile(name, sizeof(name)))
	{
		LogError("[CNHostname] 无法读取 %s, 保留当前服务器名", HOSTNAME_FILE);
		return false;
	}

	SetConVarString(g_cvHostname, name, true, true);
	PrintToServer("[CNHostname] 服务器名已设为: %s", name);
	return true;
}

bool ReadHostnameFile(char[] buffer, int maxlen)
{
	char path[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, path, sizeof(path), HOSTNAME_FILE);

	if (!FileExists(path))
	{
		LogError("[CNHostname] 找不到配置文件: %s", path);
		return false;
	}

	File f = OpenFile(path, "r");
	if (f == null)
	{
		LogError("[CNHostname] 无法打开配置文件: %s", path);
		return false;
	}

	bool found = false;
	char line[NAME_MAX];

	// 第一个非空、非注释的行就是服务器名
	while (f.ReadLine(line, sizeof(line)))
	{
		StripBOM(line);
		TrimString(line);

		if (line[0] == '\0')
			continue;
		if (line[0] == '#')
			continue;
		if (line[0] == '/' && line[1] == '/')
			continue;

		strcopy(buffer, maxlen, line);
		found = true;
		break;
	}

	delete f;
	return found;
}

// 去掉文件开头可能存在的 UTF-8 BOM (EF BB BF), 否则服名前面会多出不可见字符
void StripBOM(char[] s)
{
	int len = strlen(s);
	if (len >= 3 && s[0] == 0xEF && s[1] == 0xBB && s[2] == 0xBF)
	{
		for (int i = 3; i <= len; i++)
			s[i - 3] = s[i];
	}
}
