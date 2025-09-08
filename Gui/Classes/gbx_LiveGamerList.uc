class gbx_LiveGamerList extends gbx_ScreenABXY
	Abstract;



var Automated GUIListBox		GamerList;				// listbox for friends/players list
var Automated GUILabel			lblStatusCaption;
var Automated GUILabel			lblSelectionName;
var Automated GUILabel			lblSelectionOnline;
var Automated GUILabel			lblSelectionVoice;
var Automated GUILabel			lblSelectionFriend;
var Automated GUILabel			lblListHeaderStatus;
var Automated GUILabel			lblListHeaderName;
var Automated GUILabel			lblListEmpty;

var() Array<Gamer>				Gamers;

// list-wide notification status
var bool						bListInvalidated;

var string						strDirtyCommand;
var string						strUpdateCommand;

enum ELiveIcon
{
	LI_NONE,
	LI_COMM_MUTED,
	LI_COMM_TALKING,
	LI_COMM_ON,
	LI_COMM_OFF,
	LI_INVITE_RECEIVED,
	LI_INVITE_SENT,
	LI_FRIEND_RECEIVED,
	LI_FRIEND_SENT,
	LI_ONLINE,			// online player or friend
	LI_FRIEND,			// not online but is a friend (same visual icon as LI_ONLINE
	LI_OFFLINE,			// offline player or friend
};

enum ELiveIconColor
{
	LIC_OFFLINE,
	LIC_ONLINE,
	LIC_PLAYING,
	LIC_SIGNIN,
	LIC_ERROR,
	LIC_UNKNOWN,	// say, an offline non-friend (regular player)
};

var	Canvas.CanvasIcon			LiveIcons[12];
var	Color						LiveIconColors[6];

var() localized string  		TextEmptyList;
var() localized string  		TextReceivedInvite;
var() localized string  		TextReceivedRequest;
var() localized string  		TextOnline;
var() localized string  		TextFriend;
var() localized string  		TextOffline;
var() localized string  		TextSentInvite;
var() localized string  		TextSentRequest;
var() localized string  		TextVoiceOn;
var() localized string  		TextVoiceOff;
var() localized string  		TextVoiceTV;
var() localized string  		TextVoiceMuted;
var() localized string  		TextInviteAccepted;
var() localized string  		TextInviteRejected;
var() localized string  		TextPlaying;
var() localized string  		TextJoinable;

var() localized string  		TextHintReceivedInvite;
var() localized string  		TextHintSentInvite;
var() localized string  		TextHintReceivedFriend;
var() localized string  		TextHintSentFriend;
var() localized string  		TextHintCancel;
var() localized string  		TextHintAccept;

var() localized string  		TextHintOffline;
var() localized string  		TextHintOnline;
var() localized string  		TextHintPlaying;
var() localized string  		TextHintJoinable;

var() localized string  		StrTextHintPlayer;
var() localized string  		StrTextHintFriend;


var() localized string  		StrStatus;
var() localized string  		StrName;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);
	OnAButtonEvent = OnAccept;
	OnBButtonEvent = OnBack;
	OnOpen = InternalOnOpen;

	GamerList.OnChange = GamerListOnChange;
	GamerList.List.SetStyle("MenuOptionCaption");
	GamerList.List.OnDrawItem = GamerListDrawItem;
	GamerList.List.SelectedImage = None;

	lblListHeaderStatus.SetCaption(StrStatus);
	lblListHeaderName.SetCaption(StrName);

	EnableFakeIt();
}

notinship function EnableFakeIt()
{
	if (class'GUI.gbx_MenuDebug'.Default.bEnableDebug)
	{
		SetupXButton("FakeIt");
		OnXButtonEvent = FakeIt;
	}
}

function OnAccept()
{
	Controller.PlayClickSound(EClickSound.CS_Click);
}

function OnBack()
{
	EndUpdate();
    BaseOnBButton();
}

function Timer()
{
	Update();
}

function GamerListOnChange(GUIComponent Sender)
{
	GamerSelected(GamerList.List.Index);
}

function InternalOnOpen();

function DrawSeparator(Canvas C, float X, float Y, float W)
{
	C.DrawColor = Controller.BackgroundBoxColor;
	C.DrawColor.A = 255;

	C.SetDrawColor(120,120,100,220);
	C.SetPos(X, Y);
	C.DrawTileTiledClip(	Texture't_interface_mb.hud.interface_comp', 
							W, 6 * Controller.CanvasScaleY, 
							284, 128, 128, 128,
							32, 32);
}

function bool ScreenOnDrawPre(Canvas C)
{
	local float si_top, si_height, W;
	local Canvas.CanvasIcon icon;
	local Gamer G;

	C.DrawColor = Controller.BackgroundBoxColor;

	W = ActualWidth();

	DrawBackground(C, HorizontalOffset(0.05), VerticalOffset(0.46), 0.90*W, VerticalOffset(0.3), 4.0, 4.0);
	DrawSeparator(C, HorizontalOffset(0.06), VerticalOffset(0.50), 0.88*W);

	if (Gamers.Length > 0)
	{
		C.DrawColor = Controller.BackgroundBoxColor;
		DrawBackground(C, HorizontalOffset(0.05), VerticalOffset(0.16), 0.90*W, VerticalOffset(0.2875));

		DrawSeparator(C, HorizontalOffset(0.06), VerticalOffset(0.290), 0.88*W);
		DrawSeparator(C, HorizontalOffset(0.06), VerticalOffset(0.205), 0.88*W);

		// draw the status icons
		if (GamerList.List.Index != -1)
		{
			G = Gamers[GamerList.List.Index];
			si_height = 0.0525*W;
			si_top = lblSelectionVoice.VerticalOffset(0.5) - 0.5 * si_height;

			GetOnlineIcon(G, icon);
			DrawLiveIcon(C, icon, HorizontalOffset(0.105), si_top, si_height);

			GetFriendIcon(G, icon);
			DrawLiveIcon(C, icon, HorizontalOffset(0.625), si_top, si_height);

			DrawLiveIcon(C, LiveIcons[GetCommunicatorIcon( G )], HorizontalOffset(0.37), si_top, si_height);
		}
	}

	return Super.ScreenOnDrawPre(C);
}

function GamerListDrawItem(Canvas Canvas, int Item, float X, float Y, float W, float H, bool bSelected)
{
	local eMenuState drawState;
	local Canvas.CanvasIcon icon;
	local int XL, YL;
	local string S;

	if (Item == -1)
		return;

	CopyCanvasIcon(GetPresenceIcon( Gamers[Item] ), icon);
	icon.DrawColor = GetIconColor(Gamers[Item]);
	DrawLiveIcon(Canvas, icon, X, Y, H);

	DrawLiveIcon(Canvas, LiveIcons[GetCommunicatorIcon( Gamers[Item] )], X+1.5*H, Y, H);

	if( bSelected )
		drawState = MSAT_Focused;
	else
		drawState = MSAT_Blurry;

	W += X;	// right
	X = lblListHeaderName.HorizontalOffset(0);	// new left
	W -= X;	// right-left

	if (IsA('gbx_LivePlayersList'))
	{
		if(Gamers[Item].bIsActivePlayer != 0)
			GamerList.List.Style.SetOverrideColor(LiveIconColors[ELiveIconColor.LIC_PLAYING]);
		else
			GamerList.List.Style.SetOverrideColor(LiveIconColors[ELiveIconColor.LIC_OFFLINE]);
	}

	S = GamerList.List.GetItemAtIndex(Item);
	GamerList.List.Style.TextSize( Canvas, drawState, S, XL, YL );
	GamerList.List.Style.DrawTextToFit( Canvas, drawState, X, Y, W, H, TXTA_Left, S );

	GamerList.List.Style.ClearOverrideColor();

	if (bSelected)
		class'GUI.gbx_ScreenABXY'.Static.DrawTheThinRedLine(Controller, Canvas, 0, Y+H-2, X+XL);
}

function DrawLiveIcon(Canvas Canvas, out Canvas.CanvasIcon Icon, float L, float T, float WH)
{
	if (Icon.Icon != None)
	{
		Canvas.Style = EMenuRenderStyle.MSTY_Alpha;
		Canvas.SetPos(L+2,T+2);
		Canvas.DrawColor = Icon.DrawColor;
		Canvas.DrawTile( Icon.Icon, 
							WH-4, WH-4, 
							Icon.U, Icon.V, Icon.UL, Icon.VL);
	}
}

function GamerSelected(int index)
{
	local Gamer G;
	local int i;
	local string s;

	if (Gamers.Length == 0)
	{
		lblListEmpty.SetCaption(TextEmptyList);
	}
	else
	{
		lblListEmpty.SetCaption("");
	}

	if ((index >= 0) && (index < Gamers.Length))
	{
		G = Gamers[index];
		i = 0;

		GetInfoText(G, s);
		lblStatusCaption.SetCaption(s);

		lblSelectionName.SetCaption(InternalFormatGamer(G));
		lblSelectionOnline.SetCaption(GetOnlineLabel(G));
		lblSelectionVoice.SetCaption(GetVoiceLabel(G));
		lblSelectionFriend.SetCaption(GetFriendLabel(G));

		// no selecting self now...
		if (G.GamerTag ~= Controller.LiveFunc.GetGamerTag(PagePlayerIndex))
			SetupAButton();
		else
			SetupAButton(StringOptions);
	}
	else
	{
		lblStatusCaption.SetCaption("");
		lblSelectionName.SetCaption("");
		lblSelectionOnline.SetCaption("");
		lblSelectionVoice.SetCaption("");
		lblSelectionFriend.SetCaption("");

		SetupAButton();
	}
}
// =======================================================================================================================================================
// Live interface functions
// =======================================================================================================================================================
function BeginUpdate()
{
    ConsoleCommand("XLIVE FRIENDS USER=" $ PagePlayerIndex @ "REALTIMEUPDATE TRUE");
    SetTimer( 0.33, true );
	RefreshList();
}

function EndUpdate()
{
    ConsoleCommand("XLIVE FRIENDS USER=" $ PagePlayerIndex @ "REALTIMEUPDATE FALSE");
    SetTimer( 0.0, false );
}

function bool NeedsUpdate()
{
    local String rc;

    rc = ConsoleCommand("XLIVE FRIENDS USER=" $ PagePlayerIndex @ strDirtyCommand);
	return (rc != "") && bool(rc);
}

function Update()
{
	bListInvalidated = false;

	if (NeedsUpdate()) 
		RefreshList();
}

// update the list
function RefreshList()
{
	GUILog("RefreshList: GetGamerList");
	GetGamerList();
	ParseList( "" );
}

function FakeIt()
{
    local int i, c;
    Gamers.Length = 0;

    c = Rand(90) + 10;
    
	EndUpdate();

  	GamerList.List.Clear();
    Gamers.Length = 0;

	GUILog("gbx_LiveGamerList::FakeIt");

	for( i = 0; i < c; i++ )
    {
		Gamers.Length = i+1;

        Gamers[i].UID = "";
        Gamers[i].Gamertag = "Asstag" $ Rand(1000) $"_" $i;
        Gamers[i].NickName = "Assnick" $ Rand(1000);
		Gamers[i].iPlayerListIndex = i;

        Gamers[i].bIsFriend = Rand(2);

        Gamers[i].bOnline = Rand(2);
        
        if( Gamers[i].bOnline != 0 )
        {
            Gamers[i].GameTitle = "Shitty Crapgame" @ Rand(1000);
            Gamers[i].bIsInDifferentTitle = Rand(2);
            
            if( Gamers[i].bIsFriend != 0 )
            {
                Gamers[i].bJoinable = Rand(2);
                Gamers[i].bInviteAccepted = Rand(2);
                Gamers[i].bInviteRejected = Rand(2);
                Gamers[i].bInvitable = Rand(2);
                Gamers[i].bReceivedInvite = Rand(2);
                Gamers[i].bSentInvite = Rand(2);
            }            
            else
            {
                Gamers[i].bReceivedRequest = Rand(2);

                if( Gamers[i].bReceivedRequest == 0 )
				{
					if (IsA('gbx_LiveFriendsList'))
						Gamers[i].bSentRequest = 1;
					else
						Gamers[i].bSentRequest = Rand(2);
				}
            }
                        
            Gamers[i].bPlaying = Rand(2);

			Gamers[i].bIsActivePlayer = 0;
			if ((Gamers[i].bPlaying != 0) && IsA('gbx_LivePlayersList'))
			{
				Gamers[i].bIsActivePlayer = Rand(2);
			}

            Gamers[i].bIsMuted = Rand(2);
            Gamers[i].bIsGuest = Rand(2);
            
            Gamers[i].bHasVoice = Rand(2);
            
            if( Gamers[i].bHasVoice != 0 )
                Gamers[i].bIsTalking = Rand(2);
        }
		else if (IsA('gbx_LiveFriendsList'))
		{
            if( Gamers[i].bIsFriend == 0 )
            {
                Gamers[i].bReceivedRequest = Rand(2);
                if( Gamers[i].bReceivedRequest == 0 )
					Gamers[i].bSentRequest = 1;
			}
		}
    }

    SortList();

	// add to the listbox
	for (i=0; i<Gamers.Length; i++)
	{
		GamerList.List.Add(InternalFormatGamer(Gamers[i], true),,Gamers[i].Gamertag);
	}

	GamerList.List.SetIndex(0);
}

function GetGamerList();

function EmptyList()
{
	GamerList.List.Clear();
    Gamers.Length = 0;
}

simulated function ParseList( String FriendsList )
{
    local int i, newFocusIndex;
    local String LastGamerTag;
	local String MyGamerTag;

	MyGamerTag = Controller.LiveFunc.GetGamerTag(PagePlayerIndex);

	newFocusIndex = 0;
	if (GamerList.List.Index != 0)
		LastGamerTag = GamerList.List.GetExtra();

	GamerList.List.Clear();
//    Gamers.Length = 0;

    SortList();

	// add to the listbox
	for (i=0; i<Gamers.Length; i++)
	{
		if (Gamers[i].Gamertag ~= MyGamerTag)
		{
			Gamers.Remove(i,1);
			i--;
			continue;
		}

		GamerList.List.Add(InternalFormatGamer( Gamers[i], true ),,Gamers[i].Gamertag);

		if (LastGamerTag == Gamers[i].Gamertag)
		{
			newFocusIndex = i;
		}
	}

	GamerList.List.SetIndex(newFocusIndex);
	bListInvalidated = true;
}

static function string FormatGamerName(Gamer G)
{
	if (G.bIsGuest != 0)
		return class'gbx_ScreenABXY'.default.StringIsGuest @ G.Gamertag;
	else
		return G.Gamertag;
}

function string InternalFormatGamer( Gamer G, optional bool bIncludeNickName )
{
	return FormatGamerName(G);
}

// =======================================================================================================================================================
// List / Gamer Management
// =======================================================================================================================================================
function GetGamerSortKey( out Gamer G )
{
    local int rc;
    
    rc = 0;
    
    if( G.bOnline != 0 )
        rc = rc | 0x0010000;
    if( G.bReceivedInvite != 0 )
        rc = rc | 0x4000000;
    if( G.bReceivedRequest != 0 )
        rc = rc | 0x2000000;
    if( (G.bSentInvite != 0) && (G.bInviteAccepted == 0) && (G.bInviteRejected == 0) )
        rc = rc | 0x1000000;
    if( G.bSentRequest != 0 )
        rc = rc | 0x0800000;
    if( G.bJoinable != 0 )
        rc = rc | 0x0400000;
    if( G.bIsFriend != 0 )
        rc = rc | 0x0200000;
    if( G.bPlaying != 0 )
        rc = rc | 0x0100000;

	G.iSortKey = rc;
}

function bool GamersInOrder( Gamer A, Gamer B )
{
    if( A.iSortKey < B.iSortKey )
        return( false );
    else if( A.iSortKey > B.iSortKey )
        return( true );

    if( A.Gamertag > B.Gamertag )
        return( false );
    
    return( true );
}

function SortList()
{
    local int i;

	for (i=0; i<Gamers.Length; i++)
	{
		GetGamerSortKey( Gamers[i] );
	}

	Controller.SortGamers(Gamers);
}
  
function ELiveIcon GetCommunicatorIcon( out Gamer G )
{
    if( G.bIsMuted != 0 )
        return( LI_COMM_MUTED );
    else if( G.bOnline == 0 )
        return( LI_NONE );
    else if( G.bIsTalking != 0 )
        return( LI_COMM_TALKING );
    else if( G.bHasVoice != 0 )
        return( LI_COMM_ON );
    else
        return( LI_NONE );
}

function ELiveIcon GetPresenceIcon( out Gamer G )
{
    if( G.bReceivedInvite != 0 )
        return( LI_INVITE_RECEIVED );
    else if( G.bReceivedRequest != 0 )
        return( LI_FRIEND_RECEIVED );
    else if( (G.bSentInvite != 0) && (G.bInviteAccepted == 0) && (G.bInviteRejected == 0) )
        return( LI_INVITE_SENT );
    else if( G.bSentRequest != 0 )
        return( LI_FRIEND_SENT );
    else if(( G.bIsFriend != 0 ) && ( G.bOnline != 0 ))
        return( LI_FRIEND );
    else
        return( LI_OFFLINE );
//    else if( G.bOnline != 0 )
//        return( LI_ONLINE );
}

function CopyCanvasIcon( ELiveIcon pIcon, out Canvas.CanvasIcon result )
{
	result.Icon = LiveIcons[pIcon].Icon;
	if (pIcon != LI_NONE)
	{
		result.U = LiveIcons[pIcon].U;
		result.V = LiveIcons[pIcon].V;
		result.UL = LiveIcons[pIcon].UL;
		result.VL = LiveIcons[pIcon].VL;
	}
}

function Color GetIconColor( Gamer G )
{
	if ((G.bIsFriend != 0) || (G.bReceivedRequest != 0) || (G.bSentRequest != 0) )
	{
		if ((G.bIsFriend != 0) && ((G.bJoinable != 0) || (G.bPlaying != 0)))
			return LiveIconColors[ELiveIconColor.LIC_PLAYING];
		else if (G.bOnline != 0)
			return LiveIconColors[ELiveIconColor.LIC_ONLINE];

		return LiveIconColors[ELiveIconColor.LIC_OFFLINE];
	}
	else if (G.bOnline != 0)
	{
		return LiveIconColors[ELiveIconColor.LIC_ONLINE];
	}

	return LiveIconColors[ELiveIconColor.LIC_UNKNOWN];
}

function string GetOnlineLabel( Gamer G )
{
    if( G.bReceivedInvite != 0 )
        return TextReceivedInvite;
    else if( (G.bSentInvite != 0) && (G.bInviteAccepted == 0) && (G.bInviteRejected == 0) )
        return TextSentInvite;
    else if( G.bIsFriend != 0 )
	{
		if (G.bJoinable != 0)
			return TextPlaying $"|" $TextJoinable;
		else if (G.bPlaying != 0)
			return TextPlaying;
		else if (G.bOnline != 0)
			return TextOnline;

		return TextOffline;
	}
	else if (G.bOnline != 0)
		return TextOnline;

	return TextOffline;
}

function GetOnlineIcon( Gamer G, out Canvas.CanvasIcon result)
{
	local ELiveIcon pIcon;

    if( G.bReceivedInvite != 0 )
        pIcon = LI_INVITE_RECEIVED;
    else if( (G.bSentInvite != 0) && (G.bInviteAccepted == 0) && (G.bInviteRejected == 0) )
        pIcon = LI_INVITE_SENT;
	else if ((G.bIsFriend != 0) && (G.bOnline != 0))
		pIcon = LI_FRIEND;
	else
		pIcon = LI_OFFLINE;
//    else if(G.bOnline != 0)
//		pIcon = LI_ONLINE;

	CopyCanvasIcon(pIcon, result);
	result.DrawColor = GetIconColor(G);
}

function string GetVoiceLabel( Gamer G )
{
    if( G.bIsMuted != 0 )
        return TextVoiceMuted;
    else if( G.bOnline == 0 )
        return "";
    else if( G.bIsTalking != 0 )
        return TextVoiceOn;
    else if( G.bHasVoice != 0 )
        return TextVoiceOn;
    else
        return TextVoiceOff;
}

function string GetFriendLabel( Gamer G )
{
    if( G.bReceivedRequest != 0 )
		return TextReceivedRequest;
    else if( G.bSentRequest != 0 )
		return TextSentRequest;
    else if( G.bIsFriend != 0 )
		return TextFriend;

	return "";
}

function GetFriendIcon( Gamer G, out Canvas.CanvasIcon result)
{
	local ELiveIcon pIcon;

    if( G.bReceivedRequest != 0 )
		pIcon = LI_FRIEND_RECEIVED;
    else if( G.bSentRequest != 0 )
		pIcon = LI_FRIEND_SENT;
    else if( (G.bIsFriend != 0) && (G.bOnline != 0) )
		pIcon = LI_FRIEND;
	else
		pIcon = LI_OFFLINE;

	CopyCanvasIcon(pIcon, result);
	result.DrawColor = GetIconColor(G);
}


function GetInfoText( out Gamer G, out String S )
{
	S = "";

    if( G.bOnline == 0 )
	{
        S = TextHintOffline;
	}
    else
	{
		if( G.bIsFriend != 0 )
		{
			if (G.bIsActivePlayer != 0)
				S = class'gbx_LivePlayersList'.default.TextHintPlayerInSession;
			else if (G.bPlaying != 0)
				S = TextHintPlaying;
			else
				S = TextHintOnline;

			if (G.bJoinable != 0)
				S = S @ TextHintJoinable;
		}
		else
		{
			if (G.bIsActivePlayer != 0)
				S = class'gbx_LivePlayersList'.default.TextHintPlayerInSession;
			else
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
		if( G.bReceivedInvite != 0 )
			S = S @ TextHintReceivedInvite @ TextHintAccept;

		if( G.bSentInvite != 0 )
		{
			if( G.bInviteAccepted != 0 )
				S = S @ TextInviteAccepted;
			else if( G.bInviteRejected != 0 )
				S = S @ TextInviteRejected;
			else
			{
				S = S @ TextHintSentInvite;

				if( G.bReceivedInvite == 0 )
					S = S @ TextHintCancel;
			}
		}

		ReplaceText(S, "<P_OR_F>", StrTextHintFriend);
	}

	S = CapsL(S);
	ReplaceText( S, "<GAME>", "\"" $G.GameTitle $"\"");
}

function bool GetCurrentGamer( out Gamer G )
{
	local int index;

	index = GamerList.List.Index;
	if ((index >= 0) && (index < Gamers.Length))
	{
		G = Gamers[index];
		return true;
	}
	else
	{
		return false;
	}
}

function int FindGamer(string Gamertag, bool bIsGuest, out Gamer G)
{
	local int i;

	for (i=0; i<Gamers.Length; i++)
	{
		if ((Gamers[i].Gamertag ~= Gamertag) && ((Gamers[i].bIsGuest != 0) == bIsGuest))
		{
			G = Gamers[i];
			return i;
		}
	}

	return -1;
}

static function Canvas.CanvasIcon GetLiveIcon(ELiveIcon icon)
{
	return Default.LiveIcons[icon];	// heh awesome, can't do this from outside the class
}

static function CloseToGamerList(GUIController C)
{
	do
	{
		C.CloseMenu(false);
	} until((C.ActivePage == None) || C.ActivePage.IsA('gbx_LiveGamerList'));
}


defaultproperties
{
	PagePlayerIndex=-1
	strDirtyCommand=""
	strUpdateCommand=""

	Begin Object class=GUIListBox Name=cGamerList
		WinWidth=0.885
		WinHeight=0.25
		WinLeft=0.065
		WinTop=0.51
        bVisibleWhenEmpty=true
		TextAlign=TXTA_Left
	End Object
	GamerList=cGamerList

	Begin Object Class=GUILabel Name=cListHeaderStatus
		StyleName="MenuOptionCaption"
		TextAlign=TXTA_Left
		DrawMenuState=1
		WinWidth=0.185
		WinHeight=0.05
		WinLeft=0.065
		WinTop=0.455
		bNeverFocus=true
	End Object
	Begin Object Class=GUILabel Name=cListHeaderName
		StyleName="MenuOptionCaption"
		TextAlign=TXTA_Left
		DrawMenuState=1
		WinWidth=0.65
		WinHeight=0.05
		WinLeft=0.25
		WinTop=0.455
		bNeverFocus=true
	End Object
	lblListHeaderStatus=cListHeaderStatus
	lblListHeaderName=cListHeaderName

	// selected player name
	Begin Object Class=GUILabel Name=cSelectionName
		StyleName="MenuOptionCaption"
		TextAlign=TXTA_Center
		DrawMenuState=2
		WinWidth=0.8
		WinHeight=0.047500
		WinLeft=0.1
		WinTop=0.1625
		bNeverFocus=true
		bMultiLine=false
		bTransparent=true
	End Object
	lblSelectionName=cSelectionName

	// selected player status line
	Begin Object Class=GUILabel Name=cStatusOnline
		StyleName="TextLabel"
		TextAlign=TXTA_Left
		TextAlignV=TXTA_Center
		DrawMenuState=1
		WinWidth=0.20
		WinHeight=0.09
		WinLeft=0.16
		WinTop=0.21
		bNeverFocus=true
		bMultiLine=true
		bClientBounded=false
	End Object
	Begin Object Class=GUILabel Name=cStatusVoice
		StyleName="TextLabel"
		TextAlign=TXTA_Left
		TextAlignV=TXTA_Center
		DrawMenuState=1
		WinWidth=0.20
		WinHeight=0.09
		WinLeft=0.42
		WinTop=0.21
		bNeverFocus=true
		bMultiLine=true
		bClientBounded=false
	End Object
	Begin Object Class=GUILabel Name=cStatusFriend
		StyleName="TextLabel"
		TextAlign=TXTA_Left
		TextAlignV=TXTA_Center
		DrawMenuState=1
		WinWidth=0.21
		WinHeight=0.09
		WinLeft=0.68
		WinTop=0.21
		bNeverFocus=true
		bMultiLine=true
		bClientBounded=false
	End Object
	lblSelectionOnline=cStatusOnline
	lblSelectionVoice=cStatusVoice
	lblSelectionFriend=cStatusFriend

	Begin Object Class=GUILabel Name=cStatusCaption
		StyleName="TextLabel"
		TextAlign=TXTA_Left
		DrawMenuState=1
		WinWidth=0.885
		WinHeight=0.14
		WinLeft=0.065
		WinTop=0.3
		bNeverFocus=true
		bMultiLine=true
		bClientBounded=false
	End Object
	lblStatusCaption=cStatusCaption

	Begin Object Class=GUILabel Name=cSlblListEmpty
		StyleName="MenuOptionCaption"
		TextAlign=TXTA_Center
		TextAlignV=TXTA_Center
		DrawMenuState=1
		WinWidth=0.885
		WinHeight=0.25
		WinLeft=0.065
		WinTop=0.51
		bNeverFocus=true
		bMultiLine=true
		bTransparent=true
	End Object
	lblListEmpty=cSlblListEmpty

	TextEmptyList=""
    TextOnline="Online"
    TextJoinable="Joinable"
    TextOffline="Offline"
    TextPlaying="Playing"
    TextFriend="Friend"
    TextReceivedRequest="Received|Request"
    TextSentRequest="Sent|Request"
    TextReceivedInvite="Received|Invite"
    TextSentInvite="Sent|Invite"
	TextVoiceOn="Voice|Enabled"
    TextVoiceOff="Voice|Off"
    TextVoiceTV="Voice|Through TV"
    TextVoiceMuted="Voice|Muted"
    TextInviteAccepted="Your invitation was accepted."
    TextInviteRejected="Your invitation was declined."

	TextHintOffline="<P_OR_F> is offline."
	TextHintOnline="<P_OR_F> is online in <GAME>."
	TextHintPlaying="<P_OR_F> is playing <GAME>."
	TextHintJoinable="You may join their session."

	TextHintReceivedInvite="You received an invite to join their game."
	TextHintSentInvite="You invited them to join your game."
	TextHintReceivedFriend="They want to be your friend."
	TextHintSentFriend="You asked them to be your friend."

	TextHintCancel="You may cancel this invitation."
	TextHintAccept="You may accept or decline this invitation."

	StrTextHintPlayer="This player"
	StrTextHintFriend="This friend"

	StrStatus="Status"
	StrName="Gamertag"

	LiveIcons(0)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.0,ScaleY=0.0,PivotU=0.0,PivotV=0.0)		//	LI_NONE
	LiveIcons(1)=(Icon=Texture't_interface_mb.hud.chapters_comp',U=196,V=166,UL=23,VL=23,DrawColor=(R=200,G=56,B=41,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=0.0)		//	LI_COMM_MUTED,
	LiveIcons(2)=(Icon=Texture't_interface_mb.hud.chapters_comp',U=219,V=166,UL=23,VL=23,DrawColor=(R=180,G=180,B=41,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=0.0)		//	LI_COMM_TALKING,
	LiveIcons(3)=(Icon=Texture't_interface_mb.hud.chapters_comp',U=173,V=166,UL=23,VL=23,DrawColor=(R=200,G=200,B=200,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=0.0)	//	LI_COMM_ON,
	LiveIcons(4)=(Icon=Texture't_interface_mb.hud.chapters_comp',U=173,V=166,UL=23,VL=23,DrawColor=(R=40,G=40,B=40,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=0.0)		//	LI_COMM_OFF
	LiveIcons(5)=(Icon=Material't_interface_mb.hud.interface_comp',U=335,V=104,UL=23,VL=23,DrawColor=(R=200,G=200,B=200,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=0.0)	//	LI_INVITE_RECEIVED,
	LiveIcons(6)=(Icon=Texture't_interface_mb.hud.chapters_comp',U=81,V=166,UL=23,VL=23,DrawColor=(R=200,G=200,B=200,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=0.0)	//	LI_INVITE_SENT,
	LiveIcons(7)=(Icon=Material't_interface_mb.hud.interface_comp',U=412,V=122,UL=23,VL=23,DrawColor=(R=200,G=200,B=200,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=0.0)	//	LI_FRIEND_RECEIVED,
	LiveIcons(8)=(Icon=Texture't_interface_mb.hud.chapters_comp',U=127,V=166,UL=23,VL=23,DrawColor=(R=200,G=200,B=200,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=0.0)	//	LI_FRIEND_SENT,
	LiveIcons(9)=(Icon=Texture't_interface_mb.hud.chapters_comp',U=150,V=166,UL=23,VL=23,DrawColor=(R=200,G=200,B=200,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=0.0)	//	LI_ONLINE
	LiveIcons(10)=(Icon=Material't_interface_mb.hud.chapters_comp',U=150,V=166,UL=23,VL=23,DrawColor=(R=200,G=200,B=200,A=255),ScaleX=1.0,ScaleY=1.0,PivotU=0.0,PivotV=0.0)	//	LI_FRIEND
	LiveIcons(11)=(Icon=None,U=0,V=0,UL=0,VL=0,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.0,ScaleY=0.0,PivotU=0.0,PivotV=0.0)	//	LI_OFFLINE

	LiveIconColors(0)=(R=90,G=90,B=90,A=255)	// LIC_OFFLINE
	LiveIconColors(1)=(R=200,G=200,B=200,A=255)	// LIC_ONLINE
	LiveIconColors(2)=(R=56,G=200,B=41,A=255)		// LIC_PLAYING
	LiveIconColors(3)=(R=180,G=180,B=41,A=255)	// LIC_SIGNIN
	LiveIconColors(4)=(R=200,G=28,B=20,A=255)		// LIC_ERROR
	LiveIconColors(5)=(R=40,G=40,B=40,A=255)	// LIC_UNKNOWN

	bRequireLink=true
	bRequireLive=true
	PlayerStatusDisplayStyle=CD_Signin
}
