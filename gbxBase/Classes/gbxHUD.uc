//=============================================================================
// gbxHUD
// Heads up display
//=============================================================================
class gbxHUD extends HUD
	native
	config;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx


#exec TEXTURE IMPORT FILE=Textures\MessageWindow.tga GROUP="Icons" MIPS=OFF ALPHATEXTURE=1 COMPRESS=DXT5 PRECACHE
#exec TEXTURE IMPORT FILE=Textures\BadPaths.tga GROUP="Icons" MIPS=OFF ALPHATEXTURE=1 COMPRESS=DXT5

cpptext
{
	void AgbxHUD::RenderArc(UMaterial* Material, FLOAT U, FLOAT V, FLOAT UL, FLOAT VL, FVector& center, FLOAT radius, INT iSegments, INT nAngle, FLOAT percentage, FColor ArcColor, AHUD* aHud, UCanvas* aCanvas);
}

var() int SizeY,Count;

var gbxInspectorMan		NewestInspector;

var float IdentifyFadeTime;
var PlayerReplicationInfo IdentifyTarget;
var Pawn PawnOwner;	// pawn currently managing this HUD (may be the viewtarget of the owner rather than the owner)
var PlayerReplicationInfo ViewedInfo;
var FontInfo MyFont;
var float StartupMessageEnd;
var int StartupHeight;	// half of height in text lines of startup window
var byte StartupStage;

// Localized Messages
var HUDLocalizedMessage LocalMessages[10];

struct native SubTitleMessage
{
	var string Text;
	var color TextColor;
	var float MessageLife;
	var PlayerReplicationInfo PRI;
	var bool  fCentered;
};

var material	IconSubTitle;
var float		IconSubTitleLife;
var color		IconSubTitleColor;
var globalconfig int SubTitleCount;
var SubTitleMessage TextSubTitles[8];
var name	m_szWaitTag;
var int		m_nSubTitleX;
var int		m_nSubTitleY;
var bool	m_fShowSubTitleBackground;

var float TutIconBlink, TutDir;

var float TalkTime;
var PlayerReplicationInfo TalkPRI;

var int LastReportedTime;
var bool bStartUpMessage;
var bool bTimeValid;
var bool bAdjustPixelAspect;

var color WhiteColor;

// Identify Strings
var localized string IdentifyName, IdentifyHealth;
var localized string LiveFeed;

var float PickupTime;

var float WeaponFadeTime;
var float MessageFadeTime;
var class<CriticalEventPlus> TimeMessageClass;
var string FontInfoClass;

var int EdgeOffsetX, EdgeOffsetY;
var float LastTime, CurrentDeltaTime;

var localized string SingleWaitingMessage;
var localized string gamegoal;
var localized string TourneyMessage;
var localized string WaitingMessage1;
var localized string WaitingMessage2;
var localized string ReadyMessage;
var localized string NotReadyMessage;
var localized string StartMessage;
var localized string LoadoutMessage,LoadoutCycle;

var Material RightHud[2];
var Material LeftHud[2];

var Actor LastTraceActor;		// Who was touched in the last trace

var Texture PortraitDamageOverlays[3];
var Texture PortraitDeathOverlay;

var float			iCompassPosX;
var float			iCompassPosY;
var float			iSplitscreenCompassPosX;
var float			iSplitscreenCompassPosY;
var float			iCompassCenterOffsetX;
var float			iCompassCenterOffsetY;
var float			iObjectiveWidth;
var float			iObjectiveHeight;
var float			iSecondaryPosX;
var float			iSecondaryPosY;

enum HudMode
{
	HudModeNormal,
	HudModeWaitForKey,
	HudModeDead
};

enum ScreenEdge
{
	Left,
	Right,
	Top,
	Bottom
};

var() HudMode m_eHudMode;		// What active mode is the hud in now?

var bool		m_fMenuChoicesVisible;
var float		m_flMenuChoicesAlphaStart;
const MENU_FADE_TIME = 2.0;

var int	m_nSecondarySelectBucket;

const MAX_OBJECTIVE_BEACONS=20;
const OBJECTIVE_WAYPOINT_CALC_DELAY=0.2;
var gbxBeacons	m_ObjectiveBeacons[MAX_OBJECTIVE_BEACONS];
var float		m_flNextWaypointCalcTimer;
var Actor		m_LastObjectiveWaypoint[MAX_OBJECTIVE_BEACONS];
//var array<Pawn>	m_FriendlyPawns;
var bool		bHideWargameHUD;
var bool		bOldHideHUD;
var bool		bLimitedPlayerHUD;
var bool		bForceDrawLocalMessages; // multiplayer needs to draw local messages even when the hud is hidden 2004-06-23 JWS

var array< InWorldIcon > InWorldIcons;
var Font WargameFont;
var Font WargameFont2;
var Font WargameFontNumbers;

var int			m_nHelpOverlay;
var bool		bCheckedPathNodes;
var bool		bHasPathNodes;
var bool		bWarnAboutPath;
var bool		bOptimizedCompass;
var float		fPathWarnTimeLow;
var float		fPathWarnTimeHigh;

var class<LocalMessage> ContextUseMessage;
var	int			ContextUseSwitch;
var float		m_flContextUseLife;


var float		m_flLastHudCalc;
var int			m_nCompassYaw;

var localized string	m_szHintText;
var localized string	m_szHintMessage;

var array< gbxBaseVictoryCondition > VictoryConditions;


simulated native final function RenderArc( material Mat, float U, float V, float UL, float VL, vector Center, float Radius, int iSegments, int nAngle, float Percentage, Color ArcColor, Hud aHud, Canvas aCanvas );

function DoEdgeEffect( ScreenEdge dir, Color color, eRenderStyle rStyle, bool bForce ) {} // Override me

function PlayStartupMessage(byte Stage)
{
	StartupStage = Stage;
	StartupMessageEnd = Level.TimeSeconds + 6;
}

function DrawTextAt(Canvas Canvas, string Text, out int offset, float YL)
{
	Canvas.SetPos(0, Canvas.ClipY*0.5 + YL*(offset-StartupHeight));
	offset++;
	Canvas.DrawText(Text);
}

function int DisplayStartupMessage(Canvas Canvas, int lines)
{
	local int i;
	local float XL, YL;

	if ( StartupStage == 2 )
		return 0;
	Canvas.SetDrawColor(0,32,0);
	Canvas.Font = Font'Engine.DefaultFont';
	Canvas.TextSize( "T", XL, YL );
	Canvas.bCenter = true;
	if ( StartupStage < 2 )
	{
		Canvas.SetPos(Canvas.ClipX*0.25, Canvas.ClipY*0.5 - StartupHeight*YL);
		Canvas.DrawTile(texture'MessageWindow', Canvas.ClipX*0.5, 2*StartupHeight*YL,
							0, 0, texture'MessageWindow'.USize, texture'MessageWindow'.VSize);
	}
	Canvas.SetDrawColor(128,255,128);
	i = 1;

	if ( (StartupStage == 1) && (Level.NetMode != NM_Standalone) )
	{
		DrawTextAt(Canvas,PlayerOwner.GameReplicationInfo.GameName,i,YL);
		DrawTextAt(Canvas,LoadOutMessage@PlayerOwner.PawnClass.Default.MenuName@LoadOutCycle,i,YL);
		DrawTextAt(Canvas,WaitingMessage1,i,YL);
		DrawTextAt(Canvas,WaitingMessage2,i,YL);
		if ( PlayerOwner.PlayerReplicationInfo.bReadyToPlay )
			DrawTextAt(Canvas,ReadyMessage,i,YL);
		else
			DrawTextAt(Canvas,NotReadyMessage,i,YL);
		return i;
	}
	else if ( StartupStage == 3 )
	{
//		DrawTextAt(Canvas,StartMessage,i,YL);
		return i;
	}

	// StartupStage == 0

	DrawTextAt(Canvas,PlayerOwner.GameReplicationInfo.GameName,i,YL);

	if (PlayerOwner.PawnClass!=None)
		DrawTextAt(Canvas,LoadOutMessage@PlayerOwner.PawnClass.Default.MenuName@LoadOutCycle,i,YL);

	// Optional FragLimit
	if ( PlayerOwner.GameReplicationInfo.GoalScore > 0 )
		DrawTextAt(Canvas,PlayerOwner.GameReplicationInfo.GoalScore@GameGoal,i,YL);

	if ( Level.NetMode == NM_Standalone )
		DrawTextAt(Canvas,SingleWaitingMessage,i,YL);
	else
		DrawTextAt(Canvas,TourneyMessage,i,YL);

	return i;
}

simulated function HideHUD()
{
	bHideHUD = true;
}

simulated function ShowHUD()
{
	bHideHUD = false;
}

simulated function PostBeginPlay()
{
	local InWorldIcon icon;
	local AnimPawn		A;
	local gbxBaseVictoryCondition VC;

	Super.PostBeginPlay();
	SetTimer(1.0, True);
	PlayerOwner = PlayerController(Owner);

	if ( (PlayerOwner.GameReplicationInfo != None)
		&& (PlayerOwner.GameReplicationInfo.RemainingTime > 0) )
		TimeMessageClass = class<CriticalEventPlus>(DynamicLoadObject("gbxBase.TimeMessage", class'Class'));

	// Find and register all InWorldIcons
	foreach DynamicActors( class'InWorldIcon', icon )
	{
		RegisterInWorldIcon( icon );
	}

	// Find and register all VictoryConditions
	foreach DynamicActors( class'gbxBaseVictoryCondition', VC)
	{
		RegisterVictoryCondition(VC);
	}

	WargameFont = Font(DynamicLoadObject("t_gbxfonts.WargameFont", class'Font'));
	WargameFont2 = Font(DynamicLoadObject("t_gbxfonts.WargameFont2", class'Font'));
	WargameFontNumbers = Font(DynamicLoadObject("t_gbxfonts.WargameFontNumbers", class'Font'));

	foreach DynamicActors( class'AnimPawn', A )
	{
		if (A.bFriendlyFireListen)
		{
			m_ScriptedPawns.Length = m_ScriptedPawns.Length + 1;
			m_ScriptedPawns[ m_ScriptedPawns.Length - 1 ] = A;
		}
	}
}

simulated function UpdateSplitScreenFlag()
{
	// Get player controller and call native function
	bIsSplitScreen = PlayerOwner.IsSharingScreen();
}

simulated function HUDSetup(canvas canvas)
{
	CurrentDeltaTime = Level.TimeSeconds - LastTime;
	LastTime = Level.TimeSeconds;

	if (PlayerOwner.ViewTarget == PlayerOwner)
	{
		PawnOwner = PlayerOwner.Pawn;
	}
	else if (PlayerOwner.ViewTarget.IsA('Pawn') && Pawn(PlayerOwner.ViewTarget).Controller != None)
	{
		PawnOwner = Pawn(PlayerOwner.ViewTarget);
	}
	else if ( PlayerOwner.Pawn != None )
	{
		PawnOwner = PlayerOwner.Pawn;
	}
	else
	{
		PawnOwner = None;
	}

	if ( (PawnOwner != None) && (PawnOwner.Controller != None) )
		ViewedInfo = PawnOwner.PlayerReplicationInfo;
	else
		ViewedInfo = PlayerOwner.PlayerReplicationInfo;

	// Setup the way we want to draw all HUD elements
	Canvas.Reset();
	Canvas.SpaceX=0;
	Canvas.bNoSmooth = True;

	Style = ERenderStyle.STY_Translucent;
	Canvas.DrawColor = WhiteColor;
	Canvas.Style = Style;
	ScaleX = Canvas.ClipX/640.0;
	ScaleY = Canvas.ClipY/480.0;
	flMinScaleY = FMin( ScaleX, ScaleY );
	flMinScaleX = flMinScaleY; 
	flSplitScreenMinScaleY = FMax( ScaleX, ScaleY ); // 0.5 in splitscreen, 0.9 in singleplayer xbox
	flSplitScreenMinScaleX = flSplitScreenMinScaleY;
	Canvas.Font = Font'Engine.DefaultFont';
}

simulated function DrawBeacon(gbxBeacons B, Canvas C, gbxHud H,  float X, float Y)
{
	B.DrawBeacon(PawnOwner,C,H,X,Y);
}

simulated function DrawStatus(Canvas Canvas)
{
}

/* UseKey()
- The player has hit the use key
*/
simulated function UseKey()
{
}

simulated function ActivateSecondaryWeaponSelect()
{
}

simulated function SelectPrevSecondaryWeapon()
{
}

simulated function SelectNextSecondaryWeapon()
{
}

simulated function SelectPrevSecondaryBucket()
{
}

simulated function SelectNextSecondaryBucket()
{
}

function HideEventActors( name szEventName, bool bHidden )
{
	local	Actor	a;

	ForEach AllActors(class'Actor', a, szEventName)
	{
		a.bHidden = bHidden;
	}
}

/* MoveSelectLeft()
- Move selection to the left
*/
exec function MoveSelectLeft()
{
}

/* MoveSelectRight()
- Move selection to the right
*/
exec function MoveSelectRight()
{
}

/* MoveSelectDown()
- Move selection down
*/
exec function MoveSelectDown()
{
}

/* MoveSelectUp()
- Move selection up
*/
exec function MoveSelectUp()
{
}

simulated function DrawFrontEndMenu(Canvas Canvas)
{
}

simulated function DrawAmmo(Canvas Canvas)
{
}

simulated function DrawGameSynopsis(Canvas Canvas);

function DrawTalkFace(Canvas Canvas, int i, float YPos)
{
}

//========================================
// Master HUD render function.

simulated function DrawHUD( canvas Canvas )
{
}

function DrawSpectatingHud (Canvas C)
{
	HUDSetup(C);

	DisplaySubTitles( C, -1 );
}

function Timer()
{
	local int i;

	// Age all localized messages.
	for (i=0; i<10; i++)
	{
		// Purge expired messages.
		if ( (LocalMessages[i].Message != None) && (LocalMessages[i].Lifetime != -1) && (Level.TimeSeconds >= LocalMessages[i].EndOfLife) )
			ClearMessage(LocalMessages[i]);
	}

	// Clean empty slots.
	for (i=0; i<9; i++)
	{
		if ( LocalMessages[i].Message == None )
		{
			CopyMessage(LocalMessages[i],LocalMessages[i+1]);
			ClearMessage(LocalMessages[i+1]);
		}
	}

	if ( (PlayerOwner == None) || (PawnOwner == None) || (PlayerOwner.GameReplicationInfo == None)
		|| (ViewedInfo == None) )
		return;
}

simulated function TellTime(int num)
{
	PlayerOwner.ReceiveLocalizedMessage( TimeMessageClass, Num );
}

simulated function Tick(float DeltaTime)
{
	Super.Tick(DeltaTime);

	IdentifyFadeTime = FMax(0.0, IdentifyFadeTime - DeltaTime);

	TutIconBlink += TutDir * DeltaTime;
	if ( TutIconBlink >= 1 )
	{
		TutDir *= -1;
		TutIconBlink = 1;
	}
	else if ( TutIconBlink <= 0 )
	{
		TutDir *= -1;
		TutIconBlink = 0;
	}

	if ( MessageFadeTime < 1.0 )
	{
		MessageFadeTime += DeltaTime * 8;
		if (MessageFadeTime > 1.0)
			MessageFadeTime = 1.0;
	}

	// Check to see if we are still in splitscreen...this is needed in case we allow a player to leave a splitscreen game
	// allowing the remaining player to finish the game in fullscreen against another opponent.
	UpdateSplitScreenFlag();
}

// Entry point for string messages.
simulated function Message( PlayerReplicationInfo PRI, coerce string Msg, name MsgType )
{
	local Class<LocalMessage> MessageClass;

	if ( bMessageBeep )
		PlayerOwner.PlayBeepSound();
	switch (MsgType)
	{
		case 'Say':
			MessageClass = class'SayMessagePlus';
			break;
		case 'TeamSay':
			MessageClass = class'TeamSayMessagePlus';
			break;
		case 'CriticalEvent':
			MessageClass = class'CriticalStringPlus';
			LocalizedMessage( MessageClass, 0, None, None, None, Msg );
			return;
		case 'DeathMessage':
			MessageClass = class'StringMessagePlus';
			break;
		case 'Pickup':
			PickupTime = Level.TimeSeconds;
		default:
			MessageClass = class'StringMessagePlus';
			break;
	}

	if ( ClassIsChildOf(MessageClass, class'SayMessagePlus') ||
				     ClassIsChildOf(MessageClass, class'TeamSayMessagePlus') )
	{
		TalkTime = MessageClass.Default.Lifetime + Level.TimeSeconds;
		TalkPRI = PRI;
   		Msg = MessageClass.static.AssembleString(self, 0, PRI, Msg);
	}
	AddTextMessage(Msg,MessageClass,PRI);
}

function ClearTextSubTitles()
{
	local int i;

	IconSubTitle = None;
    for( i=0; i<SubTitleCount; i++ )
    {
        TextSubTitles[i].Text = "";
        TextSubTitles[i].MessageLife = Level.TimeSeconds;
    }
}

function AddTextSubTitle(string M, class<LocalMessage> MessageClass, PlayerReplicationInfo PRI, float LifeTime, color aColor, bool fCentered)
{
	local int i;


	if( bMessageBeep && MessageClass.Default.bBeep )
		PlayerOwner.PlayBeepSound();

    for( i=0; i<SubTitleCount; i++ )
    {
        if ( TextSubTitles[i].Text == "" )
            break;
    }

    if( i == SubTitleCount )
    {
        for( i=0; i<SubTitleCount-1; i++ )
            TextSubTitles[i] = TextSubTitles[i+1];
    }

    TextSubTitles[i].Text = M;
    TextSubTitles[i].MessageLife = Level.TimeSeconds + LifeTime;
    TextSubTitles[i].TextColor = aColor;
    TextSubTitles[i].PRI = PRI;
    TextSubTitles[i].fCentered = fCentered;
}

function AddIconSubTitle(Material Icon, float LifeTime, color IconColor)
{
    IconSubTitle = Icon;
    IconSubTitleLife = Level.TimeSeconds + LifeTime;
    IconSubTitleColor = IconColor;
}

//================================================================================
// Identify Info

simulated function bool TraceIdentify(canvas Canvas)
{
	local actor Other;
	local vector HitLocation, HitNormal, StartTrace, EndTrace;

	if ( (PawnOwner == None) || (PawnOwner != PlayerOwner.Pawn) )
		return false;

	StartTrace = PawnOwner.Location;
	StartTrace.Z += PawnOwner.BaseEyeHeight;
	EndTrace = StartTrace + vector(PlayerOwner.Rotation) * 2048.0;
	Other = Trace(HitLocation, HitNormal, EndTrace, StartTrace, true);

	LastTraceActor = other;

	if ( IdentifyFadeTime == 0.0 )
		IdentifyTarget = None;

	if ( Pawn(Other) != None )
	{
		if ( (Pawn(Other).PlayerReplicationInfo != None) && !Other.bHidden )
		{
			IdentifyTarget = Pawn(Other).PlayerReplicationInfo;
			IdentifyFadeTime = 3.0;
		}
	}
	else if ( (Other != None) && SpecialIdentify(Canvas, Other) )
		return false;

	if ( (IdentifyFadeTime == 0.0) || (IdentifyTarget == None) || (IdentifyTarget.PlayerName == "") )
		return false;

	return true;
}

simulated function bool SpecialIdentify(Canvas Canvas, Actor Other )
{
	return false;
}

simulated function SetIDColor( Canvas Canvas, int type )
{
	if ( type == 0 )
		Canvas.SetDrawColor(0,160 * (IdentifyFadeTime / 3.0),0);
	else
		Canvas.SetDrawColor(0,255 * (IdentifyFadeTime / 3.0),0);
}

simulated function DrawTwoColorID( canvas Canvas, string TitleString, string ValueString, int YStart )
{
	local float XL, YL, XOffset, X1;

	Canvas.Style = Style;
	Canvas.StrLen(TitleString$": ", XL, YL);
	X1 = XL;
	Canvas.StrLen(ValueString, XL, YL);
	XOffset = Canvas.ClipX/2 - (X1+XL)/2;
	Canvas.SetPos(XOffset, YStart);
	SetIDColor(Canvas,0);
	XOffset += X1;
	Canvas.DrawText(TitleString);
	Canvas.SetPos(XOffset, YStart);
	SetIDColor(Canvas,1);
	Canvas.DrawText(ValueString);
	Canvas.DrawColor = WhiteColor;
}


//=====================================================================
// Deal with a localized message.

simulated function LocalizedMessage( class<LocalMessage> Message, optional int Switch, optional PlayerReplicationInfo RelatedPRI_1, optional PlayerReplicationInfo RelatedPRI_2, optional Object OptionalObject, optional String CriticalString )
{
	local int i;
	local PlayerReplicationInfo HUDPRI;

	if ( bMessageBeep && Message.Default.bBeep )
		PlayerOwner.PlayBeepSound();

	if ( ClassIsChildOf(Message, class'PickupMessagePlus') )
		PickupTime = Level.TimeSeconds;

	if (ClassIsChildOf(Message, class'gbxContextUseHUDMessage'))
	{
		if (Switch < 0)  // clear the message?
		{
			ContextUseMessage = None;
			ContextUseSwitch = Switch;
		}
		else
		{
			ContextUseMessage = Message;
			ContextUseSwitch = Switch;
			if (Message.Default.Lifetime > 0)
			{
				m_flContextUseLife = Level.TimeSeconds + Message.Default.Lifetime;
			}
			else
			{
				m_flContextUseLife = Message.Default.Lifetime;
			}
		}
		return;
	}

	if (Switch == -1)
	{
		for (i=0; i<9; i++)
		{
			ClearMessage(LocalMessages[i]);
		}
		return;
	}
	
	if ( !Message.Default.bIsSpecial )
	{
		if ( ClassIsChildOf(Message, class'SayMessagePlus') ||
						 ClassIsChildOf(Message, class'TeamSayMessagePlus') )
		{
			TalkTime = Message.Default.Lifetime + Level.TimeSeconds;
			TalkPRI = RelatedPRI_1;
		}
		// Bug 12898 - support player leaving the game message 2005-03-22 JWS
		else if ( ClassIsChildOf(Message, class'GameMessage') && Switch == 4)
		{
			// This code came from UT2k4, which used this code in a more general context than that player leave messages
			if( CriticalString == "" )
			{
				if ( (PawnOwner != None) && (PawnOwner.PlayerReplicationInfo != None) )
					HUDPRI = PawnOwner.PlayerReplicationInfo;
				else
					HUDPRI = PlayerOwner.PlayerReplicationInfo;
				if ( HUDPRI == RelatedPRI_1 )
					CriticalString = Message.static.GetRelatedString( Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject );
				else
					CriticalString = Message.static.GetString( Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject );
			}

			AddTextMessage( CriticalString, Message, RelatedPRI_1 );
		}
		return;
	}
	else
	{
		if ( CriticalString == "" )
			CriticalString = Message.Static.GetString(Switch, RelatedPRI_1, RelatedPRI_2, OptionalObject);
		if ( Message.Default.bIsUnique )
		{
			for (i=0; i<10; i++)
			{
				if (LocalMessages[i].Message != None)
				{
					if ((LocalMessages[i].Message == Message)
						|| (LocalMessages[i].Message.Static.GetOffset(LocalMessages[i].Switch, 24, 640)
								== Message.Static.GetOffset(Switch, 24, 640)) )
					{
						LocalMessages[i].Message = Message;
						LocalMessages[i].Switch = Switch;
						LocalMessages[i].RelatedPRI = RelatedPRI_1;
						LocalMessages[i].OptionalObject = OptionalObject;
						LocalMessages[i].LifeTime = Message.Default.Lifetime;
						LocalMessages[i].EndOfLife = Message.Default.Lifetime + Level.TimeSeconds;
						LocalMessages[i].StringMessage = CriticalString;
						LocalMessages[i].DrawColor = Message.Static.GetColor(Switch, RelatedPRI_1, RelatedPRI_2);
						LocalMessages[i].StringFont = Font'Engine.DefaultFont';
						return;
					}
				}
			}
		}
		for (i=0; i<10; i++)
		{
			if (LocalMessages[i].Message == None)
			{
				LocalMessages[i].Message = Message;
				LocalMessages[i].Switch = Switch;
				LocalMessages[i].RelatedPRI = RelatedPRI_1;
				LocalMessages[i].OptionalObject = OptionalObject;
				LocalMessages[i].EndOfLife = Message.Default.Lifetime + Level.TimeSeconds;
				LocalMessages[i].StringMessage = CriticalString;
				LocalMessages[i].DrawColor = Message.Static.GetColor(Switch, RelatedPRI_1, RelatedPRI_2);
				LocalMessages[i].LifeTime = Message.Default.Lifetime;
				LocalMessages[i].StringFont = Font'Engine.DefaultFont';
				return;
			}
		}

		// No empty slots.  Force a message out.
		for (i=0; i<9; i++)
			CopyMessage(LocalMessages[i],LocalMessages[i+1]);

		LocalMessages[9].Message = Message;
		LocalMessages[9].Switch = Switch;
		LocalMessages[9].RelatedPRI = RelatedPRI_1;
		LocalMessages[9].OptionalObject = OptionalObject;
		LocalMessages[9].EndOfLife = Message.Default.Lifetime + Level.TimeSeconds;
		LocalMessages[9].StringMessage = CriticalString;
		LocalMessages[9].DrawColor = Message.Static.GetColor(Switch, RelatedPRI_1, RelatedPRI_2);
		LocalMessages[9].LifeTime = Message.Default.Lifetime;
		LocalMessages[9].StringFont = Font'Engine.DefaultFont';
		return;
	}
}

function DisplaySubTitles(Canvas C, int nPass)
{
}

/*
function DisplayMessages(canvas Canvas)
{
	local float XPos, XClip, oOX, oOY, oCX, oCY;

	XPos = 0.25 * Canvas.ClipX;
	oOX = Canvas.OrgX;
	oOY = Canvas.OrgY;
	oCX = Canvas.ClipX;
	oCY = Canvas.ClipY;

	// @@@Hack for bad ammo drawing stuff since it's so small
	if (Scale<1)
		XPos = 195;
	else
		XPos = 195*Scale;

	XClip = Canvas.ClipX - (235*Scale) - XPos ;

	Canvas.SetOrigin(XPos, 5);
	Canvas.SetClip(XClip,Canvas.ClipY);

	DisplayMessagesOld(Canvas);

	Canvas.OrgX  = oOX;
	Canvas.OrgY  = oOY;
	Canvas.ClipX = oCX;
	Canvas.ClipY = oCY;

	Canvas.Reset();
}
*/
simulated function DrawPawnTrackers(Canvas Canvas)
{
	local Pawn p,PlayerPawn;
	local vector vecPawnView;
	local float fX;
	local float fY;
	local gbxWeapon PlayerWeap;
	local vector X, Y, Z, L, V;

	PlayerPawn = PlayerOwner.Pawn;

	if (PlayerPawn==None)
		return;

	GetAxes(PlayerPawn.GetViewRotation(), X, Y, Z);

	foreach DynamicActors(Class'Pawn', p)
	{

		if ( (P!=PlayerPawn) && (!P.bInvulnerableBody) )
		{

			// Get a vector from the player to the pawn
			vecPawnView = P.Location - PlayerPawn.Location - (PlayerPawn.EyeHeight * vect(0,0,1));

			// Is he visible to the player

			if ( PawnIsVisible(vecPawnView,X,P) )
			{
				L = P.Location + ( Vect(0,0,1) * P.CollisionHeight );
				V = PlayerOwner.Player.Console.WorldToScreen(L, PlayerPawn.Location + (PlayerPAwn.EyeHeight * Vect(0,0,1)), PlayerPawn.Rotation);
				fx = V.X;
				fy = V.Y;

				// Allow the Weapon to track players as well

				PlayerWeap = gbxWeapon(PlayerPawn.Weapon);

				if ( ( (PlayerWeap==None) || (!PlayerWeap.TrackPlayer(Canvas, fX, fY, P)) ) &&
						 (PawnIsValid(vecPawnView, X, p)) && PawnIsInRange(P) )
				{
					// draw stuff!

					DrawPawnInfo(Canvas, fX, fY, p);
				}
			}
		}
	}
}

simulated function bool PawnIsVisible(vector vecPawnView, vector X, pawn P)
{
	local vector StartTrace, EndTrace;

    if ( (PawnOwner == None) || (PlayerOwner==None) )
		return false;

	if ( PawnOwner != PlayerOwner.Pawn )
		return false;

	if ( (vecPawnView Dot X) <= 0.70 )
		return false;

	StartTrace = PawnOwner.Location;
	StartTrace.Z += PawnOwner.BaseEyeHeight;

	EndTrace = P.Location;
	EndTrace.Z += P.BaseEyeHeight;

	if ( !FastTrace(EndTrace, StartTrace) )
		return false;

	return true;
}

simulated function bool PawnIsInRange(pawn P)
{
	if ( Vsize(P.Location - PawnOwner.Location) > 4096)
		return false;

	return true;
}

simulated function bool PawnIsValid(vector vecPawnView, vector X, pawn P)
{
	return false;
}

// Should be subclassed
simulated function DrawPawnInfo(Canvas canvas, float screenX, float screenY, pawn P);

simulated function DrawPercBar(Canvas Canvas, int Width, float ScreenX, float ScreenY, float Perc)
{
	local float used;
	Canvas.SetPos(ScreenX - (width/2),ScreenY);
	Canvas.SetDrawColor(255,0,0);
	Canvas.DrawRect(Texture'engine.WhiteSquareTexture', Width, 4);

	Canvas.SetPos(ScreenX - (width/2),ScreenY);
	Canvas.SetDrawColor(0,255,0);
	Used = float(Width) * Perc;
	Canvas.DrawRect(Texture'engine.WhiteSquareTexture', Used, 4);
}

simulated function RegisterInWorldIcon( InWorldIcon icon )
{
	local int ndx;

	ndx = FindInWorldIcon( icon );
	if( ndx < 0 )
	{
		InWorldIcons.Length = InWorldIcons.Length + 1;
		InWorldIcons[ InWorldIcons.Length - 1 ] = icon;
	}
}

simulated function UnregisterInWorldIcon( InWorldIcon icon )
{
	local int ndx;

	ndx = FindInWorldIcon( icon );
	if( ndx >= 0 )
	{
		InWorldIcons.Remove( ndx, 1 );
	}
}

simulated function int FindInWorldIcon( InWorldIcon icon )
{
	local int i;

	for( i = 0; i < InWorldIcons.Length; ++i )
	{
		if( InWorldIcons[ i ] == icon )
		{
			return i;
		}
	}

	return -1;
}

simulated function RegisterVictoryCondition( gbxBaseVictoryCondition VC )
{
	local int ndx;

	ndx = FindVictoryCondition( VC );
	if( ndx < 0 )
	{
		VictoryConditions.Length = VictoryConditions.Length + 1;
		VictoryConditions[ VictoryConditions.Length - 1 ] = VC;
	}
}

simulated function UnRegisterVictoryCondition( gbxBaseVictoryCondition VC )
{
	local int ndx;

	ndx = FindVictoryCondition( VC );
	if( ndx >= 0 )
	{
		VictoryConditions.Remove( ndx, 1 );
	}
}

simulated function int FindVictoryCondition( gbxBaseVictoryCondition VC )
{
	local int i;

	for( i = 0; i < VictoryConditions.Length; ++i )
	{
		if( VictoryConditions[ i ] == VC )
		{
			return i;
		}
	}

	return -1;
}

simulated event PostRender( canvas MyCanvas )
{
	local ActorLite AL;
	local Pawn P;

	HUDSetup(MyCanvas);

	if (PlayerOwner != None)
	{
		P = Pawn(PlayerOwner.ViewTarget);
		if ( (P != None) && (P.Weapon != None) && P.Weapon.IsA( 'TurretWeapon' ) )
		{
			TurretWeapon( P.Weapon ).PostRender( MyCanvas );
		}
	}

	Super.PostRender( MyCanvas );	

	if (!bCheckedPathNodes)
	{
		bCheckedPathNodes = true;

		for (AL=Level.NavigationPointList; AL!=None; AL=AL.nextNavigationPoint)
		{
			if (AL.bIsNavigationPoint)
			{
				if (NavigationPoint(AL).bPathsChanged)
				{
					bWarnAboutPath = true;
					fPathWarnTimeLow = Level.TimeSeconds + 15;	// warn in 15 seconds from now
					fPathWarnTimeHigh = fPathWarnTimeLow + 3;	// warn for 3 seconds
				}

				bHasPathNodes = true;
			}
			else if (AL.bIsNavigationPointLite)
			{
				if (NavigationPointLite(AL).bPathsChanged)
				{
					bWarnAboutPath = true;
					fPathWarnTimeLow = Level.TimeSeconds + 15;	// warn in 15 seconds from now
					fPathWarnTimeHigh = fPathWarnTimeLow + 3;	// warn for 3 seconds
				}

				bHasPathNodes = true;
			}
		}
	}

	if ((bHasPathNodes) && (bWarnAboutPath))
	{
		if ((fPathWarnTimeLow < Level.TimeSeconds) && (fPathWarnTimeHigh > Level.TimeSeconds))
		{
			MyCanvas.SetPos( 40, (MyCanvas.ClipY / 2) - 32 );
			MyCanvas.DrawTile(texture'BadPaths', 128, 64, 0, 0, texture'BadPaths'.USize, texture'BadPaths'.VSize);
		}
		else if (fPathWarnTimeHigh < Level.TimeSeconds)
		{
			fPathWarnTimeLow = Level.TimeSeconds + 15;	// warn again in 15 seconds
			fPathWarnTimeHigh = fPathWarnTimeLow + 3;	// warn for 3 seconds
		}
	}
}

exec function AdjustPixelAspect()
{
	bAdjustPixelAspect = !bAdjustPixelAspect;
}

simulated function DisplayPawnDamagedInspector( gbxPawn hurtPawn )
{
	local gbxInspectorMan myInspectorMan;

	if (hurtPawn == None)
		return;

	hurtPawn = hurtPawn.GetInspectorPawn();  // allow this Pawn to provide an inspector replacement

	// Is there already an inspector up about this guy?
	myInspectorMan = FindInspectorRegardingObject( hurtPawn );

	if( myInspectorMan != None )
	{
		// He's already displayed. Refresh his time.
		myInspectorMan.ExtendLife();
	}
	else
	{
		myInspectorMan = GetNewInspector();

		if( myInspectorMan != None )
		{
			// Show the new one, but wait for the blocking inspector to get out of the way.
			myInspectorMan.ShowPanel( hurtPawn, hurtPawn.myInspectorClass, 0.5 );
		}
	}
}

simulated function DisplayPawnDeathInspector( gbxPawn deadPawn )
{
	local gbxInspectorMan myInspectorMan;

	if (deadPawn == None)
		return;

	deadPawn = deadPawn.GetInspectorPawn();  // allow this Pawn to provide an inspector replacement

	// Is there already an inspector up about this guy?
	myInspectorMan = FindInspectorRegardingObject( deadPawn );

	if( myInspectorMan != None )
	{
		// If this inspector has not yet been demoted, just re-use it.
		// Otherwise, hide it and make a new one.

		if(( myInspectorMan.transitionState != TS_Hiding && myInspectorMan.transitionState != TS_FadingOut && myInspectorMan.transitionState != TS_None ) &&
			 myInspectorMan.DemotionLevel <= 0 )
		{
			myInspectorMan.ExtendLife( true );
			return;
		}
		else
		{
			myInspectorMan.Hide( 0.125 );		// Hide the old one.
		}
	}

	myInspectorMan = GetNewInspector();

	if( myInspectorMan != None )
	{
		myInspectorMan.ShowPanel( deadPawn, deadPawn.myInspectorClass, 0.5,, true /*fade out rather than hide*/ );	
	}
}

simulated function gbxInspectorMan FindInspectorRegardingObject( Object anObject )
{
	local gbxInspectorMan myInspectorMan;

	if( anObject == None )
	{
		return None;
	}

	for( myInspectorMan = NewestInspector; myInspectorMan != None; myInspectorMan = myInspectorMan.OlderInspector )
	{
		if(( myInspectorMan.IsVisible() || myInspectorMan.IsWaiting() ) && 
			 (myInspectorMan.myPanelObject == anObject))
		{
			return myInspectorMan;
		}
	}

	return None;
}

simulated function UpdateInspectors( Canvas aCanvas )
{
	local gbxInspectorMan myInspectorMan, myStandIn, blockingInspector;
	local int iListOrder;
	
	// Find any blocking (non-demotable) inspector.

	for( blockingInspector = NewestInspector; blockingInspector != None; blockingInspector = blockingInspector.OlderInspector )
	{
		if( !blockingInspector.IsDemotable() )
		{
			// Found one.
			break;
		}
	}


	myInspectorMan = NewestInspector;

	while( myInspectorMan != None )
	{
		if (myInspectorMan.myHud == None) 
		{
			myInspectorMan.myHud = Self;
		}

		// Skip until we find the blocking inspector.
		if( blockingInspector != None && blockingInspector != myInspectorMan )
		{
			myInspectorMan = myInspectorMan.OlderInspector;
			continue;
		}

		// We only reach here once we're ready to start drawing inspectors, because the current one
		// is either the blocker or someone below him.
		blockingInspector = None;

		myInspectorMan.StopWaiting();

		// Draw the inspector.
		myInspectorMan.DrawGBXHud( aCanvas, Self, MyFont, iListOrder );
		++iListOrder;

		if( myInspectorMan.WantsDelete() )
		{
			myStandIn = myInspectorMan.OlderInspector;

			if( myInspectorMan == NewestInspector )
			{
				NewestInspector = myInspectorMan.OlderInspector;
			}

			myInspectorMan.SoonToBeDeleted();

			delete( myInspectorMan );
			myInspectorMan = myStandIn;
		}
		else
		{
			myInspectorMan = myInspectorMan.OlderInspector;
		}
	}

//	LogInspectors();
}
/*
simulated function LogInspectors()
{
	local gbxInspectorMan myInspectorMan;
	Log( self $ ".LogInspectors() vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv", 'jmw' );
	for( myInspectorMan = NewestInspector; myInspectorMan != None; myInspectorMan = myInspectorMan.OlderInspector )
	{
		Log( myInspectorMan $ ": demotion= " $ myInspectorMan.DemotionLevel $ " newer = " $ myInspectorMan.NewerInspector, 'jmw' );
	}
	Log( self $ ".LogInspectors() ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^", 'jmw' );
}
*/

simulated function gbxInspectorMan GetNewInspector()
{
	local gbxInspectorMan newInspectorMan;
		
	newInspectorMan = new( None ) class'gbxBase.gbxInspectorMan';

	if( newInspectorMan == None )
	{
		Log( self $ ".GetNewInspector(): ERROR: new( None ) class'gbxBase.gbxInspectorMan' refused; try increasing gbxInspectorMan pool size." );
		return None;
	}

	newInspectorMan.myHud = self;

	newInspectorMan.OlderInspector = NewestInspector;
	if( NewestInspector != None )
	{
		NewestInspector.NewerInspector = newInspectorMan;
	}
	NewestInspector = newInspectorMan;

	return newInspectorMan;
}

simulated function RemoveInspector(Object ObjectToRemove)
{
	local gbxInspectorMan pInspectorMan;

	// walk the doublely linked-list looking for a match...
	pInspectorMan = NewestInspector;

	while (pInspectorMan != None)
	{
		if (pInspectorMan.myPanelObject == ObjectToRemove)
		{
			// see if this is the first item in the list...
			if (pInspectorMan.NewerInspector == None)  // no previous item?
			{
				NewestInspector = pInspectorMan.OlderInspector;
				pInspectorMan.SoonToBeDeleted();  // unlink this from the list
				delete( pInspectorMan );
				break;
			}
			else  // else, just unlink it from the list
			{
				pInspectorMan.SoonToBeDeleted();  // unlink this from the list
				delete( pInspectorMan );
				break;
			}
		}
		pInspectorMan = pInspectorMan.OlderInspector;
	}
}

simulated function ResetInspectors()
{
	local gbxInspectorMan myInspectorMan;
	for( myInspectorMan = NewestInspector; myInspectorMan != None; myInspectorMan = myInspectorMan.OlderInspector )
	{
		myInspectorMan.Reset();
	}
}

// Lame stubs to solve package dependency problems
function SetTrainingText(string Text, float lifetime, bool bShowInOracleCam);
function string ConvertToButtonizedMessage(string Message);

simulated function SetHUDClock( float flBombClockTime );

function ClearObjectiveOverlay();
function SetObjectiveString( string szObjString, EObjectiveComplete bObjComplete, float flObjStringTime, bool bObjPrimary, bool bCriticalMessage );

defaultproperties
{
	StartMessage="Brothers in Arms"
    TourneyMessage="Waiting for other players."
    WaitingMessage1="Waiting for ready signals."
	WaitingMessage2="(Use your fire button to toggle ready!)"
	SingleWaitingMessage="Press Fire to start."
	gamegoal="frags wins the match."
    ReadyMessage="You are READY!"
    NotReadyMessage="You are NOT READY!"
	EdgeOffsetX=16
	EdgeOffsetY=16
	Style=3
	IdentifyName="Name:"
	IdentifyHealth="Health:"
	bStartUpMessage=True
	WhiteColor=(R=181,G=181,B=153,A=255)
	LiveFeed="Live Feed from "
	TimeMessageClass=class'TimeMessage'
	TutDir=+1.0
	FontInfoClass="Engine.FontInfo"
	StartupHeight=3
	LoadOutMessage="Loadout:"
	LoadOutCycle=" (F7 cycles)."
//	RightHud(0)=material'WG_HUD.HUD.map_01'
//	RightHud(1)=material'WG_HUD.HUD.map_01'
//	LeftHud(0)=material'WG_HUD.HUD.ammo_holder'
//	LeftHud(1)=material'WG_HUD.HUD.ammo_holder'

    SubTitleCount=4

	m_nSubTitleX=200
	m_nSubTitleY=250
	m_fShowSubTitleBackground=true

	bCheckedPathNodes=false
	bHasPathNodes=false
	bWarnAboutPath=false
	fPathWarnTimeLow=-1
	fPathWarnTimeHigh=-1

	bOptimizedCompass=false
	bAdjustPixelAspect=true

	flSplitScreenScale = 0.75
	bIsSplitScreen = false

	PortraitDamageOverlays[0]=texture't_interface_mb.head_shots.damage_lvl_1'
	PortraitDamageOverlays[1]=texture't_interface_mb.head_shots.damage_lvl_2'
	PortraitDamageOverlays[2]=texture't_interface_mb.head_shots.damage_lvl_3'

	PortraitDeathOverlay=Texture't_interface_mb.HUD.dead_x'

	m_szHintText="Hint"
}
