class SimpleAdmin extends WebApplication;

/*

[UWeb.WebServer]
Applications[0]="UWeb.SimpleAdmin"
ApplicationPaths[0]="/Admin"
bEnabled=True
DefaultApplication=0
bEnabled=True

[UWeb.SimpleAdmin]
AdminName="Admin"
AdminPassword="secret"

http://server.ip.address/Admin

*/

var config string AdminName;
var config string AdminPassword;


function string FormatString(string input, int width, optional int justify)
{
	local string output;

	output = "";

	if (Len(input) > width)
	{
		output = Left(input, width);
		return output;
	}

	if (justify == 0)  // left justified
	{
		output = input;
		while (Len(output) < width)
			output = output $ " ";
	}
	else if (justify == 1)  // right justified
	{
		while (Len(output) < (width - Len(input)))
			output = output $ " ";
		output = output $ input;
	}
	else  // center justified
	{
		while (Len(output) < ((width - Len(input)) / 2))
			output = output $ " ";
		output = output $ input;
		while (Len(output) < width)
			output = output $ " ";
	}

	return output;
}


event Query(WebRequest Request, WebResponse Response)
{
	local PlayerReplicationInfo pri;
	local int player_count;
	local string PlayerName, Kills, Deaths, Ping;
	local array<string> PlayerNames;
	local int index;
	local int num_maps;
	local string MapName;
	local string hostName;
	local string authMode;
	local string URLstring;
//	local string message;
	local string command;

	if(Request.Username != AdminName || Request.Password != AdminPassword)
	{
		Response.FailAuthentication("SimpleAdmin");
		return;
	}

	switch(Request.URI)
	{
		case "/kick.html":
			PlayerName = Request.GetVariable("PlayerToKick");
			if (PlayerName != "")
			{
				Response.SendText("Kick the following player from the server...<br><br>");
				Response.SendText("<form method=post action=yes_kick.html>");
				Response.SendText("<input type=text name=KickPlayer value=\"" $ PlayerName $ "\" readonly><br><br>");
				Response.SendText("<input type=submit name=YesName value=Yes>");
				Response.SendText("</form>");
				Response.SendText("<form method=post action=refresh.html>");
				Response.SendText("<input type=submit name=NoName value=No></form>");
			}
			else
			{
				Response.SendText("<form method=post action=refresh.html>");
				Response.SendText("<input type=submit name=HomeName value=Home></form>");
			}
			break;

		case "/yes_kick.html":
			PlayerName = Request.GetVariable("KickPlayer");
			if (PlayerName != "")
			{
				Level.Game.Kick(PlayerName);
				Response.SendText("Player \"" $ PlayerName $ "\" was kicked!<br><br>");
			}
			Response.SendText("<form method=post action=refresh.html>");
			Response.SendText("<input type=submit name=HomeName value=Home></form>");
			break;

		case "/mapchange.html":
			MapName = Request.GetVariable("MapName");
			if (MapName != "")
			{
				Response.SendText("The server will switch to the following map...<br><br>");
				Response.SendText("<form method=post action=yes_map.html>");
				Response.SendText("<input type=text name=SwitchMap value=\"" $ MapName $ "\" readonly><br><br>");
				Response.SendText("<input type=submit name=YesName value=Yes>");
				Response.SendText("</form>");
				Response.SendText("<form method=post action=refresh.html>");
				Response.SendText("<input type=submit name=NoName value=No></form>");
			}
			else
			{
				Response.SendText("<form method=post action=refresh.html>");
				Response.SendText("<input type=submit name=HomeName value=Home></form>");
			}
			break;

		case "/yes_map.html":
			MapName = Request.GetVariable("SwitchMap");
			if (MapName != "")
			{
				hostName = Level.ComputerName;

				if (Level.AuthMode == AM_SystemLink)
					authMode = "?SystemLink";
				else if (Level.AuthMode == AM_SplitScreen)
					authMode = "?SplitScreen";
				else
					hostName = class'GameService.GameService'.static.GetServerName();

				Level.ReplaceText(hostName, " ", "_");
				URLstring = MapName $ "?wascycle=1" $ authMode $ "?HostName=" $ hostName;

				Level.ServerTravel(URLstring, false);
				Response.SendText("Server is switching to \"" $ MapName $ "\"!<br><br>");
			}
			Response.SendText("<form method=post action=refresh.html>");
			Response.SendText("<input type=submit name=HomeName value=Home></form>");
			break;

/* it would be really nice if this worked...
		case "/broadcast.html":
			message = Request.GetVariable("BroadcastMessage");
			if (message != "")
			{
				Level.Game.Broadcast(Level, message);
				Response.SendText("The message \"" $ message $ "\" was broadcast to all players.<br><br>");
			}
			Response.SendText("<form method=post action=refresh.html>");
			Response.SendText("<input type=submit name=HomeName value=Home></form>");
			break;
*/

		case "/console.html":
			command = Request.GetVariable("ConsoleCommand");
			if (command != "")
			{
				Level.ConsoleCommand(command);
				Response.SendText("Console command \"" $ command $ "\" was executed.<br><br>");
			}
			Response.SendText("<form method=post action=refresh.html>");
			Response.SendText("<input type=submit name=HomeName value=Home></form>");
			break;

		case "/refresh.html":
		default:

			// give server name and current map...
			Response.SendText("<font size=3><center>Welcome to <b>" $ Level.Game.GameReplicationInfo.ServerName $ "</b></center></font><br><hr><br>");

			Response.SendText("The current game mission is <b>"$Level.Title$"</b> (map = <b>" $ Level.GetLevelFileName() $ "</b>)<br>");

			Response.SendText("MaxPlayers is <b>" $ Level.Game.MaxPlayers $ "</b><br><br>");

			// display the list of players currently on the server...
			Response.SendText("<pre><tt>Current players are:");
			Response.SendText("");

			player_count = 0;
			ForEach Level.AllActors(class'PlayerReplicationInfo', pri)
			{
				if (pri.PlayerName != "")
				{
					if (player_count == 0)
					{
						Response.SendText("Name                           Score Deaths  Ping");
						Response.SendText("------------------------------ ----- ------  ----");
					}

					PlayerNames.Length = player_count+1;  // add an entry in the array
					PlayerNames[player_count] = pri.PlayerName;

					PlayerName = FormatString(pri.PlayerName, 30, 0);  // left justify
					Kills = FormatString(string(int(pri.Score)), 3, 1);  // right justify
					Deaths = FormatString(string(int(pri.Deaths)), 3, 1);  // right justify
					Ping = FormatString(string(pri.Ping), 5, 1);  // right justify

					Response.SendText(PlayerName $ "   " $ Kills $ "    " $ Deaths $ " " $ Ping);

					player_count++;
				}
			}

			if (player_count == 0)  // no players found?
			{
				Response.SendText("No players are currently on this server");
			}

			Response.SendText("</tt></pre>");
			Response.SendText("<br>");

			Response.SendText("<form method=post action=refresh.html>");
			Response.SendText("<input type=submit name=RefreshName value=Refresh></form><br>");

			Response.SendText("<hr>");

			// display a list of players that can be kicked off of the server...
			if (player_count > 0)
			{
				Response.SendText("<br>Kick a Player list (select player to kick from server):<br><br>");

				Response.SendText("<form method=post action=kick.html>");
				Response.SendText("<select name=PlayerToKick>");
				for (index = 0; index < PlayerNames.Length; index++)
				{
					if (index == 0)
						Response.SendText("<option value=\"" $ PlayerNames[index] $ "\" selected>" $ PlayerNames[index]);
					else
						Response.SendText("<option value=\"" $ PlayerNames[index] $ "\">" $ PlayerNames[index]);
				}
				Response.SendText("</select><br><br>");
				Response.SendText("<input type=submit name=KickName value=KickPlayer>");
				Response.SendText("</form><br>");

				Response.SendText("<hr>");
			}

			// display a list of missions/maps that can be switched to...
			num_maps = class'Gameplay.gbxMPMissionList'.static.GetMissionCount();

			Response.SendText("<br>Change to another mission (select mission/map to switch to):<br><br>");

			Response.SendText("<form method=post action=mapchange.html>");
			Response.SendText("<select name=MapName>");
			for (index = 0; index < num_maps; index++)
			{
				if (index == 0)
					Response.SendText("<option value=\"" $ class'Gameplay.gbxMPMissionList'.static.GetMap(index) $ "\" selected>" $ class'Gameplay.gbxMPMissionList'.static.GetMissionName(index) $ " (map=" $ class'Gameplay.gbxMPMissionList'.static.GetMap(index) $ ")");
				else
					Response.SendText("<option value=\"" $ class'Gameplay.gbxMPMissionList'.static.GetMap(index) $ "\">" $ class'Gameplay.gbxMPMissionList'.static.GetMissionName(index) $ " (map=" $ class'Gameplay.gbxMPMissionList'.static.GetMap(index) $ ")");
			}
			Response.SendText("</select><br><br>");
			Response.SendText("<input type=submit name=MapChangeName value=ChangeToMap>");
			Response.SendText("</form><br>");

			Response.SendText("<hr>");


/* it would be really nice if this worked...
			// broadcast a message to all players...
			Response.SendText("<br>Send a text message to all players:");

			Response.SendText("<form method=post action=broadcast.html>");
			Response.SendText("<input type=edit size=80 name=BroadcastMessage><br><br>");
			Response.SendText("<input type=submit name=BroadcastName value=SendMessage>");
			Response.SendText("</form>");

			Response.SendText("<hr>");
*/

			// allow the server Admin to enter a console command...
			Response.SendText("<br>Enter a Console Command:");

			Response.SendText("<form method=post action=console.html>");
			Response.SendText("<input type=edit size=80 name=ConsoleCommand><br><br>");
			Response.SendText("<input type=submit name=ConsoleName value=Execute>");
			Response.SendText("</form><br>");

			Response.SendText("<br>");
			break;
	}
}

defaultproperties
{
	AdminName="Admin"
	AdminPassword="secret"
}
