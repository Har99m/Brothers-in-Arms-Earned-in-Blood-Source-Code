class BlockingVolumeTeamSpecificToggleable extends BlockingVolume;

function Trigger( Actor Other, Pawn EventInstigator )
{
	//Log( " BlockingVolumeTeamSpecificToggleable::Trigger() bCollideActors="$bCollideActors$" bBlockActors="$bBlockActors$" bBlockPlayers="$bBlockPlayers );
	
	// Toggle between blocking and not blocking.
	SetCollision( bCollideActors, !bBlockActors, !bBlockPlayers );
    //KSetBlockKarma( !bBlockKarma );
}

defaultproperties
{
	bStatic=false
	bWorldGeometry=false
	bBlockPlayers=false
	bBlockKarma=false
	bPathColliding=false
	bBlockActors=false

	bCollideActors=true

	bNoDelete=true
	
	bSkipActorPropertyReplication=false
	RemoteRole=ROLE_AutonomousProxy
}