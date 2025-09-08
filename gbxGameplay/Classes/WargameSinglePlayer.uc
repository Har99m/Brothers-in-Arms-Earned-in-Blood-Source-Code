//=============================================================================
// WargameSinglePlayer
//=============================================================================
class WargameSinglePlayer extends WargameGameInfo
    config;

function InitGameReplicationInfo()
{
	Super.InitGameReplicationInfo();
	
	GameReplicationInfo.GameType = GT_SINGLEPLAYER;
}

event InitGame( string Options, out string Error )
{
	log(self $ " WargameSinglePlayer::InitGame(): Options = " $ Options, 'MP');

	super.InitGame( Options, Error );

	// Set the MP fatigue style flag
	Level.m_bMPStyleFatigue = false;
	Level.m_bMPStyleWeapons = false;
	log(self $ " WargameSinglePlayer::InitGame(): Level.m_bMPStyleFatigue: "$Level.m_bMPStyleFatigue$ " Level.m_bMPStyleWeapons: " $Level.m_bMPStyleWeapons, 'MP');
}

function bool SlowMotionDeath()
{
	return true;
}

function bool ShouldRespawn(Pickup Other)
{
	// GBX:PAD: Single player wargame should not respawn weapons.
	return false;
}

function RestartGame()
{
//	Level.GetLocalPlayerController().ConsoleCommand("open "$GetURLMap());
//	if (gbxHUD(Level.GetLocalPlayerController().MyHUD) != None)
//	{
//		gbxHUD(Level.GetLocalPlayerController().MyHUD).m_eHudMode = HudModeDead;
//	}
}

function CheckScore(PlayerReplicationInfo Scorer)
{
}

//
// Restart a player.
//
function RestartPlayer( Controller aPlayer )
{
	aPlayer.PawnClass.default.Mesh = Mesh(DynamicLoadObject("K_character_us.us_para_body", class'Mesh'));

	Super.RestartPlayer( aPlayer );

	// GBX:PAD: It kinda sucks to have to do it this way, but the way the code is laid out now there's not a particularly
	// practical alternative.  Basically, if the player start spot is flagged to not have weapons, then strip the weapons
	// off the already created player pawn.
	if ((gbxPlayerStart(aPlayer.Pawn.LastStartSpot) != None) && gbxPlayerStart(aPlayer.Pawn.LastStartSpot).m_fStartWithNoWeapons)
	{
		Infantry(aPlayer.Pawn).bNoDefaultInventory = true;
		while ( aPlayer.Pawn.Inventory != None )
			aPlayer.Pawn.Inventory.Destroy();

		aPlayer.Pawn.Weapon = None;
	}
	
	if ((Level.NetMode == NM_StandAlone) && (gbxPlayerPawn(aPlayer.Pawn) != None))
	{
		gbxPlayerPawn(aPlayer.Pawn).ResetPlayerCharacter();
	}
	
	if (gbxPlayerStart(aPlayer.Pawn.LastStartSpot) != None)
		gbxPlayerStart(aPlayer.Pawn.LastStartSpot).AddDefaultInventory( aPlayer.Pawn );

	gbxPawn(aPlayer.Pawn).CreateTeamLogoShadow("t_interface_mb.shadow_us_star");
}

/* Rate whether player should choose this NavigationPoint as its start
*/
function float RatePlayerStart(NavigationPoint N, byte Team, Controller Player, int nCheckpointID)
{
    local PlayerStart P;

    P = PlayerStart(N);

    if ( (P == None) || !P.bEnabled || P.PhysicsVolume.bWaterVolume )
        return -10000000;

	if ( P.m_nCheckpointID == nCheckpointID )
		return 10000001;

	return Super.RatePlayerStart( N, Team, Player, nCheckpointID );
}

function bool CanUseCheckpoints( int nCheckpointID )
{
	if (nCheckpointID == -1)
	{
		return true;
	}
	else
	{
		return (!((Level.DifficultyLevel == DIFF_Authentic) && (nCheckpointID > 1)));
	}
}

function SaveCheckpointID( int nCheckpointID )
{
	Level.MissionManager.SaveCheckpointID( nCheckpointID );
}

function SaveCheckpointIDCustom( int nCheckpointID, string szCustomMapName )
{
	Level.MissionManager.SaveCheckpointID( nCheckpointID );
}

function ClearCachedValues()
{
	Level.MissionManager.ClearCachedValues();
}

function bool GetCachedValue( name szValueName, out int nValue )
{
	return Level.MissionManager.GetCachedValue( szValueName, nValue );
}

defaultproperties
{
    ScoreBoardType=""
    bRestartLevel=True
    bPauseable=True
	FriendlyFireScale=0.0
}

