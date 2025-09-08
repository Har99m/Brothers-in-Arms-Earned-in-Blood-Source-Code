class gbxImpactEmitter extends Emitter
	transient
	poolable( 0, 20 );



//---------------------------------------------------------
// PostBeginPlay
//---------------------------------------------------------
function PostBeginPlay()
{
	local int i;
	local Vector ImpactRotVect;

	ImpactRotVect = Vector( Rotation + Rot(16384,0,0) );

	// Rotate emitter pitch 90 degrees
	// Make sure sub-emitters will auto-destroy
	for( i = 0; i < Emitters.Length; i++ )
	{
		Emitters[i].RotationNormal = ImpactRotVect;
		Emitters[i].AutoDestroy = true;
		if (Level.NetMode != NM_StandAlone)
		{
			Emitters[i].UseCollision = false;
		}
	}
}

defaultproperties
{
	bNoDelete=false
	bStatic=false
	AutoDestroy=true
	bLightChanged=true

	RemoteRole=ROLE_None
}
