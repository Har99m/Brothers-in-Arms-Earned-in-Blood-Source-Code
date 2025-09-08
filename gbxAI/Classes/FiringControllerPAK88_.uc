//=============================================================================
// Infantry firing controller that specifically handles behavior when manning 
// Flakvierling anti-aircraft guns.
//
// Author: Neil Johnson, Nick Chinnici, Gearbox Software.
//=============================================================================
class FiringControllerPAK88_ extends FiringControllerInfantry;

//---------------------------------------------------------
//	Variables / Constants
//---------------------------------------------------------
var		float		TIMER_DURATION;
var		Vector		TankZAdjust, LastTargetLoc;
var		bool		bDirectShot;
var		bool		bTargetPointSet, bOKToFire;
var		Actor		PrevTarget;
var		int			TimesShotAt;


var enum EKillZone
{
	KZ_None,
	KZ_ZoneOne,
	KZ_ZoneTwo,
	KZ_ZoneThree,
	KZ_Suppress,
}KillZone;


//---------------------------------------------------------
//	StartGunningTurret
//---------------------------------------------------------
function StartGunningTurret()
{
	LogSelective( "StartGunningTurret." );
	bTargetPointSet = false;
	GotoState( 'GunningTurret' );
}

//---------------------------------------------------------
//	StartLoadingTurret
//---------------------------------------------------------
function StartLoadingTurret()
{
	LogSelective( "StartLoadingTurret." );
	GotoState( 'LoadingTurret' );
}

//---------------------------------------------------------
//	SetTargetPoint
//---------------------------------------------------------
function SetTargetPoint( Vector NewTargetPoint )
{
	MyMind.FacingVector = NewTargetPoint;
	bTargetPointSet = true;
}

//---------------------------------------------------------
//	SetOKToFire
//---------------------------------------------------------
function SetOKToFire( bool ok )
{
	bOKToFire = ok;
}

//---------------------------------------------------------
//	EnsureWeaponIsCurrent
//---------------------------------------------------------
function EnsureWeaponIsCurrent()
{
	if ( TheWeapon == None && WGPawn.Turret != None && WGPawn.Turret.IsA( 'WeapDEPAK88_' ) )
	{		
		TheWeapon = WGPawn.Turret;
	}
}

//---------------------------------------------------------
//	AdjustAimNew
//---------------------------------------------------------
function Rotator AdjustAimNew( Ammunition Ammo, Vector ProjStart, Rotator AimRotator, optional out int bSkipDoTrace )
{
	// Sanity checks.
	if ( bNoAccuracyAdjust || Pawn == None || Target == None || TheWeapon == None || MyMind == None )
	{
		MyMind.NotifyPawnIsShooting();
		Target.IShotAtYou( Pawn, false );
		return AimRotator;
	}

	// This is a projectile weapon, so the do-trace call is irrelevant.
	bSkipDoTrace = 1;

	if ( Target.IsA( 'gbxSVehicle' ) )
	{
		// Target is a tank/vehicle.
		LogSelective( "Target is a tank or vehicle." );
		if ( !gbxSVehicle( Target ).HasBeenFiredAtByAT( Pawn, TheWeapon ) && !bDirectShot)
		{
			LogSelective( "First AT shot at target; doing purposeful miss." );
			AimRotator = ATPurposefulMiss( ProjStart, Target.Location, Target );
			
			gbxSVehicle( Target ).SetFiredAtByAT( Pawn, TheWeapon );
			Target.IShotAtYou( Pawn, false );
			return AimRotator;
		}
		else
		{
			// Direct shot at a tank.
			LogSelective( "Lobbing direct shot." );
			Target.IShotAtYou( Pawn, false );

			// Slight adjustment upwards to account for the fact that tanks have no collision box near their treads.
			AimRotator = Rotator( (Target.Location + TankZAdjust) - ProjStart );
			return AimRotator;
		}		
	}
	else
	{
		if(bDirectShot)
		{
			// Direct shot at infantry...this is gonna hurt!
			LogSelective( "Lobbing direct shot." );
			Target.IShotAtYou( Pawn, false );

			// Slight adjustment upwards
			AimRotator = Rotator( (Target.Location + Vect(0.0,0.0,5.0)) - ProjStart );
			return AimRotator;

		}
		//Log( "****Target is infantry; doing purposeful miss.****",'NAC' );
		AimRotator = ATPurposefulMiss( ProjStart, Target.Location, Target );
		
		Target.IShotAtYou( Pawn, false );
		return AimRotator;
	}	
}


//---------------------------------------------------------
//	CalcKillZone
//---------------------------------------------------------

function EKillZone CalcKillZone( float DistToTarget ){
	if ( DistToTarget < 0 )
	{
		// Error: target wasn't found in the Mind's TargetQueue, but we need to keep moving here.  Calculate the distance directly.
		DistToTarget = VSizeIgnoreZ( Target.Location - WGPawn.Location );
	}

	if ( DistToTarget < WGPawn.Turret.Zone1OuterRadius )
	{
	//	Log( "****Zone 1..."$DistToTarget,'NAC' );
		return KZ_ZoneOne;
	}
	else if ( DistToTarget <  WGPawn.Turret.Zone2OuterRadius )
	{
	//	Log( "****Zone 2..."$DistToTarget,'NAC' );
		return KZ_ZoneTwo;
	}
	else //  DistToTarget >=  WGPawn.Turret.Zone3OuterRadius 
	{
	//	Log( "****Zone 3..."$DistToTarget,'NAC' );
		return KZ_ZoneThree;
	}

}

//---------------------------------------------------------
//	ATPurposefulMiss
//---------------------------------------------------------
function Rotator ATPurposefulMiss( Vector ProjStart, Vector TargetLoc, gbxPawn MissTarget, optional out int bSkipDoTrace )
{
	local Vector VectToTarget, VectOffset, SuppressionVector;
	local float	 DistToTarget, TargetMovedOffset;
	local Rotator AdjustedAim;
	local EKillZone NewKillZone;
	local float SuppressionLevelAccuracyAdjustment;

	LogSelective( "ATPurposefulMiss()." );

	//if this guy is in a unit of guys, aim for the unit's centroid
	if (!MissTarget.Controller.bIsHumanPlayer)
	{
		TargetLoc = MissTarget.MyUnit.GetUnitCentroid();
	}
	
	SuppressionLevelAccuracyAdjustment = WeapDEPak88_( TheWeapon ).Spotter.MyUnit.MyUnitController.GetSuppressionLevelAnalog()* 20;  //get the suppression level of the Spotter to effect the accuracy of the gun

	// Target is the same one we shot at last time..
	if (MissTarget == PrevTarget)
	{
		TargetMovedOffset = VSizeIgnoreZ(TargetLoc - LastTargetLoc);
		++TimesShotAt;	
	}
	else
	{
		TimesShotAt = 1;
		WeapDEPAK88_(WGPawn.Turret).NumShotsSoFar = -1;
		PrevTarget = MissTarget;
		TargetMovedOffset = 0.0;
	}


	LastTargetLoc = TargetLoc;
	VectToTarget = TargetLoc - WGPawn.Location;
	AdjustedAim = Rotator(VectToTarget);
	DistToTarget = VSizeIgnoreZ( VectToTarget );

	NewKillZone = CalcKillZone(DistToTarget);
	
	if (TargetMovedOffset != 0.0)
	{
		if (NewKillZone == KZ_ZoneThree)
			TargetMovedOffset = TargetMovedOffset/10;
		else if (NewKillZone == KZ_ZoneTwo)
			TargetMovedOffset = TargetMovedOffset/30;
		else if (NewKillZone == KZ_ZoneOne)
			TargetMovedOffset = TargetMovedOffset/1000;  //it will almost always hit you if you are in zone 1

	}
	if (NewKillZone == KZ_ZoneThree)		//if a target has been spotted and is in KZ_ZoneThree he is killed on the 3rd shot
	{
		switch (TimesShotAt) 
		{
			case 1:
				//	log("****SHOT AT 1 TIME!!!! KZ3",'NAC');
					MyMind.ApplyAccuracy(AdjustedAim , 250+SuppressionLevelAccuracyAdjustment + TargetMovedOffset);
					return AdjustedAim;
			case 2:
		//		log("****SHOT AT 2 TIMES!!!! KZ3",'NAC');
					MyMind.ApplyAccuracy(AdjustedAim , 220+SuppressionLevelAccuracyAdjustment + TargetMovedOffset);
					return AdjustedAim;
			case 3:
			//	log("****SHOT AT 3 TIMES!!!! KZ3",'NAC');
					MyMind.ApplyAccuracy(AdjustedAim , 220+SuppressionLevelAccuracyAdjustment + TargetMovedOffset);
					return AdjustedAim;
			case 4:
			//	log("****SHOT AT 4 TIMES, DIE!!!! KZ3",'NAC');
				SuppressionVector.Z = SuppressionLevelAccuracyAdjustment - 160.0 + TargetMovedOffset;
				AdjustedAim = Rotator( (TargetLoc + SuppressionVector) - WGPawn.Location );
				return AdjustedAim;

			default:
				SuppressionVector.Z = SuppressionLevelAccuracyAdjustment - 160.0 + TargetMovedOffset;
			//	log("****SHOT AT 4+ TIMES, DIE !!!! KZ3",'NAC');
				AdjustedAim = Rotator( (TargetLoc + SuppressionVector) - WGPawn.Location );
				return AdjustedAim;
		}
	} //end KZ_ZoneThree

	else if (NewKillZone == KZ_ZoneTwo)	//if a target has been spotted and is in KZ_ZoneTwo he is killed on the 2nd shot
	{
		switch (TimesShotAt)
		{
			case 1:
	//				log("****SHOT AT 1 TIMES!!!! KZ2",'NAC');
					MyMind.ApplyAccuracy(AdjustedAim , 220+SuppressionLevelAccuracyAdjustment + TargetMovedOffset);
					return AdjustedAim;
			case 2:
			//	log("****SHOT AT 2 TIMES!!!! KZ2",'NAC');
					MyMind.ApplyAccuracy(AdjustedAim , 220+SuppressionLevelAccuracyAdjustment + TargetMovedOffset);
					return AdjustedAim;

			case 3:
				SuppressionVector.Z = SuppressionLevelAccuracyAdjustment - 175.0;
			//	log("****SHOT AT 3 TIMES, DIE!!!! KZ2",'NAC');
				AdjustedAim = Rotator( (TargetLoc + SuppressionVector) - WGPawn.Location );
				return AdjustedAim;
			default:
				SuppressionVector.Z = SuppressionLevelAccuracyAdjustment - 175.0;
			//	log("****SHOT AT 3+ TIMES, DIE!!!! KZ2",'NAC');
				AdjustedAim = Rotator( (TargetLoc + SuppressionVector) - WGPawn.Location );
				return AdjustedAim;
		}

	}

	else if (NewKillZone == KZ_ZoneOne)	//if a target has been spotted and is in KZ_ZoneOne he is killed on the 1st shot
	{
		if (TimesShotAt <= 1)
		{
			//	log("****SHOT AT 1 TIMES!!!! KZ1",'NAC');
			MyMind.ApplyAccuracy(AdjustedAim , 220+SuppressionLevelAccuracyAdjustment + TargetMovedOffset);
			return AdjustedAim;
		}
		else
		{
			SuppressionVector.Z = SuppressionLevelAccuracyAdjustment - 200.0;
		//	log("****SHOT AT 1+ TIMES, DIE!!!! KZ2",'NAC');
		        AdjustedAim = Rotator( (TargetLoc + SuppressionVector) - WGPawn.Location );
		        return AdjustedAim;
		}

	}
	//VectOffset.X = RandRange(-100,100);
	//VectOffset.Y = RandRange(-100,100);
	//VectOffset.Z = RandRange(-400,200);
	
	VectToTarget = ( TargetLoc + VectOffset ) - WGPawn.Location;

	return Rotator( VectToTarget );
}

//---------------------------------------------------------
//	CloseEnoughToFire
//---------------------------------------------------------
function bool CloseEnoughToFire()
{
	local Rotator TempRot;
	local Vector ToTargetNorm, FacingVectNorm;
	local float TheDot, DistToTarget;
	if ( Target == None )
	{	
		return false;
	}
	
	if (!bTargetPointSet)
		return false;

	bTargetPointSet = false;   //Clear out this flag...
	ToTargetNorm = Normal( MyMind.FacingVector - TheWeapon.Location );
	TempRot = WeapDEPak88_( TheWeapon ).GetFireRotation();
	FacingVectNorm = Vector( TempRot );
	TheDot = FacingVectNorm dot ToTargetNorm;
	DistToTarget = VSize( Target.Location - TheWeapon.Location );
	//Log( "CloseEnoughToFire: TheDot: "$TheDot,'NAC' );

	return ( TheDot >= 0.99 );//&& DistToTarget <= WeapDEPak36_( TheWeapon ).MaxFiringDist );
}


//=========================================================
//	State GunningTurret
//=========================================================
state GunningTurret
{	
	//---------------------------------------------------------
	//	BeginState (GunningTurret)
	//---------------------------------------------------------
	function BeginState()
	{
		Super.BeginState();
		MyMind.SetFacingPolicy( FACE_Vector );
		SetTimer(TIMER_DURATION, true);
	}	


	//---------------------------------------------------------
	//	TargetOutOfView (GunningTurret)
	//---------------------------------------------------------
	function bool TargetOutOfView()
	{
		local float TheDot;
		local Vector SeeLoc, SuppressLoc, FailLoc, StartPos;
		local int IsHeadShot;

		if ( Target == None )
		{
			PrevTarget = None;
			TimesShotAt = 1;
			return false;
		}

		TheDot = Normal( MyMind.FacingVector - TheWeapon.Location ) dot Vector( TheWeapon.Rotation );

	//	Log( "**TargetOutOfView: TheDot: "$TheDot $" MyMind:" $MyMind $" BARREL_01:"$ TheWeapon.GetBoneCoords('Barrel_01').origin  $ " TARGET:" $Target $" TARGETLOCATION:"$Target.Location,'NAC');

		StartPos = TheWeapon.GetBoneCoords('Barrel_01').origin;
		if (MyMind.CanSeeOrSuppressFromPoint( Target, TheWeapon.GetMuzzleLocationWorld() , SeeLoc, IsHeadShot, SuppressLoc, FailLoc, 1 ) && SeeLoc != Vect(0,0,0))
		//if ( MyMind.CanSeeOrSuppressFromPoint( Target, StartPos , SeeLoc, IsHeadShot, SuppressLoc, FailLoc, 1 ) && SeeLoc != Vect(0,0,0))
			return false;
		else
			return true;
	}
	//---------------------------------------------------------
	//	CloseEnoughToFire (GunningTurret)
	//---------------------------------------------------------
	function bool CloseEnoughToFire()
	{
		local Rotator TempRot;
		local Vector ToTargetNorm, FacingVectNorm;
		local float TheDot;

		if ( Target == None )
		{	
			return false;
		}

		//if (!bTargetPointSet){
		//	return false;
		//}
		if (!bOKToFire)
			return false;
		
		//bTargetPointSet = false;   //Clear out this flag...

		ToTargetNorm = Normal( MyMind.FacingVector - TheWeapon.Location );
		TempRot = WeapDEPak88_( TheWeapon ).GetFireRotation();

		FacingVectNorm = Vector( TempRot );
		TheDot = FacingVectNorm dot ToTargetNorm;
		
		//log("*****************THE DOT:" $TheDot,'NAC');
		
		if(WeapDEPAK88_(WGPawn.Turret).NumShotsSoFar < 0)
		{
			++WeapDEPAK88_(WGPawn.Turret).NumShotsSoFar;
			return false;
		}
		++WeapDEPAK88_(WGPawn.Turret).NumShotsSoFar;

		return ( TheDot >= 0.99 );
	}

	//---------------------------------------------------------
	//	ApproveShot (GunningTurret)
	//---------------------------------------------------------
	function bool ApproveShot( Rotator AimRotator )
	{
		if (CloseEnoughToFire())
		{
			return true;
		}
		return false;
	}


//-----------------------------------------
Begin:		// state GunningTurret
//-----------------------------------------
	
		
	if ( TargetOutOfView() )
	{
		WGPawn.StopFiringWeapon();
		NotifyTargetFailureMind( FAIL_NoVantage, None );		
	}

	else if(Target == Level.GetLocalPlayerController().Pawn )  //if we are shooting at the player, he is close enough to fire at, and we've given him time to get up if shot at before, ok the shot
	{
		//log("**************PLAYER SHOT AT TIME DIFF:"$(Level.TimeSeconds - WeapDEPAK88_( TheWeapon ).PlayerHitTimer),'NAC');
		//if( CloseEnoughToFire() && ((Level.TimeSeconds - WeapDEPAK88_( TheWeapon ).PlayerHitTimer) > 20.0))//&& WeapDEPAK88_( TheWeapon ).bGunIsLoaded )
		//{
		if(WeapDEPAK88_( TheWeapon ).OKToFire() && CloseEnoughToFire())
		{
			WeapDEPAK88_( TheWeapon ).SetTargetActor(MyMind.TargetQueue[ MyMind.ndxEnemyInQueue ].Target);
			Target =MyMind.TargetQueue[ MyMind.ndxEnemyInQueue ].Target;
			WGPawn.StartFiringWeapon();		
			WeapDEPAK88_( TheWeapon ).bGunIsLoaded = false;
		}	
	}
	else if (CloseEnoughToFire())
	{
		WeapDEPAK88_( TheWeapon ).SetTargetActor(MyMind.TargetQueue[ MyMind.ndxEnemyInQueue ].Target);
		Target =MyMind.TargetQueue[ MyMind.ndxEnemyInQueue ].Target;
		WGPawn.StartFiringWeapon();		
		WeapDEPAK88_( TheWeapon ).bGunIsLoaded = false;
	}
	else if (Target != None && !bTargetPointSet)  //we have a target and want to makes sure that actor is set, but we have not set a target point yet.
	{
		WeapDEPAK88_( TheWeapon ).SetTargetActor(MyMind.TargetQueue[ MyMind.ndxEnemyInQueue ].Target);
	}
	else
	{
		WGPawn.StopFiringWeapon();
	}	
	
	Sleep( 1.0 );
	Goto( 'Begin' );
}

//=========================================================
//	State LoadingTurret
//=========================================================
state LoadingTurret
{
	// This state essentially does nothing, because the loader
	// never actually has to fire the gun.
}

state Exposed
{
Begin:
		//do nothing
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	MyLogSelectName="FCPAK88"
	TIMER_DURATION=0.75
	TankZAdjust=Vect(0,0,40)
	bDirectShot = false
	bTargetPointSet = false;
	TimesShotAt = 0;


}