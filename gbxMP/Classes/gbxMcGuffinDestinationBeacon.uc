// GEARBOX 2004-06-15 JWS created
//
// usage: beacon that indicates where the player should take the McGuffin.
//		  Set the Team property in gbxBeacons section to TEAM_None if both teams use this as the objective. Otherwise,
//		  Set Team to TEAM_US for the US objective and TEAM_German for the German objective
class gbxMcGuffinDestinationBeacon extends gbxLocalizedWaypointBeacon
	placeable
	native;

// internal state
var byte DestNumber; // Should be 0 or 1...
var Color Dest0Color, Dest1Color;


native simulated function Color GetMarkerColorForPlayer( PlayerController PC );

cpptext
{
	virtual FColor GetMarkerColorForPlayer( APlayerController* PC );
}


replication
{
	reliable if (bNetInitial && Role == ROLE_Authority)
		DestNumber;
}

function BeginPlay()
{
	Super.BeginPlay();

	CreateMyInWorldIcon();
}

function Tick( float DeltaTime )
{
	// do nothing on Tick because we don't want the base class functionality of auto creating and destroying the icon
}

function AssignDestinationNumber(byte number)
{
	//assert(number == 0 || number == 1);

	DestNumber = number;

	if (DestNumber == 1)
	{
		bDrawReservoirTip = true;
	}
}

defaultproperties
{
	bDrawReservoirTip = false
	Dest0Color=(R=193,G=188,B=44,A=255)
	Dest1Color=(R=193,G=188,B=44,A=255)

	LocalizationSectionName = "McGuffinTriggerMessage1"
}
