//=============================================================================
// Main AI controller for the Pak 88 Gunner.
//
// Author: Nick Chinnici 
// Gearbox Software.
//=============================================================================
class MindPAK88Gunner extends Mind
	native;

var Actor TargetActor;
var Pawn MyAttacker;
var bool bFleeGrenade;
var bool bIsFiring;
var bool bWaitForTimer;
var float TimerEndTime;
var float EnemyTooCloseDist;
var bool bIsInScriptedMode;


cpptext
{
	virtual float CalculateTargetPriority( FTargetInfo& targetInfo, int ndx, float closestDistance );
}

//---------------------------------------------------------
// Possess
//---------------------------------------------------------
function Possess(Pawn aPawn)
{
	Super.Possess( aPawn );

	WGPawn.m_bUsingCrouchedCover = false;
	WGPawn.m_bCornerFiring = false;
	WGPawn.m_bCornerHunkered = false;
	WGPawn.m_bCornerPeeking = false;
	WGPawn.m_bStandingOverCorner = false;
	WGPawn.m_bStandPeeking = false;
	WGPawn.bIsManning88 = true;
	WGPawn.bUsesHoldRifleAnim = false;
	WGPawn.SightRadius = 18000;
	FiringControllerPAK88_( FiringController ).StartGunningTurret();
}

//---------------------------------------------------------
//	StartJob
//---------------------------------------------------------
function StartJob( optional EJobType NewJob )
{
	local float ThinkStart;

	Super.StartJob( NewJob );
	WGPawn.CompleteTurretMount( false );
	EnemyTooCloseDist = WGPawn.Turret.EnemyTooCloseDist;

	TimerInterval = Level.AIMaxThinkInterval;
	ThinkStart = 1 + Level.AIGetNextThinkStart();
	SetTimer( ThinkStart, true );

	EnemyTooCloseDist = WGPawn.Turret.EnemyTooCloseDist;

	GotoState( 'ManningPak88' );
}

function TransitionToCombatReady() {}
function NotifyCombatReady() {}
function SetFireParameters(Actor NewTarget, bool directShot){}
function FireAtTarget(Actor Target){}
function bool CheckOnTarget(Actor Target){return false;}
function ClearTargets(){}

//---------------------------------------------------------
//	ApplyAccuracy
//---------------------------------------------------------

// Apply our final error value to the aim-rotator to determine
// where the shot will actually travel.
function ApplyAccuracy( out Rotator AimRotator, int FinalError )
{
	local Vector NewAimVect;
	local Rotator NewAimRot, NewAimRot2;
	local float ZDiff;

	// Use "polar coordinates" to determine the new aim rotator:
	// Pitch the input rotator upwards by the FinalError,
	// then roll the resulting rotator around some random amount (~90 to ~270 degrees).
	// The resulting vector will fall somewhere within a circle centered around the
	// starting rotator and having a radius of FinalError.
	//
	ZDiff = WGPawn.Location.Z - TargetActor.Location.Z;
	if (ZDiff < -100)
		NewAimRot.Pitch = FinalError + (abs(ZDiff)/10);
	else if (ZDiff > 100)
		NewAimRot.Pitch = FinalError + (ZDiff/20);
	else
		NewAimRot.Pitch = FinalError;

	NewAimRot2.Roll = RandRange(26000,27500);
	NewAimRot2.Yaw = RandRange(-800,800);
	NewAimVect = Vector( NewAimRot ) >> NewAimRot2;
	AimRotator = Rotator( NewAimVect >> AimRotator );	
	
}


//=========================================================
//	State ManningPak88
//=========================================================
state ManningPak88
{
	//---------------------------------------------------------
	//	BeginState (ManningPak88)
	//---------------------------------------------------------
	function BeginState()
	{
		if ( !bIsFiring )
		{
			WGPawn.FlushAnimQueueChannel( 0 );
			WGPawn.PlayWaiting();
		}
	}

	//---------------------------------------------------------
	//	DecideFacingPolicy (ManningPak88)
	//---------------------------------------------------------
	function DecideFacingPolicy()
	{
		logSelective( "DecideFacingPolicy." );
		RequestFacingPolicy( FACE_Vector );
	}

	//---------------------------------------------------------
	//	RequestFacingPolicy (ManningPak88)
	//---------------------------------------------------------
	function bool RequestFacingPolicy( EFacingPolicy policy )
	{
		logSelective( "RequestFacingPolicy: policy=="$policy );
		if ( policy == FACE_Vector )
		{
			SetFacingPolicy( policy );
			return true;
		}
		else
		{
			return false;
		}
	}

	//---------------------------------------------------------
	// NotifyBeginFiring (ManningPak88)
	//---------------------------------------------------------
	function NotifyBeginFiring()
	{
		bIsFiring = true;
		WGPawn.FlushAnimQueueChannel( 0 );
		WGPawn.AddAnimToQueue( 'de_88_gunner_idle', 95.0, true, false,,, 0.1 );  //88 gunner has no firing animation, stay idle.
	}
	
	//---------------------------------------------------------
	// NotifyStopFiring (ManningPak88)
	//---------------------------------------------------------
	function NotifyStopFiring()
	{
		bIsFiring = false;
		WGPawn.PlayWaiting();
	}

	//---------------------------------------------------------
	// NotifyIdleFinished (ManningPak88)
	//---------------------------------------------------------
	function NotifyIdleFinished() 
	{
		if ( !bIsFiring )
		{
			WGPawn.FlushAnimQueueChannel( 0 );
			WGPawn.PlayWaiting();
		}
	}	

	//---------------------------------------------------------
	//	SetRandomTargetPoint (ManningPak88)
	//---------------------------------------------------------
	function SetRandomTargetPoint()
	{
		local Vector TargetPoint;

		TargetPoint = WGPawn.Location;
		TargetPoint.Z += Rand(10000);

		TargetPoint.X += Rand(10000) - 5000;
		TargetPoint.Y += Rand(10000) - 5000;
		
		FiringControllerPAK88_( FiringController ).SetTargetPoint( TargetPoint );
	}

	//---------------------------------------------------------
	//	SeeImpact (ManningPak88)
	//---------------------------------------------------------
	function SeeImpact( Pawn instigator, float impactSeverity, float distance )
	{
		//Super.SeeImpact( instigator, impactSeverity, distance );
		//WGPawn.Turret.ForceCrewDismount( instigator );
	}

	//---------------------------------------------------------
	//	NotifyNearbyTrace (ManningPak88)
	//---------------------------------------------------------
	function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
	{
		//Super.NotifyNearbyTrace( Other, TouchLocation, TouchNormal, End, Start, Extent, TraceFlags );
		//WGPawn.Turret.ForceCrewDismount( Pawn( Other ) );
	}

	//---------------------------------------------------------
	//	NotifyTakeHit (ManningPak88)
	//---------------------------------------------------------
	function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
	{
		MyAttacker = gbxPawn( instigatedBy );
		///Super.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );
		//WGPawn.Turret.ForceCrewDismount( InstigatedBy );
	}

	//---------------------------------------------------------
	//	FleeGrenadeAction (ManningPak88)
	//---------------------------------------------------------
	function FleeGrenadeAction()
	{
		bFleeGrenade = true;
		WGPawn.Turret.ForceCrewDismount();
	}	

	//---------------------------------------------------------
	// BreakOutJustMe (ManningPak88)
	//---------------------------------------------------------
	function BreakOutJustMe( optional Pawn InstigatedBy )
	{		
		MyAttacker = InstigatedBy;
		GotoState( 'Dismounting' );
	}	

	//---------------------------------------------------------
	// SetOneOffTimer (ManningPak88)
	//---------------------------------------------------------
	function SetOneOffTimer( float Duration )
	{
		bWaitForTimer = true;
		TimerEndTime = Level.TimeSeconds + Duration;
	}

	//---------------------------------------------------------
	// Tick (ManningPak88)
	//---------------------------------------------------------
	function Tick( float DeltaTime )
	{
		Super.Tick( DeltaTime );
		
		////if we have no target, make our focus the end of the gun
		if (TargetActor == None)
		{
			FacingVector = WeapDEPAK88_( WGPawn.Turret ).GetBoneCoords('Barrel_01').origin;//WeapDEPAK88_( WGPawn.Turret ).GetMuzzleLocationWorld();
			FocalPoint = FacingVector;
		}
		if ( bWaitForTimer )
		{
			if ( Level.TimeSeconds > TimerEndTime )
			{
				bWaitForTimer = false;
				TimerEndTime = 0.0;
			}
		}
	}

	//---------------------------------------------------------
	// Timer (ManningPak88)
	//---------------------------------------------------------
	function Timer()
	{
		local int i;
		local gbxPawn My88CrewMember;
		local bool bNewtarget;

		Super.Timer();		// Do all of the thinking a normal Mind does...


	//****************************** TARGET SELECTION***************************
	UpdateActualAttackLevels();

	bNewTarget = false;
	// Deal with finished goals and empty queues.
	if( IsTargetDead() )
	{
		RemoveTargetFromQueue( Enemy );
		SetEnemy( None );
	}

		bTargetQueueNeedsSort = true;

	// Sort queues as necessary.
	if( bTargetQueueNeedsSort )
	{
		PrioritizeTargets();

		// Assign best Target.
		if( ndxEnemyInQueue >= 0 && ndxEnemyInQueue < TargetQueue.Length )
		{
			//log("****SETTING ENEMY****** " $TargetQueue[ ndxEnemyInQueue ].Target,'NAC');
				//if the target is now behind cover, set the gun to look at the last known location of the target
				if (TargetQueue[ ndxEnemyInQueue ].TargetExposureToMe == 0)
				{
					WeapDEPAK88_(WGPawn.Turret).FaceRotation(Rotator(TargetQueue[ndxEnemyInQueue].LastKnownLocation));
					SetEnemy(None);
				}
			else
		        {
			SetEnemy( TargetQueue[ ndxEnemyInQueue ].Target );
			
			if (FiringControllerPAK88_( FiringController ).Target == WeapDEPAK88_( WGPawn.Turret ).GetTargetActor())
			{
				bNewTarget = false;
				FiringControllerPAK88_( FiringController ).SetOKToFire(true);
			}
			else
			{
				bNewTarget = true;
			        FiringControllerPAK88_( FiringController ).SetOKToFire(false);
			}
			WeapDEPAK88_(WGPawn.Turret).SetTargetActor(TargetQueue[ ndxEnemyInQueue ].Target);
			TargetActor =TargetQueue[ ndxEnemyInQueue ].Target;// WeapDEPAK88_( WGPawn.Turret ).GetTargetActor();
			FiringControllerPAK88_( FiringController ).SetTargetPoint( TargetActor.Location );
			
					//the gunner actually locates the target and tells the spotter and loader about it...
			if (WeapDEPAK88_( WGPawn.Turret ).Spotter != None)  //there might not always be a spotter to tell
			{
			        My88CrewMember = WeapDEPAK88_( WGPawn.Turret ).Spotter;
			        MindPAK88Spotter(My88CrewMember.Controller).SetEnemy(TargetQueue[ ndxEnemyInQueue ].Target );
	                        MindPAK88Spotter(My88CrewMember.Controller).TargetActor = TargetActor;
        			MindPAK88Spotter(My88CrewMember.Controller).NotifyNewTarget(bNewTarget);
			}
			
                        //there should always be a loader to tell
			My88CrewMember = WeapDEPAK88_( WGPawn.Turret ).Loader;
			MindPAK88Loader(My88CrewMember.Controller).SetEnemy(TargetQueue[ ndxEnemyInQueue ].Target );
			MindPAK88Loader(My88CrewMember.Controller).TargetActor = TargetActor;

		    }
				
		}
		else
		{
			SetEnemy( None );
		}

		// Assign worst threat.
		if( TargetQueue.Length > 0 )
		{
			FindWorstThreats();
		}
		else
		{
			WorstThreats.Remove( 0, WorstThreats.Length );
		}

		AnnounceTargetPriorities();
	}
	//****************************** TARGET SELECTION***************************


		// Then, check if we need to leave the weapon.  The gunner will check to see if the loader is alive or not...if not, exit the useless weapon
		My88CrewMember = WeapDEPAK88_( WGPawn.Turret ).Loader;		

		if ( My88CrewMember == None || My88CrewMember.IsDead() )
		{
			WGPawn.Turret.ForceCrewDismount();
		}

		for ( i=0; i < TargetQueue.Length; ++i )
		{
			if ( TargetQueue[i].bIgnored == 0 )
			{
				if ( TargetQueue[i].TargetDistance <= EnemyTooCloseDist )
				{
					WGPawn.Turret.ForceCrewDismount();
				}
			}
		}
	}
}

//=========================================================
//	State Dismounting
//=========================================================
state Dismounting extends ManningPak88
{	
	//---------------------------------------------------------
	//	BeginState (Dismounting)
	//---------------------------------------------------------
	function BeginState()
	{		
		WGPawn.Turret.StopSound( WeapDEPAK88_(WGPawn.Turret).TurretRotatingSoundHandle );
		MountController.DoMountAction( Mount_DismountPak88Gunner, None, false, false, class'FlakvierlingCallback', WGPawn.Rotation );
	}

	//---------------------------------------------------------
	//	PostMindChangeTasks
	//---------------------------------------------------------
	function PostMindChangeTasks( Mind NewMind ) 
	{
		Super.PostMindChangeTasks( NewMind );

		NewMind.StartJob();
		

		MyAttacker = None;
	}
}

//=========================================================
//	State Scripted
//=========================================================

state Scripted
{
	function BeginState()
	{
		FiringControllerPAK88_( FiringController ).GotoState('LoadingTurret');
	}
	function SetFireParameters(Actor NewTarget, bool directShot)
	{

			//log(name $ ".state Scripted - SetFireParameters!!", 'PAK88');
			
			FiringControllerPAK88_( FiringController ).SetTargetPoint( NewTarget.Location );
			TargetActor = NewTarget;
			WeapDEPAK88_( WGPawn.Turret ).SetTargetActor(TargetActor);
			FiringControllerPAK88_( FiringController ).Target = gbxPawn(TargetActor);
			FiringControllerPAK88_( FiringController ).EnsureWeaponIsCurrent();
			if (directShot)
			{
				FiringControllerPAK88_(FiringController).bDirectShot = true;
			}
	}

	function bool CheckOnTarget(Actor Target)
	{
		TargetActor = Target;
		FiringControllerPAK88_( FiringController ).Target = gbxPawn(TargetActor);
		return  FiringControllerPAK88_( FiringController ).CloseEnoughToFire();	
	}

	function FireAtTarget(Actor Target)
	{
		local ProjectileDEPAK88_ aShell;
		local Rotator Aim;
		local Vector StartTrace;
			TargetActor = Target;
			FiringControllerPAK88_( FiringController ).Target = gbxPawn(TargetActor);
		
			WeapDEPAK88_( WGPawn.Turret).PlayAnim('Fire', 1.0, 0.0);
			
			StartTrace = WeapDEPAK88_( WGPawn.Turret).GetBoneCoords('Barrel_01').origin;
			if (gbxPawn(Instigator) != None)
				gbxPawn(Instigator).LastAimRotator = Aim;
				
			Spawn( class'MuzzleFlashPak88_',,, StartTrace,  WeapDEPAK88_( WGPawn.Turret).GetFireRotation() );
			spawn(class'Pak88SmokeAndDust', None,, StartTrace, WeapDEPAK88_( WGPawn.Turret).GetFireRotation());
			WeapDEPAK88_( WGPawn.Turret).PlaySound( WeapDEPAK88_( WGPawn.Turret).GunFireSound, SLOT_NONE, TransientSoundVolume,,,,false);
			aShell = Spawn( class'ProjectileDEPAK88_',,, StartTrace, WeapDEPak88_( WGPawn.Turret ).GetFireRotation() );
			aShell.LaunchingWeapon = WeapDEPAK88_(WGPawn.Turret);


	}

	function ClearTargets()
	{
			WeapDEPAK88_( WGPawn.Turret ).SetTargetActor(None);
			FiringControllerPAK88_( FiringController ).Target = None;
			ClearRelegations();		//clear the relegations on any targets
			RemoveAllTargetsFromQueue();  //remove all the targets from the target queue
	}

Begin:
	//Log(name $ ".state Scripted - Entering Scripted state", 'PAK88');
	
	if  (bIsInScriptedMode)
	{
		Sleep(0.1);
		GoTo('Begin');
	}

	
	//Log(name $ ".state Scripted - Leaving Scripted state", 'PAK88');
	//restore the states...
	FiringControllerPAK88_(FiringController).StartGunningTurret();
	FiringControllerPAK88_(FiringController).bDirectShot = false;
	//StartJob();
	GotoState('ManningPak88');



}

simulated function bool GoToDeadGuy( gbxPawn aPawn ) { return false; }

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	FiringControllerClass=class'FiringControllerPAK88_'
	MyLogSelectName="MINDFLAKVGUNNER"
	bIsInScriptedMode = false;
	MaxTargetRange=18000.0
}