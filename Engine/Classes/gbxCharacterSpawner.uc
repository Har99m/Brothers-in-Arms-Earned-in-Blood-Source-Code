//////////////////////////////////////////////////////////////////////////////////////////
// * gbxCharacterSpawner *
// This class can be used within a level to create characters, i.e. pawns at runtime.
// Trigger this actor to make it spawn a character.
//////////////////////////////////////////////////////////////////////////////////////////

class gbxCharacterSpawner extends Actor
	hidecategories(Collision,Lighting,LightColor,Karma,Force)
	native
	notplaceable;



var() bool bWaitForTrigger;			// If false, Pawn is spawned when level loaded. Otherwise, the Pawn is spawned when this actor is triggered.
var() bool bDestroyAfterSpawn;		// If true, this actor self-destructs after spawning its Pawn. Otherwise, it stays around and can spawn additional pawns when triggered again.
var() bool bUseRootMotion;			// Set this Pawn to use root motion
var	bool	bWaitForSpawn;
var	bool	bSpawnDisabled;

var bool	bPlaySpawnAnimation;
var bool	bSwitchToBestWeapon;
var bool	bHideWeaponAfterSwitch;
var bool	bSpawnAnimInGodMode;

var Pawn newPawn;

var(CharPawn) class<Pawn>			PawnClass;
var(CharPawn) name					PawnTag;

var(CharController) class<AIController>	ControllerClass;
var(CharController) name				ControllerTag;

var(AI) name AIScriptTag;

var MeshAnimation aMeshAnim;
var string	SpawnAnimPackage;
var array<name>	SpawnAnims;  // played on the spawned Pawn before the Controller possesses it
var AIController TempC;

var int		nSpawnHealth;


function PostLinearize()
{
    Super.PostLinearize();

	if( !bWaitForTrigger )
	{
		SpawnPawn( true );

		if (bPlaySpawnAnimation)
			GotoState('PlaySpawnAnimation');
	}
}

function Trigger( actor Other, Pawn EventInstigator )
{
	Super.Trigger( Other, EventInstigator );

	if (!bSpawnDisabled)
	{
		SpawnPawn( false );
	}

	if (bPlaySpawnAnimation)
		GotoState('PlaySpawnAnimation');
}

function Pawn GetRespawnedPawn()
{
	return Spawn( PawnClass,,, Location, Rotation );
}

function DeadPawnJoinUnit();

function Pawn SpawnPawn( bool bSpawnNow )
{
	local IGbxPawnList PawnList;
	local float			flDelay;
	local int			nHealth;
	local Pawn			SpawnedPawn;

	if( PawnClass == None )
	{
		Log( "WARNING: " $ class $ ".SpawnPawn() failing due to NULL PawnClass." );
		return None;
	}

	nHealth = -1;

	// This is very slow, and has no meaning for MP anyways. So only do this stuff in SP games. 2004-12-02 JWS
	if (Level.NetMode == NM_Standalone)
	{
		if (Level.MissionManager.GetCheckpointPawnHealth( PawnTag, nHealth))
		{
			if (nHealth <= 0)
			{
				Log( "Pawn "$PawnTag$" not created because it is dead according to the checkpoint." );
				
				DeadPawnJoinUnit();
				
				return None;
			}
		}
	}
	
	if (Level.bPoolPawns && (Level.NetMode == NM_StandAlone))
	{
		PawnList = Level.GetPawnList();
		if (!bSpawnNow && !PawnList.CanSpawnNow())
		{
			PawnList.IncrementRespawnDelay();
			bWaitForSpawn = true;
			flDelay = PawnList.GetRespawnDelay();
			SetTimer(flDelay, false);
			return None;
		}

		newPawn = GetRespawnedPawn();
		if (newPawn != None)
		{
			Respawn(newPawn,,, Location, Rotation );
		}
		else
		{	
			newPawn = Spawn( PawnClass,,, Location, Rotation );
		}
	}
	else
	{
		newPawn = Spawn( PawnClass,,, Location, Rotation );
	}

	if (bPlaySpawnAnimation)
	{
		// hide this pawn until the animation actually starts (to reduce visual popping)
		// (AnimNotify_Unhide should un-hide the Pawn)
		newPawn.bHidden = true;
	}

	if( newPawn == None )
	{
		Log( "WARNING: " $ class $ ".SpawnPawn() unable to spawn Pawn of class '" $ PawnClass $ "'." );
	}
	else
	{
		bWaitForSpawn = false;
		SpawnedPawn = newPawn;

		if (nHealth > 0)
		{
			newPawn.Health = nHealth;
		}

		ConfigurePawn( newPawn );

		if (!bPlaySpawnAnimation)
		{
			// give derived class a chance to be returned to...
			if (bDestroyAfterSpawn)
				SetTimer(0.1, false);
		}
	}

	//log(self$".SpawnPawn( "$bSpawnNow$" ) - "$PawnTag$" - "$newPawn$" - "$newPawn.Health$" - "$nHealth);
	if (!bPlaySpawnAnimation)
		newPawn = None;  // to prevent references to things that have been destroyed later

	return SpawnedPawn;
}

function Timer()
{
	if (bWaitForSpawn)
	{
		SpawnPawn( true );
	}

	if (!bWaitForSpawn && bDestroyAfterSpawn)
	{
		Destroy();
	}
}

function ConfigurePawn( Pawn SomePawn )
{
	local AIScript		A;
	local int			i;

	if( PawnTag != 'None' )
	{
		SomePawn.Tag = PawnTag;
	}

	if (!bPlaySpawnAnimation)
	{
		SpawnControllerFor(SomePawn);
	}

	if (StaticMesh != None)
	{
		SomePawn.SetStaticMesh(StaticMesh);
		SomePawn.SetDrawType( DT_STATICMESH );
//		SomePawn.Mesh = None;
//		LinkMesh( None );
//		SomePawn.SetPhysics( PHYS_None );
	}
	else
	{
		if (Mesh != None)
		{
			SomePawn.Mesh = Mesh;
		}
		if (Skins.Length > 0)
		{
			for (i = 0; i < Skins.Length; i++)
			{
				SomePawn.Skins[i] = Skins[i];
			}
		}
	}

	SomePawn.bUseRootMotion = bUseRootMotion;

	if ( AIScriptTag != '' )
	{
		SomePawn.AIScriptTag = AIScriptTag;
		ForEach AllActors(class'AIScript', A, SomePawn.AIScriptTag)
			break;
		// let the AIScript spawn and init my controller
		if ( A != None )
		{
			A.SpawnControllerFor(SomePawn);
			if ( SomePawn.Controller != None )
				return;
		}
	}
}

function SpawnControllerFor(Pawn SomePawn)
{
	local AIController newController;

	if( ControllerClass != None )
	{
		newController = Spawn( ControllerClass,,, SomePawn.Location, SomePawn.Rotation );

		if( newController == None )
		{
			Log( "WARNING: " $ class $ ".SpawnControllerFor() unable to spawn controller of class '" $ ControllerClass $ "'." );
		}
		else
		{
			newController.Possess( SomePawn );

			ConfigureController( newController );
		}
	}
}

function ConfigureController( AIController C )
{
	if( ControllerTag != 'None' )
	{
		C.Tag = ControllerTag;
	}
}

// In the ConfigurePawn function we might need to set the body mesh before doing all the head attachment and animation set
// stuff, but after the unit is assigned.
function SetCustomBodyMesh( Pawn SomePawn );

function StartAnimOnPawn()
{
	local int anim_index;

	if (SpawnAnimPackage != "")
	{
		aMeshAnim = MeshAnimation(DynamicLoadObject(SpawnAnimPackage, class'MeshAnimation'));
		if (aMeshAnim != None)
		{
			newPawn.LinkSkelAnim(aMeshAnim);
		}
	}

	newPawn.SetMovementPhysics();
	if (newPawn.Physics != PHYS_Walking)
		newPawn.SetPhysics(PHYS_Falling);

	newPawn.bRotateToDesired = false;  // don't let the controller rotate this pawn

	TempC = spawn(class'AIController',,, newPawn.Location, newPawn.Rotation);
	TempC.Possess( newPawn );

	if (bSwitchToBestWeapon)
	{
		TempC.ClientSwitchToBestWeapon();

		if (bHideWeaponAfterSwitch)
			newPawn.Weapon.ThirdPersonActor.bHidden = true;
	}

	if (bSpawnAnimInGodMode)
		TempC.bGodMode = true;

	if (AnimPawn(newPawn) != None)
	{
		AnimPawn(newPawn).bWaitForAnim = true;
		anim_index = Rand(SpawnAnims.Length);
		AnimPawn(newPawn).PlayAnim(SpawnAnims[anim_index], 1.0, 0.0);  // sequence and rate

		newPawn.bHasStartedMountAnim = true;  // don't let other animations (flinch, etc) interrupt this one
	}

	newPawn.bHidden = false;
}


auto state Idle
{
	// do nothing
}

// PlaySpawnAnimation allows you to play an animation after the pawn is spawned, but before the Controller possess the Pawn
state PlaySpawnAnimation
{

Begin:

	if (AnimPawn(newPawn) != None)
	{
		StartAnimOnPawn();

		while (AnimPawn(newPawn).bWaitForAnim)
		{
			Sleep(0.1);
		}
	}

	if (bSwitchToBestWeapon)
	{
		if (bHideWeaponAfterSwitch)
			newPawn.Weapon.ThirdPersonActor.bHidden = false;
	}

	newPawn.bHasStartedMountAnim = false;

	SpawnControllerFor(newPawn);

	TempC.Destroy();

	// give derived class a chance to be returned to...
	if (bDestroyAfterSpawn)
		SetTimer(0.1, false);

	newPawn = None;  // to prevent references to things that have been destroyed later

	GotoState('Idle');
}


defaultproperties
{
	bHidden=true
	bStatic=false
	bDirectional=true
	CollisionHeight=90

	bWaitForTrigger=false
	bDestroyAfterSpawn=true
	
	bWaitForSpawn=false
}

