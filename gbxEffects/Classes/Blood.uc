// Blood
//this effect is an animated smoke puff.  It also spawns a particle emitter
//
class Blood extends Emitter;

simulated function PostNetBeginPlay()
{
	if ( Level.NetMode != NM_DedicatedServer )
		SpawnEmitter();
}

simulated function SpawnEmitter()
{
	// TODO
//	local emitter e;
//	e = Spawn(class'BloodBurst');
//	e.StartVelocityRange = 120 * vector(Rotation);
}

defaultproperties
{
     RemoteRole=ROLE_SimulatedProxy
	 bNetTemporary=true
     LifeSpan=0.500000
}
