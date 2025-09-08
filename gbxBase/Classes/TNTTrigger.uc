class TNTTrigger extends gbxContextUseTrigger;

var() bool	bCanPlantTNTHere;
var() bool	bAutoDestroy;	// should this trigger destroy itself after it's USED?
var() bool	bAutoEnable;	// should this trigger auto re-enable itself after being used?
var bool bTNTExplodedProperly;
var() float fAutoEnableTime;	// how long to wait before auto re-enabling this trigger
var() string TNTClassName;
var	float	AutoEnableAtTime;
var gbxExplosive LastSatchel;
var Pawn	ExplosionInstigator;
var Vector	FakeExplodeLoc;

// GBX:RSC - add TNT polling
var TurretWeapon AttachedTurret;

//DHW +
//These vars keep track of the TNTs timer and force that master timer onto the TNT object
var float	flFuseTime;
var int		iReplicatedFuseTime;
//DHW -

// GBX:RSC - add TNT polling
function NotifyTNTPlanted( bool IsPlanted )
{
	if( AttachedTurret != None ) 
	{
		log( "TNTTrigger::NotifyTNTPlanted() - " $ IsPlanted, 'RSC' );
		AttachedTurret.NotifyTNTPlanted(IsPlanted);
	}
}

function SetAttachedTurret( TurretWeapon Gun )
{
	if( Gun != None )
	{
		log( "TNTTrigger::SetAttachedTurret() - " $ Gun $ " attached", 'RSC' );
		AttachedTurret = Gun;
	}
}

function bool IsPawnLookingAtUseTarget( Pawn aPawn )
{
	local vector vRot, vDir;
	local float dotResult;

	vRot = Vector(aPawn.GetViewRotation());
	vDir = (m_aUseTarget.Location - (aPawn.Location + aPawn.EyePosition()));
	
	vRot.Z = 0;
	vDir.Z = 0;
	vRot = Normal(vRot);
	vDir = Normal(vDir);

	dotResult = vRot dot vDir;

	if ( dotResult > UseAngleCos )
		return true;

	return false;
}

event bool UsedBy( Pawn User )
{
	local gbxPawn PlayerPawn;

	if (bDisabled)
		return false;

	if (m_aUseTarget == None)
	{
		if (m_szUseTarget != '')
		{
			foreach AllActors( class'Actor', m_aUseTarget, m_szUseTarget )
				break;
			if (m_aUseTarget != None)
			{
				if ( !IsPawnLookingAtUseTarget( User ) )
				{
					return false;
				}
			}
		}
	}

	if( (User != None) )
	{
		PlayerPawn = gbxPawn( User );
		if (PlayerPawn != None)
		{
			if ( !PlayerPawn.CanPlaceTNT() )
				return false;

			User.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -1);  // remove the message from the HUD			
			bDisabled = true;
			bDontDisplayMessage = true;

			PlayerPawn.PlaceTNT( m_aUseTarget, Self );

			return true;
		}
	}	

	return false;
}

function bool PlantTNT( Vector PlantLocation, Rotator PlayerRotation, Pawn TheInstigator )
{
	local gbxExplosive Satchel;
	
	FakeExplodeLoc = PlantLocation;		// Used later in case the spawn fails.

	Satchel = TryToSpawnTNT( PlantLocation, PlayerRotation, TheInstigator );

	if ( Satchel != None )
	{
		ExplosionInstigator = TheInstigator;
		Satchel.Instigator = ExplosionInstigator;
		Satchel.TheTrigger = Self;

		Satchel.Event = Self.Event;
		Satchel.Trigger( Self, TheInstigator );		

		bDisabled = true;

		LastSatchel = Satchel;		
		
		//DHW +
		//disabled backup timer as all the fuse timer code is now in the TNTTrigger
		//SetTimer( 12.0f, false );
		flFuseTime			= Satchel.flFuseTime;
		iReplicatedFuseTime = Satchel.flFuseTime;
		//DHW -
		
		NotifyTNTPlanted( true );	// GBX:RSC - add TNT polling
		return true;
	}
	else
	{
		bDisabled = false;
		bDontDisplayMessage = false;

		NotifyTNTPlanted( false );	// GBX:RSC - add TNT polling
		return false;
	}

	// GBX:RSC - added for correctness
	NotifyTNTPlanted( false );	// GBX:RSC - add TNT polling
	return false;
}

function Timer()
{
	local IImpactManager ImpactMgr;
	local Rotator DummyRot;
	local gbxExplosive FakeSatchel;

	if ( !bTNTExplodedProperly )
	{
		// Okay, we were somehow unsuccessful in our attempt to spawn TNT.  Our backup timer has expired,
		// so spawn another satchel way up in the sky (it will be invisible anyway), and then explode it immediately
		// at the location we need.
		FakeSatchel = TryToSpawnTNT( FakeExplodeLoc + Vect(0,0,2000.0f ), Self.Rotation, None );
		if ( FakeSatchel != None )
		{
			FakeSatchel.Explosion( FakeExplodeLoc );
		}
		else
		{
			// Wow, even that didn't work.  Okay, this is the best we can do: spawn an explosion effect (it will not cause damage).
			ImpactMgr = class'ImpactManager'.static.GetInstance( Level.Outer, self );
			if (ImpactMgr != None)
				ImpactMgr.HandleExplosionImpact( Self, None,	WC_Grenade, FakeExplodeLoc, DummyRot );
		}

		NotifyExploded();
	}

	TriggerEvent( Event, Self, ExplosionInstigator );
}

function gbxExplosive TryToSpawnTNT( Vector PlantLocation, Rotator PlayerRotation, Pawn TheInstigator )
{
	local gbxExplosive Satchel;
	local Vector NewLocation, X,Y,Z;
	local Rotator TNTRotation;
	local class<gbxExplosive> TNTClass;

	TNTClass = class<gbxExplosive>( DynamicLoadObject( TNTClassName, class'Class' ) );

	//log("NAJ**** TRYING TO SPAWN TNT ****************************", 'naj' );

	if ( TNTClass != None )
	{
		TNTRotation = PlayerRotation;
		TNTRotation.Pitch = 0;
		TNTRotation.Yaw = ( TNTRotation.Yaw-16384 ) & 65535;

		// make SURE the TNT is owned by the Instigator (tanks use this!!!)
		Satchel = Spawn( TNTClass, TheInstigator,, PlantLocation, TNTRotation );

		if ( Satchel != None )
			return Satchel;					

		//log("NAJ**** TryToSpawnTNT: Failed [1].", 'naj' );
		GetAxes( PlayerRotation, X,Y,Z );

		NewLocation = PlantLocation + 25.0 * X;
		Satchel = Spawn( TNTClass, TheInstigator,, NewLocation, TNTRotation );

		if ( Satchel != None )
			return Satchel;	

		//log("NAJ**** TryToSpawnTNT: Failed [2].", 'naj' );
		NewLocation = PlantLocation + 50.0 * X;
		Satchel = Spawn( TNTClass, TheInstigator,, NewLocation, TNTRotation );

		if ( Satchel != None )
			return Satchel;

		//log("NAJ**** TryToSpawnTNT: Failed [3].", 'naj' );
		NewLocation = PlantLocation + 75.0 * X;
		Satchel = Spawn( TNTClass, TheInstigator,, NewLocation, TNTRotation );

		if ( Satchel != None )
			return Satchel;

		//log("NAJ**** TryToSpawnTNT: Failed [4].", 'naj' );
		NewLocation = PlantLocation + 25.0 * Y;
		Satchel = Spawn( TNTClass, TheInstigator,, NewLocation, TNTRotation );

		if ( Satchel != None )
			return Satchel;

		//log("NAJ**** TryToSpawnTNT: Failed [5].", 'naj' );
		NewLocation = PlantLocation + 50.0 * Y;
		Satchel = Spawn( TNTClass, TheInstigator,, NewLocation, TNTRotation );

		if ( Satchel != None )
			return Satchel;

		//log("NAJ**** TryToSpawnTNT: Failed [5].", 'naj' );
		NewLocation = PlantLocation - 25.0 * Y;
		Satchel = Spawn( TNTClass, TheInstigator,, NewLocation, TNTRotation );

		if ( Satchel != None )
			return Satchel;

		//log("NAJ**** TryToSpawnTNT: Failed [6].", 'naj' );
		NewLocation = PlantLocation - 50.0 * Y;
		Satchel = Spawn( TNTClass, TheInstigator,, NewLocation, TNTRotation );

		if ( Satchel != None )
			return Satchel;

		//log("NAJ**** TryToSpawnTNT: Failed [7].", 'naj' );
		NewLocation = PlantLocation + 100.0 * Y;
		Satchel = Spawn( TNTClass, TheInstigator,, NewLocation, TNTRotation );

		if ( Satchel != None )
			return Satchel;

		//log("NAJ**** TryToSpawnTNT: Failed [8].", 'naj' );
		NewLocation = PlantLocation - 100.0 * Y;
		Satchel = Spawn( TNTClass, TheInstigator,, NewLocation, TNTRotation );

		if ( Satchel != None )
			return Satchel;

		//log("NAJ**** TryToSpawnTNT: Failed [9].", 'naj' );
		NewLocation = PlantLocation + 125.0 * Y;
		Satchel = Spawn( TNTClass, TheInstigator,, NewLocation, TNTRotation );

		if ( Satchel != None )
			return Satchel;

		//log("NAJ**** TryToSpawnTNT: Failed [10].", 'naj' );
		NewLocation = PlantLocation - 125.0 * Y;
		Satchel = Spawn( TNTClass, TheInstigator,, NewLocation, TNTRotation );

		if ( Satchel != None )
			return Satchel;

		//log("NAJ**** TryToSpawnTNT: Failed [11].", 'naj' );
	}

	return None;
}

function NotifyFellThroughWorld()
{
	bDisabled = false;
}

//DHW + -- This function is intended to allow the LDs to know before an explosion goes off
function NotifyPreExplosion()
{
	log("*********************EXPLOSION PENDING**********");
}
//DHW -

function NotifyExploded()
{
	bTNTExplodedProperly = true;

	if (bAutoDestroy)
	{
		Self.Destroy();
	}
	else if (bAutoEnable)
	{
		AutoEnableAtTime = Level.TimeSeconds + fAutoEnableTime;
	}

	if(AttachedTurret != None)  //NAC:If there is a turret, make sure that no matter what this thing blows up.
	{
		AttachedTurret.BlowUp(ExplosionInstigator);
	}

}

// GBX:naj - This logic should perhaps be in the parent class (gbxContextUseTrigger), but I don't want to risk breaking gbxContextUseTrigger just yet,
// so I'll duplicate it here (slightly modified) for now.
function Tick( float deltaTime )
{
	Super( Trigger ).Tick( deltaTime );


	//DHW + -- This block of code is intended to move all the explosion timer code into a centralized location

	//Update the master fuse timer
	if ( flFuseTime > 0.0 )
	{
		flFuseTime				-= DeltaTime;
		iReplicatedFuseTime		= Ceil(flFuseTime);
	}
	else
	{
		flFuseTime = 0.0;
		iReplicatedFuseTime = 0;
	}

	//If the satchel exists update it
	if ( LastSatchel != None )
	{
		LastSatchel.flFuseTime			= flFuseTime;
		LastSatchel.iReplicatedFuseTime	= iReplicatedFuseTime;
	}

	//This code is to guard against the TNT disapearing prematurely
	//if the TNT does not exist and there is still time on the fuse than the TNT shoudl be respawned
	else if ( flFuseTime > 0.0 )
	{
		log("******ERROR: TNT disappeared prematurely creating backup TNT*****");
		LastSatchel = TryToSpawnTNT( FakeExplodeLoc + Vect(0,0,2000.0f ), Self.Rotation, None );
		if ( LastSatchel != None )
		{
			LastSatchel.flFuseTime			= flFuseTime;
			LastSatchel.iReplicatedFuseTime	= iReplicatedFuseTime;
		}
	}
	//DHW -

	
	if (m_aTouchedBy != None)
	{
		if (m_aUseTarget != None && !bDisabled )
		{
			if ( !IsPawnLookingAtUseTarget( m_aTouchedBy ) )
			{
				if (m_fMessageActive)
				{
					m_aTouchedBy.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', -1);  // remove the message from the HUD
					m_fMessageActive = false;
				}
			}
			else if (!m_fMessageActive)
			{
				m_aTouchedBy.ReceiveLocalizedMessage(class'gbxContextUseHUDMessage', m_eUseType);  // display the USE message
				m_fMessageActive = true;
			}
		}
	}

	if ((AutoEnableAtTime > 0.0) && (AutoEnableAtTime < Level.TimeSeconds))
	{
		AutoEnableAtTime = -1.0;
		bDisabled = false;
		bDontDisplayMessage = false;
	}
}

function SetTNTVisible()
{
	if ( LastSatchel != None )
		LastSatchel.bHidden = false;
}

defaultproperties
{	
	Texture=Texture'Engine.S_TriggerContextUse'
	m_eUseType=TNT
	bAutoDestroy=true
	bAutoEnable=false
	fAutoEnableTime=15.0
	AutoEnableAtTime=-1.0
	TNTClassName="gbxInventory.TNT"

	AttachedTurret=None;
}