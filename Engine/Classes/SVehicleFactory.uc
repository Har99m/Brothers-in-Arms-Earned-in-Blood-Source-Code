//=============================================================================
// SVehicle spawner location.
//=============================================================================

class SVehicleFactory extends Actor
	native
	placeable;

#exec TEXTURE IMPORT NAME=S_KVehFact	FILE=Textures\S_KVehFact.tga    MIPS=OFF COMPRESS=DXT1

var()	class<Vehicle>		VehicleClass;

var()	bool	bDontWaitForTrigger;
var()	int					MaxVehicleCount;
var		int					VehicleCount;

cpptext
{
	INT AddMyMarker(AActor *S);
}

function PreBeginPlay()
{
	local Vehicle CreatedVehicle;

/*jlb
	if (!Level.Game.bAllowVehicles && !bNoDelete)
	{
		Destroy();
		return;
	}
jlb*/

	Super.PreBeginPlay();

	if (bDontWaitForTrigger)
	{
		if ( VehicleClass != None )
		{
			CreatedVehicle = spawn(VehicleClass, , , Location, Rotation);
			if ( CreatedVehicle != None )
			{
				VehicleCount++;
				CreatedVehicle.ParentFactory = self;
			}
		}
	}
}

event VehicleDestroyed( Vehicle V )
{
	VehicleCount--;
}

event VehiclePossessed( Vehicle V );
event VehicleUnPossessed( Vehicle V );


event Trigger( Actor Other, Pawn EventInstigator )
{
	local Vehicle CreatedVehicle;

//jlb	if (!Level.Game.bAllowVehicles)
//jlb		return;

	if ( VehicleClass == None )
	{
		Log("SVehicleFactory:"@self@"has no VehicleClass");
		return;
	}

	if ( !EventInstigator.IsA('Pawn') )
		return;

	if ( VehicleCount >= MaxVehicleCount )
	{
		// Send a message saying 'too many vehicles already'
		return;
	}

	if ( VehicleClass != None )
	{
		CreatedVehicle = spawn(VehicleClass, , , Location, Rotation);
		if ( CreatedVehicle != None )
		{
			VehicleCount++;
			CreatedVehicle.ParentFactory = self;
		}
	}
}


defaultproperties
{
	MaxVehicleCount=1
	bHidden=true
	Texture=S_KVehFact
	RemoteRole=ROLE_None
	bNoDelete=True
	bDirectional=true
}
