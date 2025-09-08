class gbx_LiveFriendsList extends gbx_LiveGamerList;

static function LaunchFriendsList(GUIController C, int inPlayerIndex, optional bool bNoSound)
{
	local int cIndex;
	
	if ((inPlayerIndex >= 0) && (inPlayerIndex <= 1))
	{
		cIndex = C.GetControllerIndexForPlayer(inPlayerIndex);
		if ((cIndex != -1) && C.LiveFunc.IsSignedIn(inPlayerIndex) && !C.LiveFunc.IsGuest(inPlayerIndex))
		{
			class'GUI.gbx_LiveFriendsList'.default.PagePlayerIndex = inPlayerIndex;

			if (!bNoSound)
				C.PlayClickSound(EClickSound.CS_Click);
			C.OpenMenu("GUI.gbx_LiveFriendsList");

			class'GUI.gbx_LiveFriendsList'.default.PagePlayerIndex = -1;
		}
	}
}

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	InitExecution();
}

function InternalOnOpen()
{
    GotoState('WaitingForLogin');
}

function GetGamerList()
{
	Controller.GetGamers(Gamers, PagePlayerIndex, false);
}

function OnAccept();

// =======================================================================================================================================================
// =======================================================================================================================================================
// state logic
// =======================================================================================================================================================
// =======================================================================================================================================================
state WaitingForLogin
{
    simulated function BeginState()
    {
        SetTimer( 0.33, true );
        Timer();
    }

    simulated function Timer()
    {
        if( ConsoleCommand("XLIVE GETAUTHSTATE") == "ONLINE" )
            GotoState('LoggedIn');
    }

	function OnAccept();
}

state LoggedIn
{
    simulated function BeginState()
    {
		BeginUpdate();
    }

	function InternalOnOpen()
	{
		GUILog("LoggedIn:InternalOnOpen");
		RefreshList();
	}

	function OnAccept()
	{
		Super.OnAccept();
		Controller.OpenMenu("GUI.gbx_LiveFriendOptions");
	}
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LiveFriendOptions");
}

defaultproperties
{
	strDirtyCommand="FRIENDSISDIRTY"
	strUpdateCommand="GETFRIENDS"

	ScreenTitle="Friends List"
	TextEmptyList="Your Friends List is currently empty."
}
