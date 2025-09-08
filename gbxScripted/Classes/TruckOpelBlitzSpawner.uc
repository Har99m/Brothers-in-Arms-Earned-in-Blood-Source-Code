class TruckOpelBlitzSpawner extends Actor
	hidecategories(Collision,Lighting,LightColor,Karma,Force)
	placeable;


var() bool bWaitForTrigger;			// If false, TruckOpelBlitz is spawned when level loaded. Otherwise, the TruckOpelBlitz is spawned when this actor is triggered.
var() bool bDestroyAfterSpawn;		// If true, this actor self-destructs after spawning its TruckOpelBlitz. Otherwise, it stays around and can spawn additional TruckOpelBlitzs when triggered again.

var() bool		bPlayerDrivable;
var() name		TruckOpelBlitzPawnTag;
var() name		TruckOpelBlitzControllerTag;

var() int		NumberOfPassengersToSpawn;
var() name		DriverUnitToJoin;
var() name		PassengersUnitToJoin;

var() name		TriggerOnDeath;

var() class<AIController>	ControllerClass;

var() bool		bDontSpawnDriver;
var() name		DriverTag;


function PostLinearize()
{
	Super.PostLinearize();

	if( !bWaitForTrigger )
	{
		SpawnTruckOpelBlitz();
	}
}

function Trigger( actor Other, Pawn EventInstigator )
{
	Super.Trigger( Other, EventInstigator );
	SpawnTruckOpelBlitz();
}

function SpawnTruckOpelBlitz()
{
	local TruckOpelBlitz newTruckOpelBlitz;
	local int			nHealth;

	nHealth = -1;

	// This is very slow, and has no meaning for MP anyways. So only do this stuff in SP games. 2004-12-02 JWS
	if (Level.NetMode == NM_Standalone)
	{
		if (Level.MissionManager.GetCheckpointPawnHealth( TruckOpelBlitzPawnTag, nHealth))
		{
			if (nHealth <= 0)
			{
				Log( "Vehicle "$TruckOpelBlitzPawnTag$" not created because it is dead according to the checkpoint." );
				return;
			}
		}
	}
	
	newTruckOpelBlitz = Spawn( class'TruckOpelBlitz',,, Location, Rotation );

	if( newTruckOpelBlitz == None )
	{
		Log( "WARNING: " $ class $ ".SpawnTruckOpelBlitz() unable to spawn TruckOpelBlitz." );
	}
	else
	{
		ConfigureTruckOpelBlitz( newTruckOpelBlitz );

		// give derived class a chance to be returned to...
		if (bDestroyAfterSpawn)
			SetTimer(0.1, false);
	}

//	if (nHealth > 0)
//	{
//		newTruckOpelBlitz.Health = nHealth;
//		if (nHealth < newTruckOpelBlitz.Default.Health)
//		{
//			newTruckOpelBlitz.RespawnSmoke();
//		}
//	}
		
	log(self$".SpawnTruckOpelBlitz() - "$TruckOpelBlitzPawnTag$" - "$newTruckOpelBlitz$" - "$newTruckOpelBlitz.Health$" - "$nHealth);
	
	return;
}

function Timer()
{
	Destroy();
}

function ConfigureTruckOpelBlitz( TruckOpelBlitz newTruckOpelBlitz )
{
	local AIController C;
	local vector X, Y, Z;
	local int i;

	newTruckOpelBlitz.bHasDriver = !bDontSpawnDriver;
	newTruckOpelBlitz.DriverTag = DriverTag;
	newTruckOpelBlitz.NumberOfPassengersToSpawn = NumberOfPassengersToSpawn;

	if (bPlayerDrivable)
	{
		ControllerClass = None;  // no controller for player drivable vehicles
		newTruckOpelBlitz.bNonHumanControl = false;
	}
	else if (ControllerClass == None)
	{
		ControllerClass = class'AIController';
	}

	if ( ControllerClass != None )
	{
		GetAxes(newTruckOpelBlitz.Rotation, X, Y, Z);

		// spawn the driver character spawner...
		newTruckOpelBlitz.DriverSpawner = spawn(class'CharacterSpawnerGermany', self);

		newTruckOpelBlitz.DriverSpawner.bWaitForTrigger = true;  // don't spawn until triggered
		newTruckOpelBlitz.DriverSpawner.bDestroyAfterSpawn = false;  // don't destroy after spawning a Pawn
		newTruckOpelBlitz.DriverSpawner.bSwitchToBestWeapon = true;
		newTruckOpelBlitz.DriverSpawner.bHideWeaponAfterSwitch = true;
		newTruckOpelBlitz.DriverSpawner.bSpawnAnimInGodMode = true;

		CharacterSpawnerGermany(newTruckOpelBlitz.DriverSpawner).UnitToJoin = DriverUnitToJoin;

		newTruckOpelBlitz.DriverSpawner.bPlaySpawnAnimation = true;
		newTruckOpelBlitz.DriverSpawner.SpawnAnimPackage= newTruckOpelBlitz.DriverAnimPackage;
		for (i=0; i < newTruckOpelBlitz.DriverDismountAnims.Length; i++)
		{
			newTruckOpelBlitz.DriverSpawner.SpawnAnims.Length = i + 1;
			newTruckOpelBlitz.DriverSpawner.SpawnAnims[i] = newTruckOpelBlitz.DriverDismountAnims[i];
		}

		newTruckOpelBlitz.DriverSpawner.SetLocation(newTruckOpelBlitz.Location + newTruckOpelBlitz.DriverSpawnerOffset.X * X + newTruckOpelBlitz.DriverSpawnerOffset.Y * Y + newTruckOpelBlitz.DriverSpawnerOffset.Z * Z);
		newTruckOpelBlitz.DriverSpawner.SetRotation(newTruckOpelBlitz.Rotation + rot(0,49152,0));  // face away from the truck
		newTruckOpelBlitz.DriverSpawner.SetBase(newTruckOpelBlitz);

		// spawn the passenger character spawner...
		newTruckOpelBlitz.PassengerSpawner = spawn(class'CharacterSpawnerGermany', self);

		newTruckOpelBlitz.PassengerSpawner.bWaitForTrigger = true;  // don't spawn until triggered
		newTruckOpelBlitz.PassengerSpawner.bDestroyAfterSpawn = false;  // don't destroy after spawning a Pawn
		newTruckOpelBlitz.PassengerSpawner.bSwitchToBestWeapon = true;
		newTruckOpelBlitz.PassengerSpawner.bHideWeaponAfterSwitch = false;
		newTruckOpelBlitz.PassengerSpawner.bSpawnAnimInGodMode = true;

		CharacterSpawnerGermany(newTruckOpelBlitz.PassengerSpawner).UnitToJoin = PassengersUnitToJoin;

		newTruckOpelBlitz.PassengerSpawner.bPlaySpawnAnimation = true;
		newTruckOpelBlitz.PassengerSpawner.SpawnAnimPackage= newTruckOpelBlitz.PassengerAnimPackage;
		for (i=0; i < newTruckOpelBlitz.PassengerDismountAnims.Length; i++)
		{
			newTruckOpelBlitz.PassengerSpawner.SpawnAnims.Length = i + 1;
			newTruckOpelBlitz.PassengerSpawner.SpawnAnims[i] = newTruckOpelBlitz.PassengerDismountAnims[i];
		}

		newTruckOpelBlitz.PassengerSpawner.SetLocation(newTruckOpelBlitz.Location + newTruckOpelBlitz.PassengerSpawnerOffset.X * X + newTruckOpelBlitz.PassengerSpawnerOffset.Y * Y + newTruckOpelBlitz.PassengerSpawnerOffset.Z * Z);
		newTruckOpelBlitz.PassengerSpawner.SetRotation(newTruckOpelBlitz.Rotation + rot(0,32768,0));  // face away from the truck
		newTruckOpelBlitz.PassengerSpawner.SetBase(newTruckOpelBlitz);


		C = Spawn( ControllerClass );

		if ( C == None )
		{
			Log( "WARNING: " $ class $ ".ConfigureTruckOpelBlitz() unable to spawn controller of class '" $ ControllerClass $ "'." );
		}
		else
		{
			C.Possess( newTruckOpelBlitz );
			ConfigureController( C );

			newTruckOpelBlitz.bNonHumanControl = true;

			if( TruckOpelBlitzPawnTag != 'None' )
			{
				newTruckOpelBlitz.Tag = TruckOpelBlitzPawnTag;
			}

			newTruckOpelBlitz.TriggerOnDeath = TriggerOnDeath;
		}
	}
}

function ConfigureController( AIController C )
{
	if( TruckOpelBlitzControllerTag != 'None' )
	{
		C.Tag = TruckOpelBlitzControllerTag;
	}
}

defaultproperties
{
	DrawType=DT_Mesh
	EditorMeshName="k_vehicle_de.de_opel_blitz"

	bHidden=true
	bStatic=false
	bDirectional=true
	CollisionHeight=128.0
	CollisionRadius=200.0

	bWaitForTrigger=false
	bDestroyAfterSpawn=true

	bPlayerDrivable=false

	NumberOfPassengersToSpawn=3
	DriverUnitToJoin=SquadGermanyDefault
	PassengersUnitToJoin=SquadGermanyDefault

	bDontSpawnDriver=false
}
