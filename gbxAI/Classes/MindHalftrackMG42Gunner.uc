class MindHalftrackMG42Gunner extends Mind
	native;

cpptext
{
	virtual float CalculateTargetPriority( FTargetInfo& targetInfo, int ndx, float closestDistance );
}

//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------
var gbxPawn	MyAttacker;
var float	CheckTime;
var float	EnemyTooCloseDist;
var float	BreakOutNoMatterWhatDist;

var bool bGunnerDismountsWhenFlanked;

var Halftrack MyHalftrack;


//---------------------------------------------------------
// Possess
//---------------------------------------------------------
function Possess(Pawn aPawn)
{
	local gbxPawn gbxP;

	Super.Possess( aPawn );

	gbxP = gbxPawn( aPawn );
	gbxP.m_bUsingCrouchedCover = false;
	gbxP.m_bCornerFiring = false;
	gbxP.m_bCornerHunkered = false;
	gbxP.m_bCornerPeeking = false;
	gbxP.m_bStandingOverCorner = false;
	gbxP.m_bStandPeeking = false;
}

function SetVehicle( gbxSVehicle MyVehicle )
{
	MyHalfTrack = Halftrack(MyVehicle);
}

//---------------------------------------------------------
//	ChangeMind
//---------------------------------------------------------
function gbxAIController ChangeMind( optional class<gbxAIController> NewMindClass )
{
	if ( NewMindClass == None || NewMindClass != Self.Class )
	{
		return Super.ChangeMind( NewMindClass );
	}
	else
	{
		return Self;
	}
}

//---------------------------------------------------------
//	StartJob
//---------------------------------------------------------
function StartJob( optional EJobType NewJob )
{
	local float ThinkStart;

	Super.StartJob( NewJob );

	EnemyTooCloseDist = WGPawn.Turret.EnemyTooCloseDist;

	TimerInterval = Level.AIMaxThinkInterval;
	ThinkStart = 1 + Level.AIGetNextThinkStart();
	SetTimer( ThinkStart, true );

	FiringController.StartManningTurret();

	GotoState( 'ManningMG' );
}

function TransitionToCombatReady() {}
function NotifyCombatReady() {}


// Overridden to prevent movement.
function SetDesiredDestination( ActorLite CoverPoint, optional bool bMustLeaveCover ) {}
function bool DecideDestCore( bool bPreferVantage, ActorLite NavPoint, Vector DummyThreatLoc, optional bool bMustLeaveCover ) 
{
	return false;
}

//---------------------------------------------------------
// NotifyTakeHit
//---------------------------------------------------------
function NotifyTakeHit(pawn InstigatedBy, vector HitLocation, int Damage, class<DamageType> damageType, vector Momentum)
{
	MyAttacker = gbxPawn( InstigatedBy );
	Super.NotifyTakeHit( InstigatedBy, HitLocation, Damage, damageType, Momentum );
	if (bGunnerDismountsWhenFlanked)
		BreakOutJustMe( InstigatedBy );
}

//---------------------------------------------------------
// DecideState
//---------------------------------------------------------
function DecideState()
{
}

//---------------------------------------------------------
//	FleeGrenadeAction (FiringFromCover)
//---------------------------------------------------------
function FleeGrenadeAction()
{
	LogSelective( "FleeGrenadeAction()." );
	if (bGunnerDismountsWhenFlanked)
		BreakOutJustMe();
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

//---------------------------------------------------------
//	ShouldMelee
//---------------------------------------------------------
function bool ShouldMelee()
{
	return false;
}

//---------------------------------------------------------
//	RequestPawnToCrouch
//---------------------------------------------------------
function RequestPawnToCrouch()
{
}

//---------------------------------------------------------
// Stub functions - implemented in states
//
function MountOrDismountFinished( bool bSuccess, EMountAction MountAction ) 
{
	log("NAJ**** "$Self.Name$" WARNING!!!!!!! Function MountOrDismountFinished called outside of DismountingMG state.", 'naj' );
}
	
function BreakOutJustMe( optional Pawn InstigatedBy )
{
}
	
function PrioritizeTargets()
{
}

function Trigger( actor Other, Pawn EventInstigator )
{
	BreakOutJustMe();  // dismount from the MG42 (only valid while in the ManningMG state)
}


//=========================================================
//	State ManningMG
//=========================================================
state ManningMG
{
	//---------------------------------------------------------
	// BeginState
	//---------------------------------------------------------
	function BeginState()
	{
		Super.BeginState();

		WGPawn.bDoTorsoTwist = false;
	}

	//---------------------------------------------------------
	// BreakOutJustMe
	//---------------------------------------------------------
	function BreakOutJustMe( optional Pawn InstigatedBy )
	{
		WGPawn.bUseCustomDeathAnim = false;
		WGPawn.bDontDropWeapon = false;

		WGPawn.bHardAttach = false;
		SetBase(None);

		WGPawn.Controller.bGodMode = true;  // dismounting Pawns can't be killed until dismount is finished

		if (FiringController != None)
		{
			FiringController.Destroy();
			FiringController = None;
		}

		MountController.DoMountAction( Mount_DismountHalftrackMG42Gunner, None, false, true, class'MountHalftrackMG42Callback', WGPawn.Rotation );

		GotoState( 'DismountingMG' );
	}

	//---------------------------------------------------------
	//	ShouldIDismount
	//---------------------------------------------------------
	function bool ShouldIDismount( Pawn Instigator )
	{
		return !Instigator.SameTeamAs( WGPawn ) && !WGPawn.Turret.PointIsInMyConeOfFire( Instigator.Location );
	}

	//---------------------------------------------------------
	//	SeeImpact
	//---------------------------------------------------------
	function SeeImpact( Pawn instigator, float impactSeverity, float distance )
	{
		Super.SeeImpact( instigator, impactSeverity, distance );

		if (bGunnerDismountsWhenFlanked)
		{
			if ( ShouldIDismount( instigator ) )
			{
				BreakOutJustMe( instigator );
			}
		}
	}

	//---------------------------------------------------------
	//	NotifyNearbyTrace
	//---------------------------------------------------------
	function NotifyNearbyTrace( Actor Other, vector TouchLocation, vector TouchNormal, vector End, vector Start, vector Extent, int TraceFlags )
	{
		Super.NotifyNearbyTrace( Other, TouchLocation, TouchNormal, End, Start, Extent, TraceFlags );

		if (bGunnerDismountsWhenFlanked)
		{
			if ( Other.IsA( 'Weapon' ) || Other.IsA( 'WeaponFire' ) )
			{
				if ( Other.Instigator != None && ShouldIDismount( Other.Instigator ) )
				{
					BreakOutJustMe( Other.Instigator );
				}
			}
		}
	}

	//---------------------------------------------------------
	// NotifyTargetFailure
	//---------------------------------------------------------
	function NotifyTargetFailure( Pawn Target, optional ETargetFailure FailCode, optional gbxPawn TheBlocker )
	{
		Super.NotifyTargetFailure( Target, FailCode, TheBlocker );

		if ((bGunnerDismountsWhenFlanked) && ( FailCode == FAIL_NoVantage ))
		{
			if ( !WGPawn.Turret.TargetIsInMyConeOfFire( gbxPawn( Target ) ) )
			{
				if ( VSizeIgnoreZ( Target.Location - WGPawn.Turret.Location ) <= EnemyTooCloseDist )
				{
					BreakOutJustMe( Target );
				}
			}
		}
	}

	//---------------------------------------------------------
	// PrioritizeTargets
	//---------------------------------------------------------
	function PrioritizeTargets()
	{
		Super.PrioritizeTargets();
	}

	//---------------------------------------------------------
	// Timer
	//---------------------------------------------------------
	function Timer()
	{
		local int i, iLastEnemy;
		local bool bAtLeastOneEnemyInForwardCone, bAtLeastOneEnemyCanShootMe;

		for ( i=0; i < TargetQueue.Length; ++i )
		{
			if ( TargetQueue[i].bIgnored == 0 )
			{
				if ( !bAtLeastOneEnemyInForwardCone )
				{
					bAtLeastOneEnemyInForwardCone = WGPawn.Turret.TargetIsInMyConeOfFire( TargetQueue[i].Target );
				}

				if ( !bAtLeastOneEnemyCanShootMe )
				{
					bAtLeastOneEnemyCanShootMe = ( TargetQueue[i].MyExposureToTarget > 0 );

					if( bAtLeastOneEnemyCanShootMe )
						iLastEnemy = i;
				}

				if (bGunnerDismountsWhenFlanked)
				{
					if ( TargetQueue[i].TargetDistance <= BreakOutNoMatterWhatDist ||
						( TargetQueue[i].TargetDistance <= EnemyTooCloseDist && !WGPawn.Turret.TargetIsInMyConeOfFire( TargetQueue[i].Target ) ) )
					{
						BreakOutJustMe( TargetQueue[i].Target );
					}
				}
			}
		}

		if ( bGunnerDismountsWhenFlanked && !bAtLeastOneEnemyInForwardCone && bAtLeastOneEnemyCanShootMe )
		{
			BreakOutJustMe( TargetQueue[ iLastEnemy ].Target );
		}

		Super.Timer();		
	}

Begin:
	while (WGPawn.Turret == None)
		sleep(0.1);

	if (WGPawn.Turret.Owner.IsA('Halftrack'))
		bGunnerDismountsWhenFlanked = Halftrack(WGPawn.Turret.Owner).bGunnerDismountsWhenFlanked;
}

//=========================================================
//	State DismountingMG
//=========================================================
state DismountingMG
{
	//---------------------------------------------------------
	//	MountOrDismountFinished
	//---------------------------------------------------------
	function MountOrDismountFinished( bool bSuccess, EMountAction MountAction ) 
	{
		local vector PlayerLoc;
		local vector vPlayer;  // vector from vehicle toward player
		local vector vRotation;  // vector in the direction vehicle is facing
		local vector vCross;
		local rotator NewRot;

		// determine whether to dismount on the Left or Right side of the vehicle (on the opposite side from the player)...

		PlayerLoc = Level.GetLocalPlayerController().Pawn.Location;
		vPlayer = PlayerLoc - Location;
		vRotation = vector(MyHalfTrack.Rotation);
		vCross = vRotation cross vPlayer;
		if (vCross.Z > 0)
		{
			NewRot = MyHalfTrack.Rotation;
			NewRot.Yaw = (NewRot.Yaw + 49152) & 65535;  // dismount to the Left side
		}
		else
		{
			NewRot = MyHalfTrack.Rotation;
			NewRot.Yaw = (NewRot.Yaw + 16384) & 65535;  // dismount to the Right side
		}

		MountController.DoMountAction( Mount_DismountHalftrackPassenger, None, false, true, class'MountHalftrackMG42Callback', NewRot );

		GotoState( 'DismountingHalftrack' );
	}
}

//=========================================================
//	State DismountingMG
//=========================================================
state DismountingHalftrack
{
	//---------------------------------------------------------
	//	MountOrDismountFinished
	//---------------------------------------------------------
	function MountOrDismountFinished( bool bSuccess, EMountAction MountAction ) 
	{
		WGPawn.Controller.bGodMode = false;

		ChangeMind();
	}
}
	
simulated function DisplayDebug(Canvas Canvas, out float YL, out float YPos)
{
	Super.DisplayDebug( Canvas, YL, YPos );

	if ( FiringController != None )
	{
		FiringController.DisplayDebug( Canvas, YL, YPos );
	}

	// TEST
	//Canvas.DrawTile3D(Texture't_interface_mb.debug.FC_Bullseye', WeapDEMG42_( WGPawn.Turret ).GetMuzzleLocationWorld(), 32, 32, 0, 0, 32, 32);
}

simulated function bool GoToDeadGuy( gbxPawn aPawn ) { return false; }

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	FiringControllerClass=class'FiringControllerHalftrackMG'
	CheckTime=0.0

	TargetPriorityScalarDistance=5.0
	TargetPriorityScalarSurprisedBy=1.0			// Surprise is not as important as distance.
	TargetPriorityScalarAlreadyTargetted=0.0	// MG42 gunners cover a lots of targets and shouldn't linger on any one.

	MyLogSelectName="MINDHTMG42GUNNER"
	
	BreakOutNoMatterWhatDist=250.0

	bGunnerDismountsWhenFlanked=true
}