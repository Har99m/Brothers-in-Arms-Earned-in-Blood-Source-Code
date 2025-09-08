class gbx_LivePlayersList extends gbx_LiveGamerList;

var() localized string			StringKickPlayer;
var() localized string			TextHintPlayerFriend;
var() localized string			TextHintPlayerNone;
var() localized string			TextHintPlayerInSession;

static function LaunchPlayersList(GUIController C, int inPlayerIndex, optional bool bNoSound)
{
	local int cIndex;
	
	if ((inPlayerIndex >= 0) && (inPlayerIndex <= 1))
	{
		cIndex = C.GetControllerIndexForPlayer(inPlayerIndex);
		if ((cIndex != -1) && C.LiveFunc.IsSignedIn(inPlayerIndex) && !C.LiveFunc.IsGuest(inPlayerIndex))
		{
			class'GUI.gbx_LivePlayersList'.default.PagePlayerIndex = inPlayerIndex;

			if (!bNoSound)
				C.PlayClickSound(EClickSound.CS_Click);
			C.OpenMenu("GUI.gbx_LivePlayersList");

			class'GUI.gbx_LivePlayersList'.default.PagePlayerIndex = -1;
		}
	}
}


function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
/*
	if (!class'GUI.gbx_MenuDebug'.Default.bEnableDebug)
	{
		OnXButtonEvent = KickPlayer;
	}
*/
}

/*
function GamerSelected(int index)
{
	Super.GamerSelected(index);

	if (!class'GUI.gbx_MenuDebug'.Default.bEnableDebug)
	{
		if (PlayerOwner().Level.NetMode == NM_ListenServer)
		{
			GUILog("GamerSelected" @index);
			if ((index >= 0) && (index < Gamers.Length))
			{
				if (GamerInCurrentGame(Gamers[index]))
				{
					SetupXButton(StringKickPlayer);
					return;
				}
			}
		}

		SetupXButton();
	}
}
*/
function GetGamerList()
{
	Controller.GetGamers(Gamers, PagePlayerIndex, true);
}

function OnAccept()
{
	Super.OnAccept();
	Controller.OpenMenu("GUI.gbx_LivePlayerOptions");
}

function OnFriends()
{
	class'gbx_LiveFriendsList'.static.LaunchFriendsList(Controller, PagePlayerIndex);
}

/*
function KickPlayer()
{
	GUILog("KickPlayer" @Gamers[GamerList.List.Index].NickName);

	// TODO: display kick confirm dialog
	Controller.PlayClickSound(EClickSound.CS_Click);
	ConsoleCommand("Kick" @ Gamers[GamerList.List.Index].NickName);
}
*/

function InternalOnOpen()
{
	BeginUpdate();
}

function bool GamerInCurrentGame( Gamer G )
{
	return (G.bIsActivePlayer != 0);
}

function GetGamerSortKey( out Gamer G )
{
    local int rc;
    
    rc = 0;
    if (G.bIsActivePlayer != 0)
		rc = rc | 0x0010000;

	rc += G.iPlayerListIndex;

	G.iSortKey = rc;
}

function ELiveIcon GetPresenceIcon( out Gamer G )
{
    if( G.bReceivedRequest != 0 )
        return( LI_FRIEND_RECEIVED );
    else if( G.bSentRequest != 0 )
        return( LI_FRIEND_SENT );
    else if((G.bIsFriend != 0) && (G.bOnline != 0))
        return( LI_FRIEND );
    else
        return( LI_OFFLINE );
//    else if( G.bOnline != 0 )
//        return( LI_ONLINE );
}

function Color GetIconColor( Gamer G )
{
	if (GamerInCurrentGame(G))
		return LiveIconColors[ELiveIconColor.LIC_PLAYING];
	else if (G.bOnline != 0)
		return LiveIconColors[ELiveIconColor.LIC_ONLINE];
	else if ((G.bIsFriend != 0) || (G.bReceivedRequest != 0) || (G.bSentRequest != 0) )
		return LiveIconColors[ELiveIconColor.LIC_OFFLINE];

	return LiveIconColors[ELiveIconColor.LIC_UNKNOWN];
}

function string GetOnlineLabel( Gamer G )
{
	if (GamerInCurrentGame(G))
		return TextPlaying;
	else if (G.bOnline != 0)
		return TextOnline;

	return TextOffline;
}

function GetOnlineIcon( Gamer G, out Canvas.CanvasIcon result)
{
	local ELiveIcon pIcon;

	if (((G.bIsFriend != 0) && (G.bOnline != 0)) || (G.bReceivedRequest != 0) || (G.bSentRequest != 0) )
		pIcon = LI_FRIEND;
	else
		pIcon = LI_OFFLINE;

	CopyCanvasIcon(pIcon, result);
	result.DrawColor = GetIconColor(G);
}

function GetInfoText( out Gamer G, out String S )
{
	if (GamerInCurrentGame(G))
	{
        S = TextHintPlayerInSession;
	}
	else
	{
		if( G.bOnline == 0 )
		{
			S = TextHintOffline;
		}
		else if( G.bIsFriend != 0 )
		{
			if (G.bPlaying != 0)
				S = TextHintPlaying;
			else
				S = TextHintOnline;
		}
		else
		{
			S = TextHintOnline;
		}
	}

    if( G.bIsFriend == 0 )
    {
        if( G.bSentRequest != 0 )
            S = S @ TextHintSentFriend @ TextHintCancel;
        else if( G.bReceivedRequest != 0 )
            S = S @ TextHintReceivedFriend @ TextHintAccept;

		ReplaceText(S, "<P_OR_F>", StrTextHintPlayer);
    }
	else
	{
		ReplaceText(S, "<P_OR_F>", StrTextHintFriend);
	}

	if( (G.bReceivedRequest != 0) || (G.bSentRequest != 0) || (G.bIsFriend != 0))
		S = S @ TextHintPlayerFriend;
    else
		S = S @ TextHintPlayerNone;

	S = CapsL(S);
	ReplaceText( S, "<GAME>", "\"" $G.GameTitle $"\"");
}

static function PreloadMenu(GUIController C)
{
	Super.PreloadMenu(C);

	C.PreloadMenu("GUI.gbx_LivePlayerOptions");
}

defaultproperties
{
	strDirtyCommand="PLAYERSISDIRTY"
	strUpdateCommand="GETPLAYERS"

	StringKickPlayer="Kick Player"
	TextHintPlayerFriend="You may send feedback or mute them."
	TextHintPlayerNone="You may ask them to be your friend, send feedback or mute them."
	TextHintPlayerInSession="<P_OR_F> is in your session."

	ScreenTitle="Players List"
	TextEmptyList="Your Players List is currently empty.|You have not played with any other players yet."
}
