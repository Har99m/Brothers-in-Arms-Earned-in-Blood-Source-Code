// GEARBOX 2004-05-06 JWS created
//
// usage: controls how the McGuffins are spawned and operated in the map. set the tag to be what the trigger should hit when victory is achieved.
//		  when triggered, the game ends and the triggering player's team is the victor. set McGuffinTag to match the set of McGuffins this should manage.
class gbxMcGuffinVictoryCondition extends gbxPrimaryVictoryCondition
	placeable
	native;

#exec OBJ LOAD FILE=..\texture\t_interface_mb.utx

enum EMcGuffinType
{
	McGuffin_Book,
	McGuffin_Satchel
};

// constants
const MAX_MCGUFFIN_TRIGGERS = 10;

// properties
var() int McGuffinCount1P;                  // specifies how many McGuffins are created in a 1 player game (only skirmish supports 1 player games)
var() int McGuffinCount2P;					// specifies how many McGuffins are created in a 2 player game
var() int McGuffinCount3PUSUnderdog;		// specifies how many McGuffins are created in a 3 player game when the Us team is the underdog
var() int McGuffinCount3PGermanUnderdog;	// specifies how many McGuffins are created in a 3 player game when the German team is the underdog
var() int McGuffinCount4P;					// specifies how many McGuffins are created in a 4 player game

var float BattleDialogOnGroundDelay;

// GBX:naj - TESTnaj
//var bool bDoMcGuffinOnGroundDialogue;

var(gbxMcGuffinBeacon) bool VisibleToEnemyDropped;		// if true, the enemy team can see the beacon when your team owned the McGuffin and then dropped it
var(gbxMcGuffinBeacon) bool VisibleToEnemyHeld;			// if true, the enemy team can see the beacon when your team owned the McGuffin and then dropped it
var(gbxMcGuffinBeacon) bool EmptyLocationVisibleUS;		// if true, the US team can see empty McGuffin location until one is picked up
var(gbxMcGuffinBeacon) bool EmptyLocationVisibleGerman;	// if true, the German team can see empty McGuffin location until one is picked up
var(gbxMcGuffinBeacon) bool UnfoundVisibleUS;			// if true, the US team can see the initial McGuffin pickup (before either team has picked it up)
var(gbxMcGuffinBeacon) bool UnfoundVisibleGerman;		// if true, the German team can see the initial McGuffin pickup (before either team has picked it up)

var() bool AllowUSPickup;					// allows US players to pickup the McGuffin
var() bool AllowGermanPickup;				// allows German players to pickup the McGuffin
var() int MaximumMcGuffinsPerPlayer;		// specifies the maximum number of McGuffins each player may carry
var() Name McGuffinLocationTag;				// specifies which gbxMcGuffinLocations to send McGuffins to
var() Name McGuffinTag;						// specifies which McGuffins to manage.
var() class<gbxMcGuffin> McGuffinClass;		// specifies what kind of McGuffin to manage
var() EMcGuffinType	McGuffinTypeIcon;	// determines what type of McGuffin is used in map; icon drawn on HUD.

// internal state
var array<gbxMcGuffinLocation> McGuffinLocations;
var int McGuffinsFound;
var int McGuffinOwners[3]; // This must match ETeamIdentifier length...
var Canvas.CanvasIcon McGuffinIcon;
var ETeamIdentifier victorTeam;
var int iNumMcGuffins;		// Save this value when the game starts, because calling GetNumMcGuffins() could change if players leave the game.
var Canvas.CanvasIcon GrimeIcon;
var Canvas.CanvasIcon RingIcon;
var Canvas.CanvasIcon USIcon;
var Canvas.CanvasIcon GermanIcon;
var Canvas.CanvasIcon BackgroundIcon;
var Canvas.CanvasIcon BackgroundIconPrime;
var Color BackgroundUSColor;
var Color BackgroundGermanColor;

var gbxMcGuffinTrigger McGuffinTriggers[MAX_MCGUFFIN_TRIGGERS];

// hud related
var   int   IconSpacing;
var   int   IconSpacingY;
var   int	McGuffinBackgroundX;
var   int	McGuffinBackgroundY;
var   int   McGuffinBackgroundSplitscreenX;
var   int   McGuffinBackgroundSplitscreenY;

var   int   FirstMcGuffinX;
var   int   FirstMcGuffinY;
var   int	FirstMcGuffinYSplitscreen;
var   int   TeamIconOffsetX;
var   int   TeamIconOffsetY;
var   int   TeamIconOffsetSplitScreenX;
var   int   TeamIconOffsetSplitScreenY;

var   int   ObjectiveOffsetY;
var   int   FirstObjectiveX;
var   int   FirstObjectiveY;
var   int	FirstObjectiveSplitscreenX;
var   int	FirstObjectiveSplitscreenY;
var   int   ObjectiveIconSpacing;

var   int	McGuffinRingU;			// Outer shape
var	  int   McGuffinRingV;
var   int	McGuffinRingWidth;
var   int   McGuffinRingHeight;
var   float McGuffinRingScale;
var   int   McGuffinRingX;
var   int   McGuffinRingY;
var   int	McGuffinRingSplitscreenX;
var   int	McGuffinRingSplitscreenY;

var	  bool  bAnnounceMcGuffinDrop;		// If true, text and audio will be given when a McGuffin is dropped.

// network replication
replication
{
	reliable if (bNetDirty && Role == ROLE_Authority)
		McGuffinOwners, McGuffinTriggers;

	reliable if (bNetInitial && Role == ROLE_Authority)
		VisibleToEnemyDropped, VisibleToEnemyHeld, EmptyLocationVisibleUS, EmptyLocationVisibleGerman, UnfoundVisibleUS, UnfoundVisibleGerman, McGuffinTag, McGuffinIcon, iNumMcGuffins;
}

function PostNetBeginPlay()
{
	local gbxMcGuffinTrigger trigger;
	local int count;

	Super.PostNetBeginPlay();

	count = 0;

	foreach DynamicActors(class'gbxMcGuffinTrigger', trigger)
	{
		if ( count < MAX_MCGUFFIN_TRIGGERS )
		{
			Log( self$ " gbxMcGuffinVC::PostBeginPlay() Found trigger: " $ trigger $ " assigning number " $ count, 'MP');
			
			trigger.Beacon.AssignDestinationNumber(count);
			McGuffinTriggers[ count ] = trigger;
			McGuffinTriggers[ count ].Beacon.CompassStringIndex = count;
		}

		count++;
	}

	if ( count > MAX_MCGUFFIN_TRIGGERS )
		Warn( self$ " gbxMcGuffinVictoryCondition::PostNetBeginPlay() Map has " $count$ " McGuffinTriggers and only " $MAX_MCGUFFIN_TRIGGERS$ " McGuffinTriggers are currently supported.  Have a programmer increase MAX_MCGUFFIN_TRIGGERS!");

	Log( self$ " gbxMcVC::PostNetBeginPlay() iNumMcGuffins: " $iNumMcGuffins$ " triggers found: " $count, 'MP');
}

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();

	log( "gbxMcVC::PostBeginPlay()", 'MP' );

	if (Role == ROLE_Authority)
	{
		bAnnounceMcGuffinDrop = true;
		victorTeam = TEAM_None;

		iNumMcGuffins = GetMcGuffinCount();

		// Save the McGuffin icon so we can draw it later
		McGuffinIcon = McGuffinClass.default.HUDIcon;

		McGuffinOwners[ETeamIdentifier.TEAM_None] = iNumMcGuffins;
		McGuffinOwners[ETeamIdentifier.TEAM_US] = 0;
		McGuffinOwners[ETeamIdentifier.TEAM_German] = 0;

		Log(self $ " gbxMcGuffinVictoryCondition::PostBeginPlay(), Orphaned = " $ McGuffinOwners[ETeamIdentifier.TEAM_None] $ " US = " $ McGuffinOwners[ETeamIdentifier.TEAM_US] $ " German = " $ McGuffinOwners[ETeamIdentifier.TEAM_German], 'MP');
	}
}

static simulated function int CountMcGuffinsInInventory(Pawn p, Name TagToMatch)
{
	local Inventory Inv;
	local int count;

	if (p == None)
		return 0;
  	                 
	for ( Inv=p.Inventory; Inv!=None; Inv=Inv.Inventory )
	{
        // PSV: 7/15/2004 Comment out tag comparision since tag isn't replicated and we're removing this feature.
		if (gbxMcGuffin(Inv) != None/* && Inv.Tag == TagToMatch*/)
		{
			count++;
		}
	}

	return count;
}

function GetMcGuffinLocations(Name loctag)
{
	local gbxMcGuffinLocation loc;
	
	McGuffinLocations.Length = 0;

	foreach DynamicActors(class'gbxMcGuffinLocation', loc, loctag)
	{
		if (loc.IsValid())
		{
			Log(self $ " gbxMcGuffinVictoryCondition::GetMcGuffinLocations() adding to list loc =  " $ loc, 'MP');

			McGuffinLocations.Insert(McGuffinLocations.Length, 1);
			McGuffinLocations[ McGuffinLocations.Length-1 ] = loc;
		}
		else
		{
			loc.MarkAsUnused();
			Log(self $ " gbxMcGuffinVictoryCondition::GetMcGuffinLocations() skipped invalid loc = " $ loc, 'MP');
		}
	}

	Log(self $ " gbxMcGuffinVictoryCondition::GetMcGuffinLocations() finished, array now has " $ McGuffinLocations.Length $ " elements", 'MP');
}

// find the next McGuffin location randomly
function gbxMcGuffinLocation GetNextMcGuffinLocation()
{
	local int index;
	local gbxMcGuffinLocation loc;

	index = Rand(McGuffinLocations.Length);
	
	Log(self $ " gbxMcGuffinVictoryCondition::GetNextMcGuffinLocation() chose index = " $ index $ " when locs.Length = " $ McGuffinLocations.Length, 'MP');

	loc = McGuffinLocations[index];
	McGuffinLocations.Remove(index, 1);
	
	Log(self $ " gbxMcGuffinVictoryCondition::GetNextMcGuffinLocation() locs.Length is now " $ McGuffinLocations.Length $ ", returning loc = " $ loc, 'MP');

	return loc;
}

function int GetMcGuffinCount()
{
	local int count;
	local int playercount;
	local WargameMultiplayer mpgi;

	log( self$ " GMCGVC::GetMcGuffinCount() Level.Game: " $Level.Game, 'MP' );

	mpgi = WargameMultiplayer(Level.Game);

	log( self$ " GMCGVC::GetMcGuffinCount() mpgi: "$mpgi, 'MP' );

	if (mpgi != None)
	{
		playercount = mpgi.GetNumberOfActualPlayers();

		log( self$ " GMCGVC::GetMcGuffinCount() playercount: " $playercount, 'MP' );

		if ( Level.Game.IsA('WargameSkirmish') )
		{
			if ( playercount > 1 )
			{
				count = McGuffinCount2P;
				log( self$ " GMCGVC::GetMcGuffinCount() count: "$count, 'MP' );
  	        }
  	        else
  	        {
  	            count = McGuffinCount1P;
                log( self$ " GMCGVC::GetMcGuffinCount() count: "$count, 'MP' );
			}
		}
		else if ( Level.Game.IsA('WargameMultiplayer') )
		{
			if (playercount == 2)
			{
				count = McGuffinCount2P;
			}
			else if (playercount == 3)
			{
				if (mpgi.IsPlayerUnderdog(TEAM_US))
				{
					count = McGuffinCount3PUSUnderdog;
				}
				else
				{
					count = McGuffinCount3PGermanUnderdog;
				}
			}
			else
			{
				count = McGuffinCount4P;
			}
		}
	}
	else
	{
		count = 0;
	}

	return count;
}

// This distributes the McGuffins randomly to the McGuffin locations.
function PlaceMcGuffinsInWorld()
{
	local gbxMcGuffinLocation loc;
	local int i;
	local int count;

	log( self$ " gbxMCGVC::PlaceMcGuffinsInWorld() McGuffinLocationTag: " $McGuffinLocationTag$ " iNumMcGuffins: " $iNumMcGuffins, 'MP' );

	GetMcGuffinLocations(McGuffinLocationTag);

	loc = None;
	count = iNumMcGuffins; 

	for (i = 0; i < count; i++)
	{
		loc = GetNextMcGuffinLocation();

		if (loc != None)
		{
			SpawnMcGuffinAtLocation(loc);
		}
		else
		{
			Log(self $ " gbxMcGuffinVictoryCondition::PutMcGuffinsInWorld() could not find a valid location for McGuffin " $ i $ " - McGuffin not placed", 'MP');
		}
	}
}

function gbxMcGuffinPickup SpawnMcGuffinAtLocation(gbxMcGuffinLocation loc)
{
	local class<Pickup> pickupClass;
	local gbxMcGuffinPickup pickup;

	pickupClass = McGuffinClass.default.PickupClass;

	pickup = gbxMcGuffinPickup(spawn(pickupClass,,McGuffinTag,loc.Location,));

	log(self $ " gbxMcGuffinVictoryCondition::SpawnMcGuffinAtLocation() spawned " $ pickup $ " at location " $ loc, 'MP');

	pickup.Beacon = loc.Beacon;
	loc.McGuffinSpawned(pickup);

	if (Level.Game.IsA('WargameSkirmish'))
	{
		pickup.bHidden = true;
	}

	return pickup;
}

function bool AllowPawnToPickupMcGuffin(gbxPawn gbxp)
{
	local bool result;
	local int count;

	if (gbxp.IsHumanControlled())
	{
		// Enforce the team rule
		if (gbxp.PawnTeam == TEAM_US && AllowUSPickup)
		{
			result = true;
		}
		else if (gbxp.PawnTeam == TEAM_German && AllowGermanPickup)
		{
			result = true;
		}
		else
		{
			result = false;

			// Notify the player he can't pick it up because he is on the wrong team
			// Removed because we decided this message is not useful. 2004-09-28 JWS
			//PlayerController(gbxp.Controller).ReceiveLocalizedMessage(class'gbxMcGuffinObjectMessage', 5, gbxp.Controller.PlayerReplicationInfo, None, McGuffinClass);
		}

		if (result)
		{
			// Enforce the maximum McGuffins rule
			count = CountMcGuffinsInInventory(gbxp, McGuffinTag);
			assert(count <= MaximumMcGuffinsPerPlayer);

			if (count < MaximumMcGuffinsPerPlayer)
			{
				result = true;
			}
			else
			{
				result = false;

				// Notify the player he can't pick it up because he has too many
				PlayerController(gbxp.Controller).ReceiveLocalizedMessage(class'gbxMcGuffinObjectMessage', 6, gbxp.Controller.PlayerReplicationInfo, None, McGuffinClass);
			}
		}
	}
	else
	{
		result = false;
	}

	return result;
}

function McGuffinFound(Pawn p)
{
	local int count;

	Log(self $ " gbxMcGuffinVictoryCondition::McGuffinFound() by " $ p, 'MP');

	McGuffinsFound++;
	count = iNumMcGuffins; 

	assert(McGuffinsFound <= count);

	if (McGuffinsFound == count)
	{
		AllMcGuffinsFound(p);
	}
	else
	{	
		// Announce that a McGuffin was found
		PlayerController(p.Controller).ReceiveLocalizedMessage(class'gbxMcGuffinObjectMessage', 0, p.Controller.PlayerReplicationInfo, None, McGuffinClass);
	}
}

function AllMcGuffinsFound(Pawn LastFinder)
{
	local gbxMcGuffinLocation loc;

	Log(self $ " gbxMcGuffinVictoryCondition::McGuffinFound() all McGuffins found, notifying locations", 'MP');

	foreach DynamicActors(class'gbxMcGuffinLocation', loc, McGuffinLocationTag)
	{
		loc.AllMcGuffinsFound();
	}

	// Tell everyone that all McGuffins have been found
	BroadcastLocalizedMessage(class'gbxMcGuffinObjectMessage', 4, LastFinder.Controller.PlayerReplicationInfo, None, McGuffinClass);
}

function McGuffinPickedUp(Pawn p)
{
	assert(McGuffinOwners[ETeamIdentifier.TEAM_None] >= 0);
	McGuffinOwners[ETeamIdentifier.TEAM_None]--;
	assert(McGuffinOwners[ETeamIdentifier.TEAM_None] >= 0);

	assert(McGuffinOwners[p.PawnTeam] >= 0);
	McGuffinOwners[p.PawnTeam]++;
	assert(McGuffinOwners[p.PawnTeam] >= 0);

	Log(self $ " gbxMcGuffinVictoryCondition::McGuffinPickedUp() by " $ p $ ", Orphaned = " $ McGuffinOwners[ETeamIdentifier.TEAM_None] $ " US = " $ McGuffinOwners[ETeamIdentifier.TEAM_US] $ " German = " $ McGuffinOwners[ETeamIdentifier.TEAM_German], 'MP');

	// Announce the pickup
	BroadcastLocalizedMessage(class'gbxMcGuffinObjectMessage', 2, p.Controller.PlayerReplicationInfo, None, McGuffinClass);

	// TODO: Battle Dialog
	EmitBattleDialogToUnits(p, '', '', McGuffinClass.default.EnemyHasGroupName);

	if (McGuffinOwners[ETeamIdentifier.TEAM_None] == 0)
	{
		// GBX:naj - TESTnaj
		//StopMcGuffinOnGroundTimer();
	}

	bAnnounceMcGuffinDrop=true;
}

function McGuffinDropped(Pawn p)
{
	assert(McGuffinOwners[ETeamIdentifier.TEAM_None] >= 0);
	McGuffinOwners[ETeamIdentifier.TEAM_None]++;
	assert(McGuffinOwners[ETeamIdentifier.TEAM_None] >= 0);

	assert(McGuffinOwners[p.PawnTeam] >= 0);
	McGuffinOwners[p.PawnTeam]--;
	assert(McGuffinOwners[p.PawnTeam] >= 0);

	Log(self $ " gbxMcGuffinVictoryCondition::McGuffinDropped() by " $ p $ ", Orphaned = " $ McGuffinOwners[ETeamIdentifier.TEAM_None] $ " US = " $ McGuffinOwners[ETeamIdentifier.TEAM_US] $ " German = " $ McGuffinOwners[ETeamIdentifier.TEAM_German], 'MP');

	// Only announce this if there are bomb locations that haven't been planted on yet
	if ( bAnnounceMcGuffinDrop )
	{
		// Announce the drop
		BroadcastLocalizedMessage(class'gbxMcGuffinObjectMessage', 1, p.Controller.PlayerReplicationInfo, None, McGuffinClass);

		// TODO: Battle Dialog
		EmitBattleDialogToUnits(p, McGuffinClass.default.DroppedGroupName, McGuffinClass.default.DroppedGroupName, McGuffinClass.default.EnemyDroppedGroupName);
		bAnnounceMcGuffinDrop=false;
	}
	else
	{
		//Log(self $ " gbxMcGuffinVictoryCondition::McGuffinDropped() NOT ANNOUNCING MCGUFFIN DROP SINCE THEY HAVE ALL BEEN PLANTED!", 'MP');
	}

	// GBX:naj - TESTnaj
	//StartMcGuffinOnGroundTimer();
}

/* GBX:naj - TESTnaj
function StartMcGuffinOnGroundTimer()
{
	SetTimer(BattleDialogOnGroundDelay, true);
}
*/

/* GBX:naj - TESTnaj
function StopMcGuffinOnGroundTimer()
{
	SetTimer(0.0, false);
}
*/

/* GBX:naj - TESTnaj
event Timer()
{
	if (bDoMcGuffinOnGroundDialogue)
	{
		if (AllowUsPickup)
		{
			// TODO: Battle Dialog
			EmitBattleDialogToTeamUnits(TEAM_US, McGuffinClass.default.OnGroundGroupName);
		}

		if (AllowGermanPickup)
		{
			// TODO: Battle Dialog
			EmitBattleDialogToTeamUnits(TEAM_German, McGuffinClass.default.OnGroundGroupName);
		}
	}
}
*/

function EndGame(ETeamIdentifier WinningTeam, int reason)
{
	// TODO: Battle Dialog
	EmitBattleDialogToTeamUnits(WinningTeam, McGuffinClass.default.VictoryGroupName);

	Super.EndGame(WinningTeam, reason);
}

// this only runs the first time to spawn the McGuffins the first time gameon happens
// We also use this to start the "hey pickup the mcguffin" battle dialog timer
function SetGameOn(bool gameOn)
{
	Super.SetGameOn(gameOn);

	log( "gbxMCGVC::SetGameOn("$gameOn$")", 'MP' );
	
	if (gameOn)
	{
		PlaceMcGuffinsInWorld();

		// GBX:naj - TESTnaj
		//bDoMcGuffinOnGroundDialogue = true;
		// GBX:naj - TESTnaj
		//StartMcGuffinOnGroundTimer();

		GotoState('McGuffinsSpawned');
	}
}

state McGuffinsSpawned
{
	// GBX:naj - TESTnaj
	function BeginState()
	{
		GotoState( 'McGuffinOnGround' );
	}
	// GBX:naj - TESTnaj

	function SetGameOn(bool gameOn)
	{
		if (!gameOn)
		{
			SetTimer(0.0, false);
			// GBX:naj - TESTnaj
			//StopMcGuffinOnGroundTimer();
		}

		Super.SetGameOn(gameOn);
	}

}

state McGuffinOnGround extends McGuffinsSpawned
{
	function BeginState()
	{
		SetTimer( BattleDialogOnGroundDelay, true );
	}

	function EndState()
	{
		SetTimer( 0.0f, false );
	}

	function McGuffinPickedUp(Pawn P) 
	{
		Global.McGuffinPickedUp( P );
		GotoState( 'McGuffinInHand' );
	}

	function Timer()
	{
		if (AllowUsPickup)
		{
			// TODO: Battle Dialog
			EmitBattleDialogToTeamUnits(TEAM_US, McGuffinClass.default.OnGroundGroupName);
		}

		if (AllowGermanPickup)
		{
			// TODO: Battle Dialog
			EmitBattleDialogToTeamUnits(TEAM_German, McGuffinClass.default.OnGroundGroupName);
		}
	}
}

state McGuffinInHand extends McGuffinsSpawned
{
	function BeginState()
	{
		// Set a timer here if you want lines to play regularly in this state.
		//SetTimer( X, true );
	}

	function McGuffinDropped(Pawn p) 
	{
		Global.McGuffinDropped( P );

		if ( McGuffinOwners[ P.PawnTeam ] == 0 )
		{
			GotoState( 'McGuffinOnGround' );
		}
	}

	function Timer()
	{
		// TODO: Play reminder lines for the team that doesn't have the McG?
	}
}

function Trigger(Actor Other, Pawn EventInstigator)
{
	if (victorTeam == TEAM_None)
	{
		victorTeam = EventInstigator.PawnTeam;
	}
}

function bool HasATeamWon(out ETeamIdentifier WinningTeam, out int reason)
{
	local bool result;

	if (victorTeam != TEAM_None)
	{
		WinningTeam = victorTeam;
		reason = GetVictoryReason();
		result = true;

		Log(self $ " gbxMcGuffinVictoryCondition::HasATeamWon() noticed that " $ victorTeam $ " won", 'MP');
	}
	else
	{
		result = Super.HasATeamWon(WinningTeam, reason);
	}

	return result;
}

simulated function DrawCustom(canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass);

// Draw McGuffin status for each McGuffin starting from just above the compass
// and moving up with each McGuffin
simulated function DrawGBXHud(canvas Canvas, gbxHud Hud, FontInfo Fonts, int nPass)
{
	local int i, j, iMcGuffin, iNumTriggersActive;//, iNumTriggersToDraw;
	local Vector vLocation;
	local float fGap;
	local PlayerController P;
	//Log( " gbxMcGuffinVictoryCondition::DrawGBXHud()", 'MP' );
	
	P = Canvas.Viewport.Actor;
	
	fGap = 5;

	iMcGuffin = 0;
	iNumTriggersActive = 0;

	Canvas.Font = Hud.WargameFont2;

	vLocation.Z = 0;

	if ( nPass == 0 )
	{
		if ( (P.GameReplicationInfo != None) && (P.GameReplicationInfo.GameType != GT_SKIRMISH) )
		{
		// Draw McGuffin data
		if ( ArrayCount(McGuffinOwners) > 0 )
		{
			// Draw McGuffin background grime
			if ( !Hud.bIsSplitScreen )
			{
				vLocation.X = McGuffinBackgroundX;
				vLocation.Y = McGuffinBackgroundY;
			}
			else
			{
				vLocation.X = McGuffinBackgroundSplitscreenX;
				vLocation.Y = McGuffinBackgroundSplitscreenY;
			}
			GrimeIcon.ScaleX = default.GrimeIcon.ScaleX;
			if ( !Hud.bIsSplitScreen )
				GrimeIcon.ScaleY = ((float(iNumMcGuffins)*float(McGuffinIcon.VL)*McGuffinIcon.ScaleY*Hud.flMinScaleY)+
									(fGap*(float(iNumMcGuffins+1))*Hud.ScaleY)) / (float(default.GrimeIcon.VL)*Hud.flMinScaleY);
			else
				GrimeIcon.ScaleY = ((float(iNumMcGuffins)*float(McGuffinIcon.VL)*McGuffinIcon.ScaleY*Hud.flSplitScreenScale)+
								(fGap*(float(iNumMcGuffins+1))*Hud.flSplitScreenScale)) / (float(default.GrimeIcon.VL)*Hud.flSplitScreenScale);
			DrawIconTile( GrimeIcon, vLocation, Canvas, Hud );
		}
		
		vLocation.X = 0;
		if ( !Hud.bIsSplitscreen )
			vLocation.Y = McGuffinBackgroundY + fGap;
		
		for ( i=0; i<ArrayCount(McGuffinOwners); i++ )
		{
			for ( j=0; j<McGuffinOwners[i]; j++ )
			{
				// Draw McGuffin Icon
				if ( !Hud.bIsSplitscreen )
					vLocation.X = FirstMcGuffinX;
				else
				{
					vLocation.X = McGuffinBackgroundSplitscreenX+3;
					vLocation.Y = McGuffinBackgroundSplitscreenY + fGap + ((fGap/2) * float(iMcGuffin)) + 
									((float(McGuffinIcon.VL)*McGuffinIcon.ScaleY) * float(iMcGuffin));
				}
				//Log( self$ " Drawing McGuffin owner for team # " $i$ " McGuffin # " $j, 'PSV');
				DrawIconTile( McGuffinIcon, vLocation, Canvas, Hud );
				
				// Draw McGuffin Owner...if there is one
				if ( i == 1 )
				{
					BackGroundIcon.DrawColor = BackgroundUSColor;
					BackGroundIcon.DrawColor.A = 175;

					if ( !Hud.bIsSplitscreen )
					{
						vLocation.X += TeamIconOffsetX;
						vLocation.Y += TeamIconOffsetY;
					}
					else
					{
						vLocation.X += TeamIconOffsetSplitScreenX;
						vLocation.Y += TeamIconOffsetSplitScreenY;
					}
					DrawIconComposite( USIcon, BackgroundIcon, vLocation , Canvas, Hud );
				}
				else if ( i == 2 )
				{
					BackGroundIcon.DrawColor = BackgroundGermanColor;
					BackGroundIcon.DrawColor.A = 175;

					vLocation.X += TeamIconOffsetX;
					vLocation.Y += TeamIconOffsetY;
					DrawIconComposite( GermanIcon, BackgroundIcon, vLocation , Canvas, Hud );
				}
				
				++iMcGuffin;

				if ( !Hud.bIsSplitScreen )
					vLocation.Y = McGuffinBackgroundY + fGap + (fGap * float(iMcGuffin)) + ((float(McGuffinIcon.VL)*McGuffinIcon.ScaleY) * float(iMcGuffin));
			}
		}

		// Draw objective data

		// Quickly figure out how many triggers are active so the grime can draw before everything else
			/*for ( i = 0; i < MAX_MCGUFFIN_TRIGGERS; i++ )
		{
			if ( McGuffinTriggers[i] != None )
			{ 
				if ( McGuffinTriggers[i].bActive )
				iNumTriggersActive++;

                if ( McGuffinTriggers[i].bActive && !McGuffinTriggers[i].bHideObjectiveIcon )
					iNumTriggersToDraw++;
		}
		}

                if ( P.GameReplicationInfo.GameType == GT_SKIRMISH )
		{
            // Skirmish guys only want one objective to draw at once *shrug*    
			iNumTriggersActive = min( 1, iNumTriggersToDraw );
			}*/

		//Log( " gbxMcGuffinVictoryCondition::DrawGBXHud() iNumTriggersToDraw: "$iNumTriggersToDraw, 'MP' );

		// Draw background grime for objectives
		if ( !Hud.bIsSplitscreen )
		{
			//Log( " gbxMcGuffinVictoryCondition::DrawGBXHud() Drawing background grime for objectives.", 'MP' );
			
			vLocation.X = FirstObjectiveX;
			vLocation.Y = FirstObjectiveY;
			GrimeIcon.ScaleX = ((float(iNumTriggersActive)*34.0*Hud.flMinScaleX)+
									(fGap*(float(iNumTriggersActive+1))*Hud.flMinScaleX)) / (float(default.GrimeIcon.UL)*Hud.flMinScaleX);
			GrimeIcon.ScaleY = ((34.0*Hud.flMinScaleY)+ (3*2*Hud.flMinScaleY)) / (float(default.GrimeIcon.VL)*Hud.flMinScaleY);
		}
		else
		{
			vLocation.X = FirstObjectiveSplitscreenX;
			vLocation.Y = FirstObjectiveSplitscreenY;
			GrimeIcon.ScaleX = ((float(iNumTriggersActive)*34.0*Hud.flSplitScreenScale)+
									(fGap*(float(iNumTriggersActive+1))*Hud.flSplitScreenScale)) / (float(default.GrimeIcon.UL)*Hud.flSplitScreenScale);
			GrimeIcon.ScaleY = ((34.0*Hud.flSplitScreenScale)+ (3*2*Hud.flSplitScreenScale)) / (float(default.GrimeIcon.VL)*Hud.flSplitScreenScale);
		}

			DrawIconTile( GrimeIcon, vLocation, Canvas, Hud );
		}
	
		DrawCustom( Canvas, Hud, Fonts, nPass );

		if ( (P.GameReplicationInfo != None) && (P.GameReplicationInfo.GameType != GT_SKIRMISH) )
		{
		for ( i = 0; i < MAX_MCGUFFIN_TRIGGERS; i++ )
		{
			if ( McGuffinTriggers[i] != None && McGuffinTriggers[i].bActive )
			{
					//Log( " gbxMcGuffinVictoryCondition::DrawGBXHud() McGuffinTriggers[i].bHideObjectiveIcon: "$McGuffinTriggers[i].bHideObjectiveIcon, 'MP' );
					
				// Draw objective icon
				if ( !Hud.bIsSplitscreen )
				{
					vLocation.X = FirstObjectiveX + fGap + (fGap * iNumTriggersActive) + (34.0 * iNumTriggersActive);
					vLocation.Y = FirstObjectiveY + ObjectiveOffsetY;
				}
				else
				{
					vLocation.X = FirstObjectiveSplitscreenX + fGap + ((fGap/2) * iNumTriggersActive) + (34.0 * iNumTriggersActive);
					vLocation.Y = FirstObjectiveSplitscreenY + ObjectiveOffsetY;
				}
	
				if ( !McGuffinTriggers[i].bHideObjectiveIcon )
				{
					if ( Hud.PlayerOwner.PlayerReplicationInfo.Team.TeamIndex == McGuffinTriggers[i].DefendingTeam || McGuffinTriggers[i].bSameHUDIcon )
					{
						DrawIconTile( McGuffinTriggers[i].DefendingIcon, vLocation, Canvas, Hud );
					}
					else
					{
						DrawIconTile( McGuffinTriggers[i].AttackingIcon, vLocation, Canvas, Hud );
					}
				}

				// Draw beacon info circle background
				vLocation.X += 20;
				vLocation.Y += 20;

				if (!McGuffinTriggers[i].Beacon.bDrawReservoirTip)
				{
					BackgroundIcon.DrawColor = McGuffinTriggers[i].Beacon.GetMarkerColorForPlayer(Hud.PlayerOwner);
					DrawIconTile( BackgroundIcon, vLocation, Canvas, Hud );
				}
				else
				{
					BackgroundIconPrime.DrawColor = McGuffinTriggers[i].Beacon.GetMarkerColorForPlayer(Hud.PlayerOwner);
					DrawIconTile( BackgroundIconPrime, vLocation, Canvas, Hud );
				}

				iNumTriggersActive++;
			}
		}

		// Draw McGuffin in player's inventory if they are carrying one
		if ( CountMcGuffinsInInventory(Hud.PlayerOwner.Pawn, McGuffinTag) > 0 )
		{
			// Draw ring
			if ( !Hud.bIsSplitScreen )
			{
				vLocation.X = (Canvas.SafeOffX + Canvas.SafeSizeX) - ((RingIcon.UL + 7) * Hud.flMinScaleX);
				vLocation.Y = (Canvas.SafeOffY + Canvas.SafeSizeY) - ((100 + RingIcon.VL + 7) * Hud.flMinScaleY);
			}
			else
			{
				vLocation.X = (Canvas.SafeOffX + Canvas.SafeSizeX) - ((RingIcon.UL + 7) * Hud.flSplitscreenScale);
				vLocation.Y = (Canvas.SafeOffY + Canvas.SafeSizeY) - ((100 + RingIcon.VL + 7) * Hud.flSplitscreenScale);
			}

			DrawIconTile( RingIcon, vLocation, Canvas, Hud, true );

			// Draw McGuffin icon
			if ( !Hud.bIsSplitScreen )
			{
				vLocation.X += (((RingIcon.UL - McGuffinIcon.UL) / 2) * Hud.flMinScaleX);
				vLocation.Y += (((RingIcon.VL - McGuffinIcon.VL) / 2) * Hud.flMinScaleY);
			}
			else
			{
				vLocation.X += (((RingIcon.UL - McGuffinIcon.UL) / 2) * Hud.flSplitscreenScale);
				vLocation.Y += (((RingIcon.VL - McGuffinIcon.VL) / 2) * Hud.flSplitscreenScale);
			}
			DrawIconTile( McGuffinIcon, vLocation, Canvas, Hud, true );
		}
	}
}
}

simulated function DrawIconTile( Canvas.CanvasIcon Icon, Vector vLocation, Canvas aCanvas, Hud aHud, optional bool bAbsCoord )
{
	aCanvas.SetDrawColor( Icon.DrawColor.R, Icon.DrawColor.G, Icon.DrawColor.B, Icon.DrawColor.A );

	//Log( self$ " aHud.ScaleX: " $aHud.ScaleX$ " aHud.ScaleY: " $aHud.ScaleY, 'PSV');

	if (bAbsCoord)
	{
		aCanvas.SetPos( vLocation.X, vLocation.Y );
	}
	else
	{
		if ( !aHud.bIsSplitScreen )
			aCanvas.SetPos( (aCanvas.SafeOffX + (vLocation.X * aHud.flMinScaleX)), (aCanvas.SafeOffY + (vLocation.Y * aHud.flMinScaleY)) );
		else
			aCanvas.SetPos( (aCanvas.SafeOffX + (vLocation.X * aHud.flSplitscreenScale)), (aCanvas.SafeOffY + (vLocation.Y * aHud.flSplitscreenScale)) );
	}

	if ( !aHud.bIsSplitScreen )
	{
		aCanvas.DrawTile( Icon.Icon, (Icon.UL * Icon.ScaleX * aHud.flMinScaleX), (Icon.VL * Icon.ScaleY * aHud.flMinScaleY), 
							Icon.U, Icon.V, Icon.UL, Icon.VL );
	}
	else
	{
		aCanvas.DrawTile( Icon.Icon, (Icon.UL * Icon.ScaleX * aHud.flSplitScreenScale), (Icon.VL * Icon.ScaleY * aHud.flSplitScreenScale), 
							Icon.U, Icon.V, Icon.UL, Icon.VL );
	}
}

simulated function DrawIconComposite( Canvas.CanvasIcon FrontIcon, Canvas.CanvasIcon BackIcon, Vector vLocation, Canvas aCanvas, Hud aHud )
{
	if ( !aHud.bIsSplitScreen )
	{
		aCanvas.DrawCanvasIconComposite( (aCanvas.SafeOffX + (vLocation.X * aHud.flMinScaleX)), (aCanvas.SafeOffY + (vLocation.Y * aHud.flMinScaleY)), aHud.flMinScaleX, aHud.flMinScaleY, FrontIcon, BackIcon );	
	}
	else
	{
		aCanvas.DrawCanvasIconComposite( (aCanvas.SafeOffX + (vLocation.X * aHud.flSplitScreenScale)), (aCanvas.SafeOffY + (vLocation.Y * aHud.flSplitScreenScale)), aHud.flSplitscreenScale, aHud.flSplitscreenScale, FrontIcon, BackIcon );
	}
}

defaultproperties
{
	McGuffinCount1P = 1
	McGuffinCount2P = 1
	McGuffinCount3PUSUnderdog = 1
	McGuffinCount3PGermanUnderdog = 1
	McGuffinCount4P = 1
	MaximumMcGuffinsPerPlayer = 1
	AllowUSPickup = false
	AllowGermanPickup = false
	McGuffinClass = class'gbxMP.gbxMcGuffin'
	McGuffinTag = McGuffin
	McGuffinLocationTag = gbxMcGuffinLocation
	Tag = McGuffinVC
    
	VisibleToEnemyDropped = true
	VisibleToEnemyHeld = true
	EmptyLocationVisibleUS = true
	EmptyLocationVisibleGerman = true
	UnfoundVisibleUS = true
	UnfoundVisibleGerman = true
	McGuffinTypeIcon = McGuffin_Book;
	BattleDialogOnGroundDelay = 30.0f;

	IconSpacing = 5
	IconSpacingY = 2
	FirstMcGuffinX = 8
	FirstMcGuffinY = 68
	McGuffinBackgroundX = 5
	McGuffinBackgroundY = 65
	McGuffinBackgroundSplitscreenX = 5
	McGuffinBackgroundSplitscreenY = 65
	FirstMcGuffinYSplitScreen = 68
	TeamIconOffsetX = 24
	TeamIconOffsetY = 24
	TeamIconOffsetSplitScreenX = 24
	TeamIconOffsetSplitScreenY = 24

	ObjectiveIconSpacing = 3
	ObjectiveOffsetY = 3
	FirstObjectiveX = 68
	FirstObjectiveY = 8
	FirstObjectiveSplitScreenX = 58
	FirstObjectiveSplitScreenY = 8

	GrimeIcon=(Icon=Texture't_interface_mb.hud.interface_comp',U=412,V=205,UL=65,VL=31,DrawColor=(R=26,G=20,B=14,A=96),ScaleX=0.61,ScaleY=1.29,PivotU=1.0,PivotV=1.0)
	RingIcon=(Icon=Texture't_interface_mb.hud.interface_comp',U=94,V=129,UL=48,VL=48,DrawColor=(R=26,G=20,B=14,A=196),ScaleX=1.0,ScaleY=1.0,PivotU=1.0,PivotV=1.0)
	USIcon=(Icon=Texture't_interface_mb.hud.interface_comp',U=276,V=99,UL=29,VL=29,DrawColor=(R=255,G=255,B=255,A=175),ScaleX=0.45,ScaleY=0.45,PivotU=0.5,PivotV=0.5)	
	GermanIcon=(Icon=Texture't_interface_mb.hud.interface_comp',U=305,V=99,UL=29,VL=29,DrawColor=(R=0,G=0,B=0,A=175),ScaleX=0.45,ScaleY=0.45,PivotU=0.5,PivotV=0.5)
	BackgroundIcon=(Icon=Texture't_interface_mb.hud.interface_comp',U=52,V=208,UL=21,VL=14,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)
	BackgroundIconPrime=(Icon=Texture't_interface_mb.hud.interface_comp',U=73,V=208,UL=21,VL=14,DrawColor=(R=255,G=255,B=255,A=255),ScaleX=0.8,ScaleY=0.8,PivotU=0.5,PivotV=0.5)
	BackgroundUSColor=(R=88,G=108,B=47,A=255)
	BackgroundGermanColor=(R=181,G=56,B=41,A=255)

	McGuffinRingU=94
	McGuffinRingV=129
	McGuffinRingWidth=48
	McGuffinRingHeight=48
	McGuffinRingScale=1.0
	McGuffinRingX=553
	McGuffinRingY=305
	McGuffinRingSplitscreenX=80
	McGuffinRingSplitscreenY=150

	VictoryReason=300
	MessageSectionName="McGuffinVictoryCondition"

	bAnnounceMcGuffinDrop=true
}