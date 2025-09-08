//=============================================================================
// Abstract class for explosions that don't go off right away (for example,
// artillery shells that require a streak to come in from the sky before the
// actual explosion.
//
// Author: Neil Johnson, Jeramy Cooke, Gearbox Software.
//=============================================================================
class DelayedExplosion extends gbxGrenadeExplosion
	abstract
	notplaceable;



function float GetInitialDelay();

defaultproperties
{
	AutoDestroy=false
}
