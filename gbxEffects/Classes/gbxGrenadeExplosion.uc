//=============================================================================
// Author: Stephen Palmer, Jeramy Cooke, Gearbox Software.
//=============================================================================
class gbxGrenadeExplosion extends Emitter
	transient;



simulated function PostBeginPlay()
{
	local int i;

	if ( Level.bDropDetail )
		LightRadius = 6;

	// Make sure sub-emitters will auto-destroy
	for( i = 0; i < Emitters.Length; i++ )
	{
		Emitters[i].AutoDestroy = true;
	}

	Super.PostBeginPlay();
}

defaultproperties
{
	AutoDestroy=true;
}
