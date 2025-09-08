// PSV: 7/19/2005	New intermediatory class for gbxBloodEffect class.  This was needed because we need to replicate
//					the hit direction vector to be used for blood decals and gbxBloodEffect can't be referenced from within Engine.

class BloodEffectEmitter extends Emitter;

var Class<Actor>    BloodDecalClass;

var float HitX;
var float HitY;
var float HitZ;

replication 
{
	reliable if (bNetInitial && Role==ROLE_Authority)
		HitX, HitY, HitZ;
}

defaultproperties
{
   	HitX = 0.0
	HitY = 0.0
	HitZ = 0.0
	
	bDeleteSimple=true
	AutoDestroy=True
	
    RemoteRole=ROLE_SimulatedProxy
	bNetTemporary=true
	bGameRelevant=true

	bNoDelete=false
	bCollideWorld=false
	bCollideWhenPlacing=false
}
