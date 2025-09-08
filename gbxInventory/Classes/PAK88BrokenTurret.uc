class PAK88BrokenTurret extends Actor;

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_military_de.Weapon.88mm_dmg_top", class'StaticMesh')));
}

defaultproperties
{
	Physics=PHYS_None
	DrawType=DT_StaticMesh
//	StaticMesh=StaticMesh's_military_de.Weapon.flakvierling_dmg_gun'
	bHidden=false
}