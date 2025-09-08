class BulletListener extends Actor;



var AnimPawn NotifyPawn;


event TraceTouch( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
{
	if( NotifyPawn != None )
	{
		NotifyPawn.NotifyNearbyTrace( Other, TouchLocation, TouchNormal, End, Start, Extent, TraceFlags );
	}
}

function Destroyed()
{
	Instigator = None;  // prevent references to/in destroyed objects
	NotifyPawn = None;

    super.Destroyed();
}


defaultproperties
{
	bStatic=false
	bNoDelete=false
	bHidden=true

	DrawType=DT_None
	DrawScale=5.0

	bCollideActors=true
	bCollideWorld=false
	bBlockActors=false
	bBlockPlayers=false
	bBlockZeroExtentTraces=false
	bBlockNonZeroExtentTraces=false
	bBlockKarma=false
	bTraceListener=true

	CollisionHeight=600.0
	CollisionRadius=300.0

	RemoteRole=ROLE_None
}
