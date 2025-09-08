class gbx_MPDebriefingServer extends gbx_MPDebriefing;

var automated moSpinListControl		spnNextMission;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnAButtonEvent = OnAButton;
	OnXButtonEvent = OnXButton;

	spnNextMission.SetCaption(StringNextMission);
	class'gbx_CreateMatchBase'.Static.FillMissionList(spnNextMission);
	SetNextMapName(PlayerOwner().Level.GetLevelFileName());
  
	class'GameService.GameService'.static.FinishMatch();
}

function OnAButton()
{
	local string nextmap;

	nextmap = GetNextMapName() $ "?wascycle=1" $ GetHostAuthString(Controller);

	Controller.PlayClickSound(EClickSound.CS_Click);	

	log(self $ " gbx_MPDebriefingServer::OnAButton() Proceeding to next map: " $ nextmap, 'JWS');
	PlayerOwner().Level.ServerTravel(nextmap, false);
	PlayerOwner().ClientCloseMenu(true,,true);
}

function OnXButton()
{
	Controller.PlayClickSound(EClickSound.CS_Click);
	Controller.OpenMenu("GUI.gbx_MPDebriefingChooseMission", GetNextMapName());
}

function Timer()
{
	Super.Timer();

	PlayerOwner().GameReplicationInfo.NextMapName = GetNextMapName();
}

function SetNextMapName(string s)
{
  	local int index;

	index = spnNextMission.MySpinListControl.Find(s, true);
	if (index != -1)
		spnNextMission.SetIndex(index);
}

function string GetNextMapName()
{
	return spnNextMission.GetExtra();
}

function ProcessChatCommand(string text)
{
	local string PlayerName;
	local string ChatCommand;

	if (Left(text, 1) == "/")
	{
		ChatCommand = Right(text, (Len(text)-1));

		if (Left(ChatCommand, 4) ~= "kick")
		{
			PlayerName = Right(ChatCommand, (Len(ChatCommand)-5)); // length of the word kick plus the space

			if (PlayerName == "")
			{
				ProcessChatCommand("/help");
			}
			else
			{
				txtChatBox.AddText("Kicked " $ PlayerName $ " out of the game session.");
				PlayerOwner().ConsoleCommand("kick " $ PlayerName);
			}
		}
		else if (Left(ChatCommand, 4) ~= "help")
		{
			txtChatBox.AddText("Use /kick <playername> to kick a player from the game session.");
		}
		else
		{
			txtChatBox.AddText("Unrecognized command. Use /help to get help.");
		}
	}
	else
	{
		Super.ProcessChatCommand(text);
	}
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_MPDebriefingChooseMission");
}

defaultproperties
{
	ACaption="Continue"
	XCaption="New Mission"

	Begin Object Class=moSpinListControl Name=cspnNextMission
		bFocusOnWatch=true
		LabelJustification=TXTA_Right
		CaptionWidth=0.50
		ComponentWidth=0.45
		WinWidth=0.90
		WinHeight=0.052000
		WinLeft=0.050
		WinTop=0.57000
		bHeightFromComponent=false
	End Object
	spnNextMission=cspnNextMission
}