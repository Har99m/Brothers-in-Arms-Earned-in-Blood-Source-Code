class gbxRestockUsableCrate extends StaticMeshActor
	placeable;

var()	export	editinline	UsableLoadoutInfo	Usable;		// A list of weapons stored in this crate.

simulated function PostNetBeginPlay()
{
	Super.PostNetBeginPlay();
	
	if (StaticMesh == None)
	{
		SetStaticMesh(StaticMesh(DynamicLoadObject("s_placeholder.scene_prop.ripe_stacked_crates", class'StaticMesh')));
		SetDrawType( DT_StaticMesh );
	}
}

event bool UsedBy(Pawn User)
{
	if (!Super.UsedBy( User ))
	{
		if (gbxPawn(User) != None)
		{
			if (Usable != None)
			{
				if (gbxPawn(User).RestockUsables( Usable ))
				{
					return true;
				}
			}
			else
			{
				gbxPawn(User).RestockUsables( None );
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
}
