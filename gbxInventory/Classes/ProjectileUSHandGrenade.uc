//=============================================================================
// US Hand Grenade
//=============================================================================
class ProjectileUSHandGrenade extends gbxGrenade;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_npc_weapon_us.us_grenade", class'StaticMesh')));
}

defaultproperties
{
	Damage=400.000000

//	StaticMesh=StaticMesh's_npc_weapon_us.us_grenade'
	AttachTagName=righthand_grenade_us

	bBlowingUp=false
}
