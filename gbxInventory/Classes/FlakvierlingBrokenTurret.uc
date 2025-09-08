class FlakvierlingBrokenTurret extends Actor;

var Actor  MyBase;  

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_military_de.Weapon.flakvierling_dmg_gun", class'StaticMesh')));
}

function Tick(float	DeltaTime)
{
	local float dist;

	Super.Tick(DeltaTime);

	if (MyBase != None)
	{
		//NAC: We need to make sure that top half isn't separated from the bottom half of this broken gun.  If they are too far separated, set to PHYS_Falling
		dist = VSizeSquared(MyBase.Location - Self.Location);
		if (dist > 1.0) 
		{
			SetBase(MyBase);
			SetPhysics(PHYS_Falling);
		}
	}
}

function SetFlakBase(Actor NewBase)
{
	//we get signal
	MyBase = NewBase;  //all NewBase are belong to us!
}

defaultproperties
{
	Physics=PHYS_Falling
	bCollideActors=true
	bCollideWorld=true
	bBlockActors=true
	bBlockPlayers=true
	CollisionRadius=1
	CollisionHeight=1
	DrawType=DT_StaticMesh
//	StaticMesh=StaticMesh's_military_de.Weapon.flakvierling_dmg_gun'
	bHidden=false
}