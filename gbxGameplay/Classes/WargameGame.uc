class WargameGame extends GameInfo;



var TeamInfo Teams[2];

function PreBeginPlay()
{
	Super.PreBeginPlay();
	Teams[0] = Spawn( class'gbxTeamAllies' );
	Teams[1] = Spawn( class'gbxTeamAxis' );
}

event InitGame( string Options, out string Error )
{
	Super.InitGame( Options, Error );

	// Create the Suppression Cache and attach it to the interface pointer.
	CSSCache = new( None ) class'SeeAndSuppressCache'; // GBX:naj - modified 3/11/04
	SeeAndSuppressCache(CSSCache).Initialize();
}

/* StartMatch()
Start the game - inform all actors that the match is starting, and spawn player pawns
*/
function StartMatch()
{
	local Controller P;
	local Actor A;

	if (GameStats!=None)
		GameStats.StartGame();

	// tell all actors the game is starting
	ForEach AllActors(class'Actor', A)
		A.MatchStarting();

	// start human players first
	for ( P = Level.ControllerList; P!=None; P=P.nextController )
		if ( P.IsA('PlayerController') && (P.Pawn == None) )
		{
            if ( bGameEnded )
                return; // telefrag ended the game with ridiculous frag limit
            else if ( PlayerController(P).CanRestartPlayer()  )
				RestartPlayer(P);
		}

	// start AI players
/*
	for ( P = Level.ControllerList; P!=None; P=P.nextController )
		if ( P.bIsPlayer && !P.IsA('PlayerController') )
        {
			if ( Level.NetMode == NM_Standalone )
			RestartPlayer(P);
        	else
				P.GotoState('Dead','MPStart');
		}
*/

	bWaitingToStartMatch = false;
	GameReplicationInfo.bMatchHasBegun = true;
}

//
// Restart a player.
//
function RestartPlayer( Controller aPlayer )
{
	//local float			cX, cY, cX2, cY2;

	Super.RestartPlayer( aPlayer );

	if ( (gbxPlayerStart(aPlayer.Pawn.LastStartSpot) != None) && (Infantry(aPlayer.Pawn).TriggerOnDeath == '') )
		Infantry(aPlayer.Pawn).TriggerOnDeath = gbxPlayerStart(aPlayer.Pawn.LastStartSpot).TriggerOnDeath;

	// GBX:PAD: It kinda sucks to have to do it this way, but the way the code is laid out now there's not a particularly
	// practical alternative.  Basically, if the player start spot is flagged to not have weapons, then strip the weapons
	// off the already created player pawn.
/*
	if ((gbxPlayerStart(aPlayer.Pawn.LastStartSpot) != None) && gbxPlayerStart(aPlayer.Pawn.LastStartSpot).m_fStartWithNoWeapons)
	{
		Infantry(aPlayer.Pawn).bNoDefaultInventory = true;
		while ( aPlayer.Pawn.Inventory != None )
			aPlayer.Pawn.Inventory.Destroy();

		aPlayer.Pawn.Weapon = None;
	}
*/
	// DANGER: Do not reference aPlayer.Pawn after this line, because it may be a WeaponTurret,
	// not an Infantry.
}

/* Called when pawn has a chance to pick Item up (i.e. when
   the pawn touches a weapon pickup). Should return true if
   he wants to pick it up, false if he does not want it.
*/
function bool PickupQuery( Pawn Other, Pickup item )
{
	local byte bAllowPickup;
	local int i;
	local bool fReturn;

	if ( (GameRulesModifiers != None) && GameRulesModifiers.OverridePickupQuery(Other, item, bAllowPickup) )
		return (bAllowPickup == 1);

	if (gbxWeaponPickup(item) != None)
		if (!gbxWeaponPickup(item).CheckIfPickupValid( Other ))
			return false;

	if ( Other.Inventory == None )
	{
		return true;
	}
	else if ( bWeaponStay && Weapon(Other.FindInventoryType(item.InventoryType) ) != none) // SJP: Don't allow a second pickup if you've already got the weapon and weapon stay is on
	{
		return false;
	}
	else
	{
		fReturn = Other.Inventory.HandlePickupQuery(Item);
		if (!fReturn && (gbxPawn(Other) != None))
		{
			for( i = 0; (i < 4) && !fReturn; i++ )
			{
				if (gbxPawn(Other).SecondaryInventory[i] != None)
					fReturn = gbxPawn(Other).SecondaryInventory[i].HandlePickupQuery(Item);
			}
		}

		return !fReturn;
	}
}

event AcceptInventory(pawn PlayerPawn, bool bAccept)
{
	if (!bAccept)
	{
		return;
	}
	
    while ( PlayerPawn.Inventory != None )
        PlayerPawn.Inventory.Destroy();

    PlayerPawn.Weapon = None;
    PlayerPawn.SelectedItem = None;
    AddDefaultInventory( PlayerPawn );
}

function AddDefaultInventory( pawn PlayerPawn )
{
    if ( gbxPawn(PlayerPawn) != None )
        gbxPawn(PlayerPawn).AddDefaultInventory();
    SetPlayerDefaults(PlayerPawn);
}

defaultproperties
{
	bDelayedStart=false		// TODO testing xbox
	GameName="Gearbox Game"
	PlayerControllerClassName="gbxGameplay.WargamePlayerController"
    HUDType="gbxHUD.WargameHUD"
	MutatorClass="Engine.Mutator"
}
