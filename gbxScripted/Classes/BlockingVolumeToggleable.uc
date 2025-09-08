class BlockingVolumeToggleable extends BlockingVolume;

function Trigger( Actor Other, Pawn EventInstigator )
{
	//Log( " BlockingVolumeToggleable::Trigger() bCollideActors="$bCollideActors$" bBlockActors="$bBlockActors$" bBlockPlayers="$bBlockPlayers );

	// Toggle between blocking and not blocking.
	SetCollision( !bCollideActors, !bBlockActors, !bBlockPlayers );
    //KSetBlockKarma( !bBlockKarma );
}

defaultproperties
{
	bStatic=false
	bSkipActorPropertyReplication=false
	RemoteRole=ROLE_AutonomousProxy
}