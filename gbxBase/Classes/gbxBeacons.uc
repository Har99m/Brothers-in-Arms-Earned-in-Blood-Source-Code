// ====================================================================
//  Class:  WarfareGame.Beacons
//
//  <Enter a description here>
//
// (c) 2001, Epic Games, Inc - All Rights Reserved
// ====================================================================

class gbxBeacons extends Trigger
	abstract
	native;


var()	bool				m_bTouchActivate;	// Turn off the beacon and move to the next beacon, if one is availble, when touched.
var()	Color				m_MarkerColor;
var()	Material			Icon;				// 32x32 material to display
var()	bool				bEnabled;			// Is this beacon active
var()	string				MyInWorldIconClass;	// Class name for the InWorldIcon
var()	localized string	TitleString;		// String displayed when browsed in the Oracle camera.
var()	ETeamIdentifier		Team;				// Which team owns this beacon
var()   localized string	CompassStrings[2];	// One character label for beacons on the compass for MP objectives.
var()   Material			m_ObjectiveImage;	// The image that will be displayed in the objective list inspector in tactical view.
var()	array<name>			m_WaypointListTag;	// List of waypoint tags along the way to this main objective
var		array<Actor>		m_WaypointList;		// List of waypoints along the way to this main objective

var		bool		bDrawDistance;		// Should we display the distance
var		bool		bOptional;			// Should this be displayed all the time
var		bool		bDrawReservoirTip;	// Should draw the tip on the objective arrow

var()	bool		bNotInSAView;		// Don't show this objective beacon in the situational awareness view
var()	bool		bNoDirectionArrow;	// Don't show an arrow toward this objective beacon on the hud compass
var()	bool		bNoDistanceArc;		// Don't show a distance arc to this objective beacon on the hud compass

var		float		VisibleTime;		// If Optional, how long to display them for
var		float		Alpha;				// How transparent are they?
var		InWorldObjectiveIcon	MyIcon;	// An InWorldObjectiveIcon for this beacon.  Created and destroyed as necessary
var     int         CompassStringIndex;	

var	Canvas.CanvasIcon		CustomTexture; // Will use a custom image for the bar in the Oracle camera.


native simulated function Actor FindClosestWaypoint( Pawn aPlayerPawn );
// GEARBOX - These 3 PlayerController parametric functions are needed for multiplayer beacons
// to have correct behavior in splitscreen. 2004-05-31 JWS
native simulated function bool VisibleToPlayer( PlayerController PC );
native simulated function vector GetLocationForPlayer( PlayerController PC );
native simulated function Color GetMarkerColorForPlayer( PlayerController PC );

cpptext
{
	virtual AActor* FindClosestWaypoint( APawn *aPlayerPawn );
	virtual UBOOL VisibleToPlayer( APlayerController *PC );
	virtual FVector GetLocationForPlayer( APlayerController* PC );
	virtual FColor GetMarkerColorForPlayer( APlayerController* PC );
}


replication
{
	reliable if (bNetDirty && Role==ROLE_Authority)
		Team, bEnabled, bNotInSAView, bNoDirectionArrow, bNoDistanceArc;
	reliable if (bNetInitial && Role == ROLE_Authority)
		m_MarkerColor, TitleString, CompassStringIndex, bDrawReservoirTip;
}

simulated event Destroyed()
{
	local Controller C;
	local PlayerController PC;
	local gbxHUD myHUD;

	// remove this inspector from all HUDs (could be split screen on Xbox)...
	for ( C=Level.ControllerList; C!=None; C=C.NextController )
	{
		PC = PlayerController(C);
		if (PC != None)
		{
			myHUD = gbxHUD(PC.myHUD);

			if (myHUD != None)
			{
				MyHUD.RemoveInspector(self);
			}
		}
	}
}

simulated function DrawIcon(Canvas C, gbxHud H, float Scale, float X, float Y);

simulated function DrawBeacon(pawn Who, Canvas C, gbxHud H,  float X, float Y)
{
	local float xl,yl,dist, RangeToTarget, DistanceScale;
	local string s;

	RangeToTarget = VSize(Location - Who.Location);
	DistanceScale = (640 / RangeToTarget) * 85 / PlayerController(Who.Controller).FOVAngle;

	DistanceScale=fClamp(DistanceScale,0.25,1);
	DrawIcon(C,H,DistanceScale,X,Y);

	if (bDrawDistance)
	{
		Dist = (Vsize(Location - Who.Location) / 2) * 0.0254;
		C.Font = Font'Engine.DefaultFont';
		s = ""$int(Dist)$"m";
		C.Strlen(s,xl,yl);
		C.SetPos(x-(xl/2),y+20);
		C.SetDrawColor(255,255,0);
		C.DrawText(s,true);
	}
}

simulated function String GetHumanReadableName()
{
	return Level.S_Localize("TitleString", , ""$Name);
//	if ( TitleString == "" )
//		return Super.GetHumanReadableName();
//	return TitleString;
}

function Trigger(actor Other, pawn EventInstigator)
{
	local PlayerController		humanPlayer;
	local int					i;

	bEnabled = !bEnabled;
	if (bEnabled)
	{
		for( humanPlayer = Level.PlayerControllerList; humanPlayer != None; humanPlayer = humanPlayer.nextPlayerController )
		{
			if (humanPlayer != None)
			{
				if (Viewport(humanPlayer.player) == None)
				{
					continue;
				}
				for (i = 0; i < gbxHUD(humanPlayer.MyHud).MAX_OBJECTIVE_BEACONS; i++)
					if (gbxHUD(humanPlayer.MyHud).m_ObjectiveBeacons[i] == None)
					{
						gbxHUD(humanPlayer.MyHud).m_ObjectiveBeacons[i] = self;
						break;
					}
			}
		}
	}
	super.Trigger(Other,EventInstigator);
}

function CreateMyInWorldIcon()
{
	local class<InWorldObjectiveIcon>	InWorldIconClass;

	//Log(self $ " gbxBeacons()::CreateMyInWorldIcon() begin", 'BeaconsIcons');

	if( MyIcon != None && MyIcon.bDeleteMe )
	{
		MyIcon = None;

		//Log(self $ " gbxBeacons()::CreateMyInWorldIcon() set MyIcon to None", 'BeaconsIcons');
	}

	if( MyIcon == None )
	{
		InWorldIconClass = class<InWorldObjectiveIcon>( DynamicLoadObject( MyInWorldIconClass, class'Class' ));
		MyIcon = Spawn( InWorldIconClass );
		MyIcon.SetBase( self );
		MyIcon.SetBeacon( self );

		//Log(self $ " gbxBeacons()::CreateMyInWorldIcon() spawned new icon", 'BeaconsIcons');
	}

	//Log(self $ " gbxBeacons()::CreateMyInWorldIcon() end", 'BeaconsIcons');
}

function Tick( float DeltaTime )
{
	if( Level.Game.bOracleCamActive && bEnabled )
	{
		CreateMyInWorldIcon();
		MyIcon.Show();
	}
	else if( MyIcon != None )
	{
		if( MyIcon.bDeleteMe )
			MyIcon = None;
		else
			MyIcon.HideAndDestroy();
	}
}

simulated function MakeVisible()	// Make it visible for a bit
{
	GotoState('VisibleForABit');
}

state VisibleForABit
{

	simulated event Tick(float Delta)
	{
		if (VisibleTime>0)
		Alpha -= (255*VisibleTime) * Delta;
	}

	simulated event Timer()
	{
		bEnabled = false;
		Gotostate('');
	}


	simulated function BeginState()
	{
		//Log(self $ " state VisibleForABit happening", 'BeaconsIcons');
		Alpha=1;
		bEnabled = true;
		SetTimer(VisibleTime,false);
	}

}


//=============================================================================
// Trigger logic.

//
// See whether the other actor is relevant to this trigger.
//
function bool IsRelevant( actor Other )
{
	if( !bInitiallyActive )
		return false;
	switch( TriggerType )
	{
	case TT_HumanPlayerProximity:
			return (Pawn(Other) != None) && Pawn(Other).IsHumanControlled();
		case TT_PlayerProximity:
			return (Pawn(Other) != None) && (Pawn(Other).IsPlayerPawn() || Pawn(Other).WasPlayerPawn());
		case TT_PawnProximity:
			return (Pawn(Other) != None) && Pawn(Other).CanTrigger(self);
		case TT_ClassProximity:
			return ClassIsChildOf(Other.Class, ClassProximityType);
		case TT_AnyProximity:
			return true;
		case TT_Shoot:
			return ( (Projectile(Other) != None) && (Projectile(Other).Damage >= DamageThreshold) );
	}
}


//
// Called when something touches the trigger.
//
function Touch( actor Other )
{
	if (m_bTouchActivate && IsRelevant( Other ))
	{
		bEnabled = false;
		Super.Touch( Other );
	}
}


function SetStatus( bool bEnabledIn )
{
	local PlayerController	humanPlayer;
	local int				i;

	bEnabled = bEnabledIn;

	humanPlayer = Level.GetLocalPlayerController();

	if (humanPlayer != None)
	{
		for (i = 0; i < gbxHUD(humanPlayer.MyHud).MAX_OBJECTIVE_BEACONS; i++)
			if (bEnabled)
				if (gbxHUD(humanPlayer.MyHud).m_ObjectiveBeacons[i] == None)
				{
					gbxHUD(humanPlayer.MyHud).m_ObjectiveBeacons[i] = self;
					break;
				}
			else
				if (gbxHUD(humanPlayer.MyHud).m_ObjectiveBeacons[i] == self)
				{
					gbxHUD(humanPlayer.MyHud).m_ObjectiveBeacons[i] = None;
					break;
				}
	}
}

// This code is here so that the client can get the beacons reliably. It works in combination with the hud's ability
// to add beacons to itself to ensure that every beacon is on every hud, no matter what order they arrived from the network. 2004-06-01 JWS
simulated function PostBeginPlay()
{
	local int i, count;
	local PlayerController humanPlayer;
	local gbxHUD hud;

	Super.PostBeginPlay();

	// This is the correct place to do the waypoint Initialization for two reasons. Previously, it was done in WargameHUD.
	//
	// Reason 1:
	// That doesn't work because there is no guarantee that the beacons will arrive on the client before
	// the HUD does. Since some beacons could arrive after the HUD, those beacons would never have the
	// waypoint list initialized. Since this is done in a simulated function, and the waypoint list is not
	// replicated, it requires that all waypoint Actors must be on the client already when this is called.
	// That means the waypoints will not work in multiplayer if they refer to any Actor that is replicated,
	// rather than one that already exists on the client.
	//
	// Reason 2:
	// Besides that, it makes more sense for the beacon itself to initialize the waypoint list anyways. 2004-10-20 JWS
	InitializeWaypointList();

	Log(self $ " gbxBeacons::PostBeginPlay() called", 'JWS');

	for( humanPlayer = Level.PlayerControllerList; humanPlayer != None; humanPlayer = humanPlayer.nextPlayerController )
	{
		if ( Viewport(humanPlayer.Player) != None )
		{
			hud = gbxHUD(humanPlayer.MyHud);

			if (hud != None)
			{
				count = ArrayCount(hud.m_ObjectiveBeacons);

				for (i = 0; i < count; i++)
				{
					if (hud.m_ObjectiveBeacons[i] == None)
					{
						log (self$" Added to Objective List in gbxBeacon");
						hud.m_ObjectiveBeacons[i] = self;
						break;
					}
				}
			}
		}
	}
}

simulated function InitializeWaypointList()
{
	local		int		i;
	local		Actor	aWaypoint;
	local		bool	fFound;
	
	for (i = 0; i < m_WaypointListTag.Length; i++)
	{
		fFound = false;
		ForEach DynamicActors(class'Actor', aWaypoint, m_WaypointListTag[i])
		{
			m_WaypointList[i] = aWaypoint;
			fFound = true;
			break;
		}
		
		if (!fFound)
		{
			log("Error: Waypoint "$m_WaypointListTag[i]$" not found for objective "$tag$".");
		}
	}
}


defaultproperties
{
	bStatic=false
	bAlwaysRelevant=true
	RemoteRole=ROLE_SimulatedProxy
	bEnabled=true
	Alpha=1
	m_bTouchActivate=false
	Team = TEAM_None

    SoundVolume=0
    CollisionRadius=+00040.000000
    CollisionHeight=+00040.000000
    bCollideActors=True
	Texture=Texture'Engine.S_Keypoint'

	m_MarkerColor=(R=146,G=141,B=126,A=175)

	MyInWorldIconClass="gbxBase.InWorldObjectiveIcon"
	CompassStrings(0) = "A"
	CompassStrings(1) = "B"
	bDrawReservoirTip = false

	bSkipActorPropertyReplication=true
	bOnlyDirtyReplication=true
}
