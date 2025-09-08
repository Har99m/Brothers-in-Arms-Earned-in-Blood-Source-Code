class gbx_MPLobbyPlayer extends GUIPanel
	dependson(GUIImage)
	dependson(gbx_MPLobbyPlayerMarker)
	Native;


enum ELobbyPlayerIcon
{
	LPI_NOTREADY,
	LPI_READY,
	LPI_NOTCHATTING,
	LPI_CHATTING,
};

var Automated GUILabel				lblPlayer;
var Automated GUIButton				MyButton;

var gbx_MPLobby						MyLobby;
var PlayerReplicationInfo			MyPlayer;
var int								MyPlayerSlot;
var ETeamIdentifier					MyTeam;

var int								PlayerMarkerOffset;

var bool							bIsUSA;
var bool							bTouched;
var bool							bIsLocal;

var localized string				StringMixedSquads;
native function BindMarker(GUIComponent marker, gbx_MPLobbyPlayerMarker.ELobbyMarkerPos pos);

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{
	Super.InitComponent(MyController, MyOwner);

	OnDrawPre = PlayerOnDrawPre;
	OnShow = OnPlayerShow;
	MyButton.OnClick = MyButtonClick;

	MyLobby = gbx_MPLobby(MenuOwner);

	SetPlayer(None);
}

function bool PlayerOnDrawPre(Canvas C)
{
	local float xPos, yPos, XL, YL;
	local int marker;

	if (!bVisible)
		return false;

	// both are the same size.
	Controller.CanvasIconSize(MyLobby.IconBackUSA, XL, YL, 0.75, 0.75);

	// draw the background
	C.DrawColor = Controller.BackgroundBoxColor;
	DrawComponentBackground(C, 2.0, 2.0);

	if ((MyPlayer != None) && MyPlayer.bLobbyAttached)
	{
		marker = MyLobby.FindPlayerMarker(MyPlayer);
		if (marker != -1)
		{
			C.DrawColor = class'gbxMP.WargameMultiplayerScoreboard'.default.PlayerColors[ MyLobby.PlayerMarkers[marker].GetClientIndex() ];
			DrawComponentBackground(C);
		}
	}

	xPos = ActualLeft();
	yPos = VerticalOffset(0.5);

	// draw the role icon
	if (MyTeam == ETeamIdentifier.TEAM_US)
	{
		C.DrawCanvasIconComposite(	xPos, yPos,
							0.75*Controller.CanvasAspectScale,
							0.75*Controller.CanvasScaleY,
							MyLobby.IconRole[ MyLobby.GetRoleForPlayerSlot(MyPlayerSlot,0) ], MyLobby.IconBackUSA );

		if (!MyLobby.bAlways4PLobbyStyle && (MyLobby.MyMaxPlayers <= 2))
		{
			// draw both role icons
			xPos = lblPlayer.ActualLeft() - 0.25*XL;
			yPos = VerticalOffset(0.5) + 0.1*YL;
			C.DrawCanvasIconComposite(	xPos, yPos,
								0.75*Controller.CanvasAspectScale,
								0.75*Controller.CanvasScaleY,
								MyLobby.IconRole[ MyLobby.GetRoleForPlayerSlot(MyPlayerSlot,1) ], MyLobby.IconBackUSA );
		}
	}
	else
	{
		C.DrawCanvasIconComposite(	xPos, yPos,
							0.75*Controller.CanvasAspectScale,
							0.75*Controller.CanvasScaleY,
							MyLobby.IconRole[ MyLobby.GetRoleForPlayerSlot(MyPlayerSlot,0) ], MyLobby.IconBackGerman );

		if (!MyLobby.bAlways4PLobbyStyle && (MyLobby.MyMaxPlayers <= 2))
		{
			// draw both role icons
			xPos = lblPlayer.ActualLeft() - 0.25*XL;
			yPos = VerticalOffset(0.5) + 0.1*YL;
			C.DrawCanvasIconComposite(	xPos, yPos,
								0.75*Controller.CanvasAspectScale,
								0.75*Controller.CanvasScaleY,
								MyLobby.IconRole[ MyLobby.GetRoleForPlayerSlot(MyPlayerSlot,1) ], MyLobby.IconBackGerman );
		}
	}

	return false;
}

function OnPlayerShow()
{
}

function bool MyButtonClick(GUIComponent Sender)
{
	if (Sender == MyButton)
	{
		OnClick(self);
		return true;
	}

	return false;
}

static function PlayerController FindPlayerControllerForPRI(PlayerController MyPC, PlayerReplicationInfo PRI)
{
	local PlayerController PC;

	ForEach MyPC.DynamicActors(class'PlayerController', PC)
	{
		if (PC.PlayerReplicationInfo == PRI)
			return PC;
	}

	return None;
}

function SetPlayerSlot(int slot)
{
	MyPlayerSlot = slot;
	MyTeam = class'PlayerReplicationInfo'.Static.GetLobbyTeamChoice(slot);

	UpdateCaptionText();
}

function UpdateCaptionText()
{
	if (!MyLobby.bAlways4PLobbyStyle && (MyLobby.MyMaxPlayers <= 2))
	{
		lblPlayer.SetCaption(StringMixedSquads);
	}
	else
	{
		switch (MyLobby.GetRoleForPlayerSlot(MyPlayerSlot,0))
		{
		case 0://EUnitType.UnitType_Assault:
		case 2://EUnitType.UnitType_Vehicle:
			lblPlayer.SetCaption(class'gbxMP.WargameMultiplayerScoreboard'.default.AssaultText);
			break;
		case 1://EUnitType.UnitType_Base:
			lblPlayer.SetCaption(class'gbxMP.WargameMultiplayerScoreboard'.default.BaseText);
			break;
		}
	}
}

function bool SetPlayer(PlayerReplicationInfo PRI)
{
	local PlayerController PC;

	// validate what we're trying to do...
	if ((PRI != None) && PRI.bBot)
	{
		PRI = None;
	}

	MyPlayer = PRI;
	bTouched = true;
	bIsLocal = false;
	lblPlayer.Caption = "";

	if (MyPlayer != None)
	{
		PC = FindPlayerControllerForPRI(PlayerOwner(), PRI);

//		GUILog("Player Added: found=" $PC $" player=" $PC.Player $" gp index=" $PC.Player.GamePadIndex);

		bIsLocal = Viewport(PC.Player) != None;
	}

	UpdateCaptionText();

	return PRI != None;
}

function bool InUse()
{
	return bVisible;
}

defaultproperties
{
	WinLeft=0.1375
	WinWidth=0.30
	WinHeight=0.04
	PlayerMarkerOffset=4	// # pixels at 640x480

	bTouched=false
	bIsLocal=false

	bAcceptsInput=true
	bTabStop=false
	bForceScaleToParent=false
	bForceBindToParent=false
	bNeverFocus=true
	bIsUSA=true
	TabOrder=0
	PropagateVisibility=false

	Begin Object Class=GUILabel Name=clblPlayer
		StyleName="TextLabel"
		DrawMenuState=1
		TextAlign=TXTA_Center
		bMultiLine=false
		bAcceptsInput=false
		bTabStop=false
		bNeverFocus=true
		bBoundToParent=true
		bScaleToParent=true
		bDrawToFit=true
		bForceCaps=true
		WinWidth=0.930000
		WinHeight=1.00000
		WinLeft=0.070000
		WinTop=0.000000
	End Object
	lblPlayer=clblPlayer

	Begin Object Class=GUIButton Name=cMyButton
		StyleName="NoBackground"
		WinWidth=1.0
		WinHeight=1.0
		WinLeft=0.0
		WinTop=0.0
		TabOrder=0
		bScaleToParent=true
		bBoundToParent=true
		bNoArrowNavigation=true
		bNeverFocus=true
	End Object
	MyButton=cMyButton

	StringMixedSquads="Assault+Fire"
}
