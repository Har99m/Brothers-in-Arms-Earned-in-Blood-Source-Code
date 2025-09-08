class FriendlyListener extends Actor;



var AnimPawn NotifyPawn;


event TraceTouch( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
{
	if( NotifyPawn != None )
	{
		NotifyPawn.NotifyNearbyTrace( Other, TouchLocation, TouchNormal, End, Start, Extent, TraceFlags );
	}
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

	CollisionHeight=85.0
	CollisionRadius=29.0

	RemoteRole=ROLE_None
}
