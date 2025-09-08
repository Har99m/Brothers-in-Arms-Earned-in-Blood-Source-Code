class TankSpawner extends Actor
	hidecategories(Collision,Lighting,LightColor,Karma,Force)
	placeable
	native;

cpptext
{
	void PostEditChange();
}

var() bool bWaitForTrigger;			// If false, Tank is spawned when level loaded. Otherwise, the Tank is spawned when this actor is triggered.
var() bool bDestroyAfterSpawn;		// If true, this actor self-destructs after spawning its Tank. Otherwise, it stays around and can spawn additional Tanks when triggered again.

var() bool		bPlayerDrivable;
var() ETankType TankType;
var() name		TankPawnTag;
var() name		TankCommanderTag;
var() name		TankControllerTag;
var(AI) name 	AIScriptTag;

var() name		UnitToJoin;
var() bool		bLeader;
var() name		TriggerOnDeath;
var() bool		bSpawnTankCommander;
var() bool		bTankCommaderInvulnerable;  // tank commander can't be shot
var() bool		bDisablePlayerUseableTriggers;
var() bool		bGermanTanksDontStopAtOneHealth;

// allow level designers to override the tank gun controller values for these...
var() bool		TargetForgetTimeOverride;
var() float		TargetForgetTime;

var() class<AIController>	ControllerClass;

var() CharacterSetup.EUSCharacterTypes	CommanderUSCharType;
var() CharacterSetup.EDECharacterTypes	CommanderDECharType;

function PostLinearize()
{
	Super.PostLinearize();

	if( !bWaitForTrigger )
	{
		SpawnTank();
	}
}

function Trigger( actor Other, Pawn EventInstigator )
{
	Super.Trigger( Other, EventInstigator );
	SpawnTank();
}

function SpawnTank()
{
	local Tank newTank;
	local class<Tank> TankClass;
	local int			nHealth;
	local bool bBroken;
	local Pawn aPawn;

	// first verify that TankPawnTag and TankCommaderTag are unique (for checkpoint load/save health stuff)...
	if (TankPawnTag == '')
	{
		Log("*** ERROR ***: In TankSpawner = " $ name $ " TankPawnTag is 'None'.  This is NOT ALLOWED.  Give the TankPawn a unique tag!");
		// BETA-FIXME (jlbzz) return;  // Don't spawn the tank if things aren't configured right
	}

	if (bSpawnTankCommander)
	{
		if (TankCommanderTag == '')
		{
			Log("*** ERROR ***: In TankSpawner = " $ name $ " TankCommanderTag is 'None'.  This is NOT ALLOWED.  Give the TankCommander a unique tag!");
			// BETA-FIXME (jlbzz) return;  // Don't spawn the tank if things aren't configured right
		}
	}

	bBroken = false;
	foreach DynamicActors( class'Pawn', aPawn )
	{
		if (aPawn.Tag == TankPawnTag)
		{
			Log("*** ERROR ***: In TankSpawner = " $ name $ " TankPawnTag is NOT UNIQUE (has same tag as " $ aPawn.name $ ").  Give the TankPawn a unique tag!");
			// BETA-FIXME (jlbzz) bBroken = true;  // things aren't set up right
		}

		if (bSpawnTankCommander)
		{
			if (aPawn.Tag == TankCommanderTag)
			{
				Log("*** ERROR ***: In TankSpawner = " $ name $ " TankCommanderTag is NOT UNIQUE (has same tag as " $ aPawn.name $ ").  Give the TankCommanderTag a unique tag!");
				// BETA-FIXME (jlbzz) bBroken = true;  // things aren't set up right
			}
		}
	}

	if (bBroken)
		return;  // Don't spawn the tank if things aren't configured right

	nHealth = -1;

	// This is very slow, and has no meaning for MP anyways. So only do this stuff in SP games. 2004-12-02 JWS
	if (Level.NetMode == NM_Standalone)
	{
		if (Level.MissionManager.GetCheckpointPawnHealth( TankPawnTag, nHealth))
		{
			if (nHealth <= 0)
			{
				Log( "Vehicle "$TankPawnTag$" not created because it is dead according to the checkpoint." );
				return;
			}
		}
	}
	
	switch (TankType)
	{
		case US_StuartTank:
			TankClass = class'TankStuart';
			break;
		case German_PanzerIV:
			TankClass = class'TankPanzerIV';
			break;
		case US_ShermanTank:
			TankClass = class'TankSherman';
			break;
		case German_Stug:
			TankClass = class'TankStug';
			break;
		case German_StugLongGun:
			TankClass = class'TankStugLongGun';
			break;
		case US_M10:
			TankClass = class'TankM10_';
			break;
		case German_MarderIII:
			TankClass = class'TankMarder';
			break;
		case German_PanzerIVLongGun:
			TankClass = class'TankPanzerIVLongGun';
			break;
	}

	newTank = Spawn( TankClass,,, Location, Rotation );

	if( newTank == None )
	{
		Log( "WARNING: " $ class $ ".SpawnTank() unable to spawn Tank of class '" $ TankClass $ "'." );
	}
	else
	{
		ConfigureTank( newTank );

		// give derived class a chance to be returned to...
		if (bDestroyAfterSpawn)
			SetTimer(0.1, false);
	}

	if (nHealth > 0)
	{
		newTank.Health = nHealth;
		if (nHealth < newTank.Default.Health)
		{
			newTank.RespawnSmoke();
		}
	}
		
	log(self$".SpawnTank() - "$TankPawnTag$" - "$newTank$" - "$newTank.Health$" - "$nHealth);
	
	return;
}

function Timer()
{
	Destroy();
}

function ConfigureTank( Tank newTank )
{
	local AIScript A;
	local AIController C;

	newTank.bSpawnCommander = bSpawnTankCommander;
	newTank.bTankCommaderInvulnerable = bTankCommaderInvulnerable;
	newTank.bDisablePlayerUseableTriggers = bDisablePlayerUseableTriggers;

	newTank.CommanderUSCharType = CommanderUSCharType;
	newTank.CommanderDECharType = CommanderDECharType;

	newTank.TankType = TankType;
	
	if( newTank.GetCharacterPortrait() != "" )
	{
		newTank.Portrait = Texture( DynamicLoadObject( newTank.GetCharacterPortrait(), class'Texture' ));
	}

	if( newTank.PawnTeam == TEAM_US )
	{
		newTank.myInspectorClass=class'gbxVehicles.gbxInspectorTankUS';
	}
	else if( newTank.PawnTeam == TEAM_German )
	{
		newTank.myInspectorClass=class'gbxVehicles.gbxInspectorTankGermany';
	}

	newTank.CharacterName = newtank.GetCharacterName();

	if (bPlayerDrivable)
	{
		ControllerClass = None;  // no controller for player drivable tanks
		newTank.bNonHumanControl = false;
	}
	else if (ControllerClass == None)
	{
		switch (TankType)
		{
			case US_StuartTank:
				ControllerClass = class'TankStuartController';
				break;
			case German_PanzerIV:
				ControllerClass = class'TankPanzerIVController';
				break;
			case US_ShermanTank:
				ControllerClass = class'TankShermanController';
				break;
			case German_Stug:
				ControllerClass = class'TankStugController';
				break;
			case German_StugLongGun:
				ControllerClass = class'TankStugController';
				break;
			case US_M10:
				ControllerClass = class'TankM10Controller';
				break;
			case German_MarderIII:
				ControllerClass = class'TankMarderController';
				break;
			case German_PanzerIVLongGun:
				ControllerClass = class'TankPanzerIVController';
				break;
		}
	}

	if ( ControllerClass != None )
	{
		C = Spawn( ControllerClass );

		if ( C == None )
		{
			Log( "WARNING: " $ class $ ".ConfigureTank() unable to spawn controller of class '" $ ControllerClass $ "'." );
		}
		else
		{
			ConfigureController( C );

			C.Possess( newTank );

			newTank.bNonHumanControl = true;

			newTank.Tag = TankPawnTag;
			newTank.TankCommanderTag = TankCommanderTag;
			newTank.bGermanTanksDontStopAtOneHealth = bGermanTanksDontStopAtOneHealth;

			if (UnitToJoin != '')
			{
				newTank.JoinUnit( UnitToJoin, bLeader );
			}
		}
	}

	newTank.TriggerOnDeath = TriggerOnDeath;

	if (Mesh != None)
	{
		newTank.Mesh = Mesh;
	}

	if ( AIScriptTag != '' )
	{
		newTank.AIScriptTag = AIScriptTag;
		ForEach AllActors(class'AIScript',A,newTank.AIScriptTag)
			break;
		// let the AIScript spawn and init my controller
		if ( A != None )
		{
			A.SpawnControllerFor(newTank);
			if ( newTank.Controller != None )
				return;
		}
	}
}

function ConfigureController( AIController C )
{
	if( TankControllerTag != 'None' )
	{
		C.Tag = TankControllerTag;
	}

	if ((TankController(C) != None) && (TargetForgetTimeOverride))
	{
		TankController(C).bTargetForgetTimeOverride = TargetForgetTimeOverride;
		TankController(C).TargetForgetTime = TargetForgetTime;
	}
}

defaultproperties
{
	Texture=Texture'Engine.S_VehicleSpawner'

	bHidden=true
	bStatic=false
	bDirectional=true
	CollisionHeight=90

	bWaitForTrigger=false
	bDestroyAfterSpawn=true

	bPlayerDrivable=false
	TankType=US_StuartTank

	UnitToJoin=TankSquadUSADefault
	bLeader=false
	bSpawnTankCommander=true
	bTankCommaderInvulnerable=false
	bDisablePlayerUseableTriggers=false

	CommanderUSCharType=USCharTankCommanderA
	CommanderDECharType=DECharTankCommander

	TargetForgetTimeOverride=false
	TargetForgetTime=10.0

	bGermanTanksDontStopAtOneHealth=false
}
