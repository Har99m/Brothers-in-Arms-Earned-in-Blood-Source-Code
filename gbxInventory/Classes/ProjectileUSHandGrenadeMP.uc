//=============================================================================
// Multiplayer US Hand Grenade
//=============================================================================
class ProjectileUSHandGrenadeMP extends gbxGrenade;


simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_npc_weapon_us.us_grenade", class'StaticMesh')));
}

defaultproperties
{
	Damage=200.0f
	DamageRadius=800.0f

//	StaticMesh=StaticMesh's_npc_weapon_us.us_grenade'
	AttachTagName=righthand_grenade_us

	bBlowingUp=false
}
