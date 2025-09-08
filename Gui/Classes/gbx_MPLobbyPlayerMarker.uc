class gbx_MPLobbyPlayerMarker extends GUIMultiComponent
	Native;


enum ELobbyMarkerPos
{
	LMP_TopLeft,
	LMP_BottomLeft,
	LMP_BottomRight,
	LMP_TopRight,
	LMP_None,
};

var gbx_MPLobby						MyLobby;
var PlayerReplicationInfo			MyPlayer;
var PlayerController				MyPC;
var ELobbyMarkerPos					MyMarkerPos;


// used to track which player slot we're attached to.  If non-local,
// this value is derived from the playerReplicationInfo.  If local, this value
// is authoritative, after the initial assignment from the server.
var int								MyPlayerSlot;

var bool							bIsLocal;
var bool							bTouched;
var bool							bIsAttached;	// mirror of the playerrepinfo so we can toggle the attachment

var localized string				StrPlayerNum;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	MyLobby = gbx_MPLobby(MenuOwner);
	SetPlayer(None);
}

function bool SetPlayer(PlayerReplicationInfo pri)
{
	local PlayerController PC;

	// validate what we're trying to do...
	if ((PRI != None) && PRI.bBot)
	{
		PRI = None;
	}

	bTouched = true;

	if ((MyPlayer == pri) && (MyPlayer != None) && (MyPC == None))
	{
		PC = class'gbx_MPLobbyPlayer'.static.FindPlayerControllerForPRI(PlayerOwner(), PRI);
		if (PC != None)
		{
			GUILog("SetPlayer(): Player " $ MyPlayer.PlayerName $ " had no player controller but now he does!");
			MyPlayer = None;
		}
	}

	if (MyPlayer != pri)
	{
		bIsLocal = false;

		if (pri == None)
		{
			KillTimer();

			MyLobby.AttachMarkerToSlot(self);
		}
		else
		{
			MyPC = class'gbx_MPLobbyPlayer'.static.FindPlayerControllerForPRI(PlayerOwner(), PRI);
			bIsLocal = Viewport(MyPC.Player) != None;

			if (bIsLocal && (MyLobby.FindPlayerMarkerForController(MyPC.Player.GamePadIndex) != -1))
			{
				GUILog("gbx_MPLobbyPlayerMarker::Deferring player -" @pri $" GamePadIndex=" $MyPC.Player.GamePadIndex);
				pri = None;
				bTouched = false;
				bIsLocal = false;
				MyPC = None;
			}
			else
			{
				GUILog("gbx_MPLobbyPlayerMarker::SetPlayer -" @pri $"(local=" $bIsLocal $") Using PC=" @MyPC);
				if (bIsLocal)
				{
					GUILog("gbx_MPLobbyPlayerMarker::SetPlayer - MyControllerIndex=" $MyPC.Player.GamePadIndex);
				}

				// get the player slot from the pri
				MyPlayerSlot = pri.LobbyPlayerSlot;

				Show();
				SetTimer(0.1, true);
			}
		}

		MyPlayer = pri;
	}

	if ((pri == None) && bVisible)
	{
		Hide();
	}

	return PRI != None;
}

function string GetPlayerNumString()
{
	if (bIsLocal)
	{
		return String(GetMarkerController()+1) $ StrPlayerNum;
	}

	return "";
}

function int GetClientIndex()
{
	if (MyPlayer != None)
		return MyPlayer.LobbyClientNum - 1;

	return 0;
}

function bool InUse()
{
	return MyPlayer != None;
}

function int GetMarkerController()
{
	if ((MyPlayer != None) && bIsLocal && (MyPC != None))
		return MyPC.Player.GamePadIndex;

	return -1;
}

function bool IsController(int ControllerNum)
{
	if (ControllerNum == -1)
		return false;

	return GetMarkerController() == ControllerNum;
/*
	local bool result;

	if (InUse())
		result = bIsLocal && (ControllerNum == MyControllerIndex);

	return result;
*/
}

function Timer()
{
	local bool bOldAttached;

	if (InUse())
	{
		if (!bIsLocal)
		{
			// if remote, update the player slot
			if (MyPlayerSlot != MyPlayer.LobbyPlayerSlot)
			{
				// this nonsense is needed to properly set/reset in the case where players change slots while the user
				// is viewing another menu on top of the lobby.
				GUILog("Player slot change detected");
				bOldAttached = MyPlayer.bLobbyAttached;
				MyPlayer.bLobbyAttached = false;
				bIsAttached = false;

				MyPlayerSlot = MyPlayer.LobbyPlayerSlot;
				MyLobby.AttachMarkerToSlot(self);
				MyLobby.BindMarkerToSlot(self);

				MyPlayer.bLobbyAttached = bOldAttached;
				if (MyPlayer.bLobbyAttached)
				{
					MyLobby.AttachMarkerToSlot(self);
					bIsAttached = true;
				}
			}
		}

		// if we become attached, hide; if unattached, show again
		if (MyPlayer.bLobbyAttached && !bIsAttached)
		{
			MyPlayerSlot = MyPlayer.LobbyPlayerSlot;
			MyLobby.AttachMarkerToSlot(self);
			bIsAttached = true;

			if (bIsLocal)
			{
				Controller.PlayClickSound(EClickSound.CS_Click);
			}
		}
		else if (!MyPlayer.bLobbyAttached && bIsAttached)
		{
			MyPlayerSlot = MyPlayer.LobbyPlayerSlot;
			MyLobby.AttachMarkerToSlot(self);
			bIsAttached = false;

			if (bIsLocal)
			{
				Controller.PlayClickSound(EClickSound.CS_Back);
			}
		}
	}
}

// =======================================================================================================================================================
// marker position and slot modification
// =======================================================================================================================================================
function SetMarkerPos(ELobbyMarkerPos pos)
{
	MyMarkerPos = pos;
	MyLobby.BindMarkerToSlot(self);
}

function SetPlayerSlot(int newSlot)
{
	if (InUse())
	{
		// we'll adjust local immediately
		if (bIsLocal)
		{
			MyPlayerSlot = newSlot;
			MyLobby.BindMarkerToSlot(self);
		}

		// replicate too
		MyPlayer.SetLobbyPlayerSlot(newSlot);
	}
}

// =======================================================================================================================================================
// attachment state test/modification
// =======================================================================================================================================================
function bool IsAttached()
{
	if (InUse())
		return MyPlayer.bLobbyAttached;
	else
		return false;
}

function AttachToSlot(bool bAttach)
{
	if (InUse())
	{
		MyPlayer.SetLobbyAttached(bAttach);
	}
}

function bool IsTeamGerman()
{
	if (InUse())
		return MyPlayer.IsTeamGerman();

	return false;
}

function bool IsTeamUSA()
{
	if (InUse())
		return MyPlayer.IsTeamUSA();

	return false;
}

defaultproperties
{
	WinWidth=0.04
	WinHeight=0.06
	WinLeft=0.0

	bIsLocal=false
	bIsAttached=false

	bAcceptsInput=false
	bTabStop=false
	bNeverFocus=true

	StrPlayerNum="P"
}
