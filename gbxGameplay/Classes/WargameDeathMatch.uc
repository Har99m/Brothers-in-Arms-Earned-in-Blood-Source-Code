//=============================================================================
// WargameDeathMatch
//=============================================================================
class WargameDeathMatch extends WargameGameInfo
    config;



var	bool bAddSplitPending;
/*
function PostBeginPlay()
{
	local string szReturn;

	szReturn = ConsoleCommand( "addsplit INDEX=1" );
	log(self$".PostBeginPlay() - "$szReturn);
}
*/
function Timer()
{
	local string szReturn;

	Super.Timer();

	if (bAddSplitPending)
	{
		szReturn = ConsoleCommand( "addsplit INDEX=1" );
		log(self$".PostBeginPlay() - "$szReturn);
//		if (szReturn == "")
			bAddSplitPending = false;
	}
}

//
// Restart a player.
//
function RestartPlayer( Controller aPlayer )
{
	Super.RestartPlayer( aPlayer );

	if (gbxPlayerStart(aPlayer.Pawn.LastStartSpot) != None)
		gbxPlayerStart(aPlayer.Pawn.LastStartSpot).AddDefaultInventory( aPlayer.Pawn );
	else
	{
		log(self$".RestartPlayer( "$aPlayer$" ) - "$gbxPawn(aPlayer.Pawn));
		gbxPawn(aPlayer.Pawn).RequiredEquipment[0] = "gbxInventory.WeapUSM1_";
	}
}

defaultproperties
{
	bAddSplitPending=false
}
