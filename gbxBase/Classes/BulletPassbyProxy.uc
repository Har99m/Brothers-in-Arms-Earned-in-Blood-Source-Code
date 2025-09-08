class BulletPassbyProxy extends Actor
	notplaceable
	transient
	poolable(10,0);



defaultproperties
{
	bStatic=false
	bHidden=true
	bCollideActors=false

	Lifespan=2.0

	RemoteRole=ROLE_None
}
