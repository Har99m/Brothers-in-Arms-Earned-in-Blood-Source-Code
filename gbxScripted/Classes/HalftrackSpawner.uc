class HalftrackSpawner extends Actor
	hidecategories(Collision,Lighting,LightColor,Karma,Force)
	placeable;


var() bool bWaitForTrigger;			// If false, Halftrack is spawned when level loaded. Otherwise, the Halftrack is spawned when this actor is triggered.
var() bool bDestroyAfterSpawn;		// If true, this actor self-destructs after spawning its Halftrack. Otherwise, it stays around and can spawn additional HAlftracks when triggered again.

var() bool		bPlayerDrivable;
var() name		HalftrackPawnTag;
var() name		HalftrackControllerTag;

var() name		TriggerOnDeath;

var() class<AIController>	ControllerClass;

var() name		GunnerTag;
var() bool		bGunnerDismountsWhenFlanked;
var() name		PassengerOneTag;
var() name		PassengerTwoTag;

var() bool		bIgnoreSuppression;
var() bool		bUseShotProtection;
var() float		Zone1OuterRadius,				// Distances defining three 'kill zones' for the turret.
				Zone2OuterRadius,				// (Zone 1 == closest to turret; Zone 3 == farthest).
				Zone3OuterRadius;
var() float		NoShotProtectionDist;			// Distance outside of which attackers cannot hit the gunner.
var() float		ShotProtectionCosTheta;
var() float		EnemyTooCloseDist;


function PostLinearize()
{
	Super.PostLinearize();

	if( !bWaitForTrigger )
	{
		SpawnHalftrack();
	}
}

function Trigger( actor Other, Pawn EventInstigator )
{
	Super.Trigger( Other, EventInstigator );
	SpawnHalftrack();
}

function SpawnHalftrack()
{
	local Halftrack newHalftrack;
	local int			nHealth;

	nHealth = -1;

	// This is very slow, and has no meaning for MP anyways. So only do this stuff in SP games. 2004-12-02 JWS
	if (Level.NetMode == NM_Standalone)
	{
		if (Level.MissionManager.GetCheckpointPawnHealth( HalftrackPawnTag, nHealth))
		{
			if (nHealth <= 0)
			{
				Log( "Vehicle "$HalftrackPawnTag$" not created because it is dead according to the checkpoint." );
				return;
			}
		}
	}
	
	newHalftrack = Spawn( class'Halftrack',,, Location, Rotation );

	if( newHalftrack == None )
	{
		Log( "WARNING: " $ class $ ".SpawnHalftrack() unable to spawn Halftrack." );
	}
	else
	{
		ConfigureHalftrack( newHalftrack );

		// give derived class a chance to be returned to...
		if (bDestroyAfterSpawn)
			SetTimer(0.1, false);
	}

	if (nHealth > 0)
	{
		newHalftrack.Health = nHealth;
		if (nHealth < newHalftrack.Default.Health)
		{
			newHalftrack.RespawnSmoke();
		}
	}
		
	log(self$".SpawnHalftrack() - "$HalftrackPawnTag$" - "$newHalftrack$" - "$newHalftrack.Health$" - "$nHealth);
	
	return;
}

function Timer()
{
	Destroy();
}

function ConfigureHalftrack( Halftrack newHalftrack )
{
	local AIController C;

	newHalftrack.GunnerTag = GunnerTag;
	newHalftrack.bGunnerDismountsWhenFlanked = bGunnerDismountsWhenFlanked;
	newHalftrack.PassengerOneTag = PassengerOneTag;
	newHalftrack.PassengerTwoTag = PassengerTwoTag;

	newHalftrack.bIgnoreSuppression = bIgnoreSuppression;
	newHalftrack.bUseShotProtection = bUseShotProtection;
	newHalftrack.Zone1OuterRadius = Zone1OuterRadius;
	newHalftrack.Zone2OuterRadius = Zone2OuterRadius;
	newHalftrack.Zone3OuterRadius = Zone3OuterRadius;
	newHalftrack.NoShotProtectionDist = NoShotProtectionDist;
	newHalftrack.ShotProtectionCosTheta = ShotProtectionCosTheta;
	newHalftrack.EnemyTooCloseDist = EnemyTooCloseDist;

	if (bPlayerDrivable)
	{
		ControllerClass = None;  // no controller for player drivable vehicles
		newHalftrack.bNonHumanControl = false;
	}
	else if (ControllerClass == None)
	{
		ControllerClass = class'AIController';
	}

	if ( ControllerClass != None )
	{
		C = Spawn( ControllerClass );

		if ( C == None )
		{
			Log( "WARNING: " $ class $ ".ConfigureHalftrack() unable to spawn controller of class '" $ ControllerClass $ "'." );
		}
		else
		{
			C.Possess( newHalftrack );
			ConfigureController( C );

			newHalftrack.bNonHumanControl = true;

			if( HalftrackPawnTag != 'None' )
			{
				newHalftrack.Tag = HalftrackPawnTag;
			}

			newHalftrack.TriggerOnDeath = TriggerOnDeath;
		}
	}
}

function ConfigureController( AIController C )
{
	if( HalftrackControllerTag != 'None' )
	{
		C.Tag = HalftrackControllerTag;
	}
}

defaultproperties
{
	DrawType=DT_Mesh
	EditorMeshName="k_vehicle_de.de_halftrack"

	bHidden=true
	bStatic=false
	bDirectional=true
	CollisionHeight=128.0
	CollisionRadius=200.0

	bWaitForTrigger=false
	bDestroyAfterSpawn=true

	bPlayerDrivable=false

	bGunnerDismountsWhenFlanked=false

	bIgnoreSuppression=true;
	bUseShotProtection=true;
	Zone1OuterRadius=2000.0
	Zone2OuterRadius=2500.0
	Zone3OuterRadius=3000.0
	NoShotProtectionDist=1000.0
	ShotProtectionCosTheta=0.7071
	EnemyTooCloseDist=1000.0
}
