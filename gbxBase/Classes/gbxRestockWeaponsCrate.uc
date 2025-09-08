class gbxRestockWeaponsCrate extends StaticMeshActor
	placeable;

var()	export	editinline	WeaponLoadoutInfo	Weapon;		// A list of weapons stored in this crate.
var()   int	MaxWeaponPickupsCreated;

var gbxRestockWeaponsCrateTrigger MyTrigger;

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	if (StaticMesh == None)
	{
		SetStaticMesh(StaticMesh(DynamicLoadObject("s_placeholder.scene_prop.ripe_stacked_crates", class'StaticMesh')));
		SetDrawType( DT_StaticMesh );
	}
}

function PostBeginPlay()
{
	// spawn the context use trigger
	MyTrigger = spawn( class'gbxRestockWeaponsCrateTrigger' );
	MyTrigger.SetCollisionSize( CollisionRadius, CollisionHeight );
	MyTrigger.m_eUseType = RestockWeapons;
	MyTrigger.Event = Tag;
	MyTrigger.SetBase(Self);
	MyTrigger.SetCollision( true, false, false );
	MyTrigger.theCrate = Self;
	//if( !bAllowPlayerMount )
	//	MyTrigger.bDisabled = true;
}

event bool UsedBy(Pawn User)
{
	if (!Super.UsedBy( User ))
	{
		if (gbxPawn(User) != None)
		{
			if (Weapon != None)
			{
				if (gbxPawn(User).RestockWeapons( Weapon, MaxWeaponPickupsCreated ))
				{
					return true;
				}
			}
			else
			{
				gbxPawn(User).RestockWeapons( None, MaxWeaponPickupsCreated );
			}
		}
	}
	return true;
}

defaultproperties
{
//	DrawType=DT_StaticMesh
//	StaticMesh=StaticMesh's_placeholder.scene_prop.ripe_stacked_crates'
	DrawType=DT_Sprite
	Texture=Texture'Engine.S_Weapon'
	MaxWeaponPickupsCreated=3

	CollisionRadius=125.0
	CollisionHeight=50.0
}
