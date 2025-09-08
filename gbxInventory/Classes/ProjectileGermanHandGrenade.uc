//=============================================================================
// German Hand Grenade
//=============================================================================
class ProjectileGermanHandGrenade extends gbxGrenade;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_military_de.Weapon.stick_grenade", class'StaticMesh')));
}

defaultproperties
{
	Damage=300.000000

	ImpactSoundCueName="IMPACTS.STICKGRENADE_GROUND"

//	StaticMesh=StaticMesh's_military_de.Weapon.stick_grenade'
	AttachTagName=righthand_grenade_us

	HeavyTraumaRadius=384.0

	bBlowingUp=false
}
