//=============================================================================
// SVehicle spawner location.
//=============================================================================

class gbxSVehicleFactory extends Actor
	native
	placeable;

var()	class<gbxVehicle>		VehicleClass;

var()	bool	bDontWaitForTrigger;
var()	int		MaxVehicleCount;
var		int		VehicleCount;

cpptext
{
	INT AddMyMarker(AActor *S);
}

function PreBeginPlay()
{
	local gbxVehicle CreatedVehicle;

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
				CreatedVehicle.bNonHumanControl = false;

				VehicleCount++;
				CreatedVehicle.ParentFactory = self;
			}
		}
	}
}

event VehicleDestroyed( gbxVehicle V )
{
	VehicleCount--;
}

event VehiclePossessed( gbxVehicle V );
event VehicleUnPossessed( gbxVehicle V );


event Trigger( Actor Other, Pawn EventInstigator )
{
	local gbxVehicle CreatedVehicle;

//jlb	if (!Level.Game.bAllowVehicles)
//jlb		return;

	if ( VehicleClass == None )
	{
		Log("SVehicleFactory:"@self@"has no VehicleClass");
		return;
	}

	if ( !EventInstigator.IsA('gbxPawn') )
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
			CreatedVehicle.bNonHumanControl = false;

			VehicleCount++;
			CreatedVehicle.ParentFactory = self;
		}
	}
}


defaultproperties
{
	MaxVehicleCount=1
	bHidden=true
	Texture=Texture'Engine.S_KVehFact'
	RemoteRole=ROLE_None
	bNoDelete=True
	bDirectional=true
}
