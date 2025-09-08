//=============================================================================
// Base class for all grenades
//=============================================================================
class gbxGrenade extends gbxExplosive;

#exec OBJ LOAD FILE=..\staticmesh\s_npc_weapon_us.usx

var name		AttachTagName;			// name of tag to query for the attachment point of the grenade

var bool		bHitGround;
var bool		bCanHitOwner;
var bool		bHitWater;
var bool		bDoLobCalc;
var Pawn		ClaimedByPawn;
var Pawn		AttachedToPawn;
var Pawn		PreviousAttachedToPawn;
var Cue			ImpactSoundCue;
var String		ImpactSoundCueName;
var Cue			WaterImpactSoundCue;
var String      WaterImpactSoundCueName;
var Vector		ThrowVector;

var float		MessageInterval;		// how often to tell tell pawns about me
var float		MaxThrowStrength;  // Maximum strength grenade can be thrown with
var float		MinThrowStrength; // Minimum strength grenade can be thrown with
var float		MaxStrengthPitch; // When not auto-calculating a lob, this is the view pitch the player must have (relative to the horizon) to achieve maximum throw strength
var float		MaxLobHeight;	// Maximum height allowed to apply to grenade toss
var float		MinLobHeight;   // Minimum height allowed to apply to grenade toss
var float		IndoorLobHeight; // A uniform lob height when throwing indoors
var float		MaxTargetRange;	// Maximum distance grenade can be thrown
var float		CeilingAdjust;	// Number of units (positive) to adjust down from ceiling when calculating lob apex
var float		GravityFactor;	// Adjust gravity used in calculating lob vector
var float		MaxWallHeight;	// First person tosses will throw over walls, if the distance from the inteaded target to the top of the wall is shorter than this number of units
var float		MaxWindowHeight; // Consider the short wall a window if there is geometry above the "wall" within this number of units
var	float		WallAngleThreshold; // Threshold that the Z component of a HitNormal
var float		NextGrenadeBounceSoundTime;
var float		LastTickTime;	// Keep track of tick
var Range		WallHeightAdjust;	// If adjusting the lob to go over a wall, adjust new target z by this number of units
var float		ScaleDistanceCheckUpdate;  // Keep track of time for checking grenade distance from player.
var float		ScaleDistanceModifier; // Rate of grenade scaling when thrown, based on distance from player.

const SCALE_GROW_LIMIT=1.5;
const SCALE_DISTANCE_CHECK_TIME=0.1f;
const GRENADE_BOUNCE_SOUND_INTERVAL=0.15;



replication
{
	reliable if( bNetDirty && (Role==ROLE_Authority) )
        AttachedToPawn, PreviousAttachedToPawn;
}

simulated event Destroyed()
{
	local int				i;
	local gbxPawn			aPawn;
	local gbxAIController	aController;
	local IGbxPawnList		PawnList;

	PawnList = Level.GetPawnList();
	if (PawnList != None)
	{
		i = gbxPawnList( PawnList ).GetGbxPawn( None, 0, aPawn );
		while( i != -1 )
		{
			if ((aPawn != None) && !aPawn.IsHumanControlled())
			{
				aController = gbxAIController(aPawn.Controller);

				if (aController != None)
				{
					aController.CleanUpGrenade( self );
				}
			}

			i = gbxPawnList( PawnList ).GetGbxPawn( None, i, aPawn );
		}
	}
	
	Super.Destroyed();
}

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();

	RealFuseTime = RandRange(FuseTimeMin, FuseTimeMax);
	
	MaxSpeed = 1000;
	RandSpin(50000);
	bCanHitOwner = False;
}

simulated function PostNetBeginPlay()
{
	LastTickTime = Level.UniversalTimeSeconds;
	Super.PostNetBeginPlay();
	SetStaticMesh(StaticMesh(DynamicLoadObject("s_npc_weapon_us.us_grenade", class'StaticMesh')));
}

simulated function BeginPlay()
{
	if ( (Level.DetailMode != DM_Low) && !Level.bDropDetail )
		SmokeRate = 0.03;
	else
		SmokeRate = 0.15;
}

simulated function PhysicsVolumeChange( PhysicsVolume NewVolume )
{	
	if ( !NewVolume.bWaterVolume )
		return;

	bHitWater = True;


	Spawn(class'WaterSplashSmall',,,,rot(16384,0,0));			//-BB

	if( WaterImpactSoundCue == None )
	{
		WaterImpactSoundCue = LoadSound( WaterImpactSoundCueName );
	}

	PlayOwnedSoundCue( WaterImpactSoundCue,SLOT_Interact,,,,,true );

	Velocity=0.6*Velocity;


}

simulated function StartFuse()
{
	SetTimer(MessageInterval, true);
}

function ThrowGrenadeSP( optional Vector nThrowVector )
{	
	if( AttachedToPawn != None )
	{
//		AttachedToPawn.DetachFromBone( self );

		if (Role==ROLE_Authority)
		{
			if( AttachedToPawn.IsFirstPerson() )
			{
				if( gbxWeapon(Instigator.Weapon).bThrowGrenadeLeftHanded )
				{				
					SetLocation( Instigator.Location + Instigator.EyePosition() + ( Vector( Instigator.GetViewRotation() ) >> Rot(0,49152,0) ) * 16.0 );
				}
				else
				{
					SetLocation( Instigator.Location + Instigator.EyePosition() + ( Vector( Instigator.GetViewRotation() ) >> Rot(0,16384,0) ) * 16.0 );
				}

				SetRotation( AttachedToPawn.GetViewRotation() );
			}
		}

		// Reset the physics
		SetCollision( true, false, false );
		bCollideWorld=true;
		bBounce=true;
		SetPhysics( PHYS_Falling );

		// Remember who we were attached to
		PreviousAttachedToPawn = AttachedToPawn;
		AttachedToPawn = None;
	}

	if( nThrowVector != Vect(0,0,0) )
		ThrowVector = nThrowVector;

	if( ThrowVector == Vect(0,0,0) )
		SetFirstPersonThrowVector();
	
	Velocity = ThrowVector;
	//Log(name$".ThrowGrenade( "$nThrowVector$" ) - "$AttachedToPawn$" - "$PreviousAttachedToPawn$" - "$ThrowVector$" - "$Velocity$" - "$bHidden$" - "$StaticMesh);

//	bReplicateMovement = true;
	bUpdateSimulatedPosition = true;
}

function ThrowGrenadeMP( optional Vector nThrowVector )
{
	local gbxGrenade actualGrenade;
	local Vector throwFromLocation;
		
	if( AttachedToPawn != None )
	{
//		AttachedToPawn.DetachFromBone( self );

		if (Role==ROLE_Authority)
		{
			if( AttachedToPawn.IsFirstPerson() )
			{
				if( gbxWeapon(AttachedToPawn.Weapon).bThrowGrenadeLeftHanded )
				{
					throwFromLocation = AttachedToPawn.Location + AttachedToPawn.EyePosition() + ( Vector( AttachedToPawn.GetViewRotation() ) >> Rot(0,49152,0) ) * 16.0;
				}
				else
				{
					throwFromLocation = AttachedToPawn.Location + AttachedToPawn.EyePosition() + ( Vector( AttachedToPawn.GetViewRotation() ) >> Rot(0,16384,0) ) * 16.0;
				}
			}
			else
			{
				throwFromLocation = AttachedToPawn.Location + AttachedToPawn.EyePosition();
			}
		}
		// GBX:PAD: This was old single player grenade code that the MP guys grabbed when they split off from the
		// single player grenade system that was broken for them.  However, in talking to Steve and Jimmy, there is
		// no technical reason the new single player code shouldn't work, so I've put that in above.
/*
		if (Role==ROLE_Authority)
		{
			if( AttachedToPawn.IsFirstPerson() )
			{
				throwFromLocation = AttachedToPawn.Weapon.GetAttachmentTagWorldCoords( AttachTagName ).Origin;
			}
			else
			{
				throwFromLocation = AttachedToPawn.Location + AttachedToPawn.EyePosition();
			}
		}
*/

		// Reset the physics
		SetCollision( true, false, false );
		bCollideWorld=true;
		bBounce=true;
		SetPhysics( PHYS_Falling );

		// Remember who we were attached to
		// This must be done before calling SetFirstPersonThrowVector!
		PreviousAttachedToPawn = AttachedToPawn;
		AttachedToPawn = None;

		actualGrenade = Spawn(Class, owner,,throwFromLocation);
		
		// If the grenade fails to spawn, then try one more time, moving the spawn point back a little
		if (actualGrenade == None)
		{
			if( nThrowVector != Vect(0,0,0) )
				ThrowVector = nThrowVector;

			if( ThrowVector == Vect(0,0,0) )
				SetFirstPersonThrowVector();

			log("Failed to spawn grenade.  Trying secondary spawn.", 'CRG');
			// Try to spawn back a few units
			actualGrenade = Spawn(Class, owner,,throwFromLocation - 50.0f * Normal(ThrowVector));
		}


		if (actualGrenade != None)
		{
			actualGrenade.PreviousAttachedToPawn = PreviousAttachedToPawn;
			actualGrenade.StartFuse();
			actualGrenade.ElapsedFuseTime = ElapsedFuseTime;
			actualGrenade.RealFuseTime = RealFuseTime;
		}
		else // Was unable to spawn the grenade.  Give it back
		{
			log("Failed to spawn grenade, credit back 1 to player", 'CRG');
			gbxUsableItem(gbxPawn(Instigator).SecondaryWeapon).NumCopies += 1;
		}

	}
	else
	{
		actualGrenade = self;
	}

	if( nThrowVector != Vect(0,0,0) )
		ThrowVector = nThrowVector;

	if( ThrowVector == Vect(0,0,0) )
		SetFirstPersonThrowVector();
			
	actualGrenade.ThrowVector = ThrowVector;
	actualGrenade.Velocity = ThrowVector;

	//bReplicateMovement = true;
	bUpdateSimulatedPosition = true;
	
	if(actualGrenade != self)
	{
		destroy();
	}
}

function ThrowGrenade( optional Vector nThrowVector )
{	
	if (Level.NetMode == NM_StandAlone)
	{
		ThrowGrenadeSP( nThrowVector );
	}
	else
	{
		ThrowGrenadeMP( nThrowVector );
	}
}

simulated function SetFirstPersonThrowVector()
{
	local vector WallTestHitLocation, WallTestHitNormal, WallTestVector, HitLocation, HitNormal, StartTrace, EndTrace, nThrowVector, ViewRotation;
	local Rotator ViewRotator;
	local float HitDistance, LobTime, WallAdjust, DistAtten, LobHeightAtten;
	local Actor HitActor;
	local bool bWallDetection, bDoLobCalc;
	local int i, ViewPitchScale;
		
	bWallDetection = false;

	if( bDoLobCalc )
	{
		bWallDetection = true;
	}

	// Get the point that the player is looking at
	ViewRotator = PreviousAttachedToPawn.GetViewRotation();
	ViewRotation = Vector( ViewRotator );
	StartTrace = PreviousAttachedToPawn.Location + PreviousAttachedToPawn.EyePosition();
	EndTrace = Location + (ViewRotation * MaxTargetRange);
	
	HitActor = Trace( HitLocation, HitNormal, EndTrace, StartTrace, true );
	HitDistance =  VSize( HitLocation - Location );
	
	Log( "****SJP: Threw Grenade.  HitActor is '"$HitActor$"', HitDistance = "$HitDistance, 'SJP' );
	//Spawn( class'gbxEffects.gbxDebugShape',,,HitLocation );
	
	// First determine if we hit a PlayerGrenadeTargetVolume
	if( HitActor.IsA( 'PlayerGrenadeTargetVolume' ) )
	{
		if( HitDistance >= PlayerGrenadeTargetVolume( HitActor ).MinimumPlayerRange )
		{
			bWallDetection = false;
			bDoLobCalc = true;
		}
		else
		{
			// Continue the trace; we're too close.
			HitActor = Trace( HitLocation, HitNormal, EndTrace, HitLocation, true,,,,,, HitActor );
		}
	}
	
	
	if( HitLocation == vect(0,0,0) )
	{
		// Off the grid somewhere
		HitLocation = EndTrace;
	}
	else if( bWallDetection )
	{
		Log( "****SJP: HitNormal.Z = "$HitNormal.Z$"; HitActor = "$HitActor, 'SJP' );

		// If we're throwing at a short wall, cause the grenade to land on the other side of it.
		if( !HitActor.IsA('Pawn') && abs( HitNormal.Z ) < WallAngleThreshold )
		{
			for( i = 4; i > 0; i-- )
			{
				// We hit a sortof vertical surface.  Determine if it's a short wall.
				WallTestVector = HitLocation + ( vect(0,0,1) * MaxWallHeight ) - ( vect(1,1,0) * HitNormal * ( i * 12.0 ) );

				// Trace from a point that should be directly above the wall.
				Trace( WallTestHitLocation, WallTestHitNormal, WallTestVector - ( vect(0,0,1) * MaxWallHeight ), WallTestVector, false );

				Log( "*****SJP: WallTestHitNormal is "$WallTestHitNormal, 'SJP' );

				// If we hit something, and that something is above our original target
				if( WallTestHitLocation != vect(0,0,0) && WallTestHitLocation.Z > HitLocation.Z )
				{
					WallAdjust = VSize( WallTestHitLocation - ( HitLocation - ( vect(1,1,0) * HitNormal * ( i * 12.0 ) ) ) );

					// If we're within the bounds of the max wall height, we seem to have actually hit a short wall.  Adjust the HitLocation to the top of this wall
					if( WallAdjust < MaxWallHeight )
					{
						DistAtten = FMax( ComputeAttenuation( 0.85, HitDistance, MaxTargetRange, true ), 0.1 );
						HitLocation = WallTestHitLocation + vect(0,0,1) * Lerp( DistAtten, WallHeightAdjust.Min, WallHeightAdjust.Max );
						bDoLobCalc = true;
						break;
					}
				}
			}
		}
	}
	
	if( !bDoLobCalc || !CalculateLobVector( HitLocation, nThrowVector, LobTime ) )
	{
		// Calculate lob vector based on view angle.  This is +/- the horizon
		
		if( ViewRotator.pitch <= 18000 )
		{
			ViewPitchScale = Round( MaxStrengthPitch / 2 ) + Min( Round( MaxStrengthPitch / 2 ), ViewRotator.pitch );
		}
		else if( ViewRotator.pitch >= 49152 )
		{
			ViewPitchScale = Round( MaxStrengthPitch / 2 ) - Min( Round( MaxStrengthPitch / 2 ), 65536 - ViewRotator.pitch );
		}

		DistAtten = ( ViewPitchScale / MaxStrengthPitch ) * ( MaxThrowStrength - MinThrowStrength ) + MinThrowStrength;
		LobHeightAtten = ( ViewPitchScale / MaxStrengthPitch ) * (MaxLobHeight - MinLobHeight ) + MinLobHeight;
		nThrowVector = ViewRotation * DistAtten + vect(0,0,1) * LobHeightAtten;
		
		Log( "ViewRotator.pitch is "$ViewRotator.pitch$", DistAtten is "$DistAtten$", Throw vector strength is "$VSize(nThrowVector)$", Throw angle is "$(ViewPitchScale / 182.04), 'SJP' );

		if ( Instigator.HeadVolume.bWaterVolume )
		{
			bHitWater = True;
			nThrowVector *= 0.6;
		}
	}

	// Clamp the throw to the max throw strength
	nThrowVector = Normal(nThrowVector) * Min( VSize( nThrowVector ), MaxThrowStrength );

	ThrowVector = nThrowVector;
}

function bool ReverseThrowVector()
{
	if( ThrowVector == vect(0,0,0) )
		return false;

	//Log(name$"****SJP: GRENADE Old throw vector: "$ThrowVector, 'SJP');

	//ThrowVector = MirrorVectorByNormal( ThrowVector, vect(0,0,1) );
	ThrowVector = ThrowVector >> Rot(0,32768,0);

	//Log(name$"****SJP: GRENADE New throw vector: "$ThrowVector, 'SJP');

	return true;
}

simulated function Timer()
{
	local gbxMessage GrenadeMessage;

	if( ElapsedFuseTime > RealFuseTime / 2 || bHitGround )
	{
		GrenadeMessage = new( None ) class<gbxMessage>( DynamicLoadObject( "gbxAI.PerceptionGrenade", class'Class' ));
		GrenadeMessage.Sender = self;
		GrenadeMessage.bUseSenderLocation = true;
		GrenadeMessage.bHasLocation = true;
		GrenadeMessage.BroadcastRadius = DamageRadius;
		
		if( bHitGround )
		{
			GrenadeMessage.bBroadcastLOSBlocked = true;
		}	
		
		PostGBXMessage( GrenadeMessage );
	}
}

simulated function Tick(float DeltaTime)
{
	local float Delta;
	local float Dist;
	local Pawn PL;
	local PlayerController PC;

	
	// This scales the grenade up too a limit after being thrown.
	if ((AttachedToPawn == None) && (DrawScale < SCALE_GROW_LIMIT))
	{
		ScaleDistanceCheckUpdate -= DeltaTime;
		if (ScaleDistanceCheckUpdate <= 0.0f)
		{
			// get the playerpawn
			PC = Level.GetLocalPlayerController();
			if ( PC != None )
			{
				PL = PC.Pawn;
				if (PL != None)
				{
					Dist = VSize(Location - PL.location);
					if (dist < 1000.0f)
						ScaleDistanceModifier = 0.0f;
					else
						ScaleDistanceModifier = dist / 3000.0f;  
				}
			}
			ScaleDistanceCheckUpdate = SCALE_DISTANCE_CHECK_TIME;	
		}
		SetDrawScale( DrawScale + ScaleDistanceModifier * DeltaTime);
	}

	// Use Level.UniversalTimeSeconds to tick ... this will prevent the grenade from ticking in slow motion during certain situations

	Delta = Level.UniversalTimeSeconds - LastTickTime;

	//if( PreviousAttachedToPawn != None && PreviousAttachedToPawn.IsDead() )
	//	ElapsedFuseTime += Delta;
	//else
		ElapsedFuseTime += DeltaTime;

	if( ElapsedFuseTime > RealFuseTime )
	{
		Explosion(Location+Vect(0,0,1)*16);
	}

	LastTickTime = Level.UniversalTimeSeconds;

	Super.Tick( DeltaTime );
}

simulated function Landed( vector HitLocation, vector HitNormal )
{
	HitWall( HitLocation, HitNormal, None );
}

simulated function ProcessTouch( actor Other, vector HitLocation )
{
//	if ( (Other!=instigator) || bCanHitOwner )
//		Explosion(HitLocation);
	if( Other != Instigator && !Other.IsA( 'PlayerGrenadeTargetVolume' ) )
	{
		//Log(name$".ProcessTouch( "$Other$", "$HitLocation$" )");
		Velocity = vect(0,0,0);
	}
}

simulated function HitWall( vector HitLocation, vector HitNormal, actor Wall )
{
	local gbxMessage GrenadeMessage;
	local vector HitLoc, HitNorm;
	local Material FloorMat;
	local IImpactManager ImpactMgr;

	Log( "*****SJP: dot = "$(HitNormal dot vect(0,0,1))$", Speed = "$VSize(Velocity),'SJP' );
	if( HitNormal dot vect(0,0,1) > 0.7500 )
	{
		if( !bHitGround )
		{
			// Fudge the fuse if our owner is configured to do so
			if( gbxPawn(Instigator) != None && ElapsedFuseTime < RealFuseTime )
			{
				ElapsedFuseTime = FMin( RealFuseTime - gbxPawn(Instigator).HitGroundGrenadeFuseMod, ElapsedFuseTime );
			}
		}

		bHitGround = true;
	}

	bCanHitOwner = True;
	Velocity = 0.50*(( Velocity dot HitNormal ) * HitNormal * (-2.0) + Velocity);   // Reflect off Wall w/damping
	
	speed = VSize(Velocity);

	if( Level.TimeSeconds > NextGrenadeBounceSoundTime )
	{
		if ( Level.NetMode != NM_DedicatedServer )
		{
			// First get the hit material
			Trace( HitLoc, HitNorm, Location + HitNormal * -64.0,Location + HitNormal * 64.0, false,, FloorMat );
			
			ImpactMgr = class'ImpactManager'.static.GetInstance( Level.Outer, self );
			if (ImpactMgr != None)
			{		
				ImpactMgr.HandleGrenadeBounce( FloorMat, Self, bHitWater );
			}
		}

		NextGrenadeBounceSoundTime += Level.TimeSeconds + GRENADE_BOUNCE_SOUND_INTERVAL;

		// Notify nearby pawns about me
		GrenadeMessage = new( None ) class<gbxMessage>( DynamicLoadObject( "gbxAI.PerceptionGrenade", class'Class' ));
		GrenadeMessage.Sender = self;
		GrenadeMessage.bUseSenderLocation = true;
		GrenadeMessage.bHasLocation = true;
		GrenadeMessage.BroadcastRadius = DamageRadius;
		GrenadeMessage.bBroadcastLOSBlocked = false;
		PostGBXMessage( GrenadeMessage );

		RandSpin(100000);
	}

	if ( Velocity.Z > 400 )
	{
		Velocity.Z = 0.5 * (200 + Velocity.Z);
	}
	else if ( speed < 25 )
	{
		bBounce = False;
		SetPhysics(PHYS_None);
	}
}

function ServerExplosion(vector HitLocation)
{
	Explosion( HitLocation );
}

simulated function Explosion(vector HitLocation)
{
	//local gbxMessage ExplosionMsg;

	// GBX:naj - Tell the Instigator's UnitController that his grenade has exploded.
	if ( Instigator.IsA( 'gbxPawn' ) )
	{
		if ( Role == ROLE_Authority )
		{
			if ( gbxPawn( Instigator ).MyUnit != None )
			{
				gbxPawn( Instigator ).MyUnit.NotifyGrenadeExploded( Instigator );
			}
		}
	}

	/*
	if ( Level.NetMode != NM_DedicatedServer )
	{
		// GBX:naj - Suppress any units in the vicinity.
		ExplosionMsg = new( None ) class<gbxMessage>( DynamicLoadObject( "gbxAI.PerceptionGrenadeExplosion", class'Class' ));
		ExplosionMsg.Sender = self;
		ExplosionMsg.bUseSenderLocation = true;
		ExplosionMsg.bHasLocation = true;
		ExplosionMsg.BroadcastRadius = DamageRadius;
		PostGBXMessage( ExplosionMsg );
	}
	*/
	
	if ( (ExplosionDecal != None) && (Level.NetMode != NM_DedicatedServer) )
	{
		Spawn( ExplosionDecal,self,,HitLocation, Rot( 49152, 0, 0 ) ) ;
	}

	Super.Explosion( HitLocation );
}

simulated function AttachToPawn( Pawn aPawn )
{
	local Coords C;

	// Disable collision while it's attached to the pawn
	SetCollision( false, false, false );
	bCollideWorld=false;
	SetPhysics( PHYS_None );

	AttachedToPawn = aPawn;
	Instigator = aPawn;

	//Log(name$".AttachToPawn( "$aPawn$" ) - "$aPawn);
	
	if( aPawn.IsFirstPerson() )
	{
		// Attach to the middle of the player if he's in first person; can't attach to the weapon's AttachTagName because rendering borks
		aPawn.AttachToBone( self, 'Bip01' );
	}
	else
	{
		C = aPawn.GetAttachmentTagWorldCoords( AttachTagName );
		aPawn.AttachToBone( self, AttachTagName );
	}
	
//	SetRelativeLocation( vect(0,0,0) );
}

function bool IsClaimed()
{
	return AttachedToPawn != None || ClaimedByPawn != None;
}

function bool Claim( Pawn cPawn )
{
	if( !IsClaimed() )
	{
		ClaimedByPawn = cPawn;
		return true;
	}

	return false;
}

function AttachToClaimedByPawn()
{
	AttachToPawn( ClaimedByPawn );
}

function bool CalculateLobVector( vector vDest, out vector LobVector, out float LobTime )
{
	local Vector vMidPoint,OutVector;
	local Vector HitLocation, HitNormal;
	local float Gravity, distance1, distance2, time1, time2;

	// log( "*****SJP: CalculateLobVector to "$vDest$" from "$Location$". Distance is "$VSize( vDest - Location ), 'SJP' );
	
	// Mid point between ourselves and the target
	vMidPoint = Location + ( vDest - Location ) * 0.5;

	// Find the ceiling at the midpoint (if any)
	Trace( HitLocation, HitNormal, vMidPoint + ( Vect(0,0,1) * MaxLobHeight ), vMidPoint, false );

	if( HitLocation != Vect(0,0,0) )
	{
		vMidPoint = HitLocation - ( Vect(0,0,1) * CeilingAdjust );
		// vMidPoint.Z += FClamp( VSize( Location - vDest ) / MaxTargetRange, 0.0, 1.0 ) * IndoorLobHeight;
	}
	else
	{
		// We're probably outside.  Attenuate the lob height by the target distance.
		vMidPoint.Z += FClamp( VSize( Location - vDest ) / MaxTargetRange, 0.0, 1.0 ) * MaxLobHeight;
	}

	if( vMidPoint.Z < vDest.Z )
	{
		log( "****SJP: CalculateLobVector failed because the lob arc height was below the target." );
		return false;
	}

	// How high should the grenade travel to reach the apex?
	distance1 = FMax( 0.0, vMidPoint.Z - Location.Z );
	distance2 = vMidPoint.Z - vDest.Z;

	// Gravity is defined by the physics volume, and multiplied by our internal factor
	Gravity = Abs(PhysicsVolume.Gravity.Z) * GravityFactor;

	// How long will it take for the grenade to travel this distance?
	time1 = sqrt( (2.0 * distance1) / Gravity );
	time2 = sqrt( (2.0 * distance2) / Gravity );

	// Lateral velocity needed to get there in time
	OutVector = ( vDest - Location ) / ( time1 + time2 );

	// Vertical velocity needed to get there in time
	OutVector.Z = Gravity * time1;

	LobVector = OutVector;
	LobTime = time1 + time2;
	
	log( "****SJP: "$PreviousAttachedToPawn$" CalculateLobVector success!", 'SJP' );

	return true;
}

defaultproperties
{
	ExplosionDecal=class'BlastMark'
	MyDamageType=class'DamageGrenade'
	speed=1000.000000
	MaxSpeed=1500.000000
	Damage=500.000000
	DamageRadius=650.000000
	HeavyTraumaRadius=384.0
	ImpactSoundCueName="IMPACTS.GRENADE_GROUND"
	WaterImpactSoundCueName="IMPACTS.SPLASH_SMALL"

	MomentumTransfer=50000
	//Mass=050.000
	Physics=PHYS_Falling
//	StaticMesh=StaticMesh's_npc_weapon_us.us_grenade'
	DrawScale=1.00000
	AmbientGlow=64
	bBounce=True
	bFixedRotationDir=True
	DesiredRotation=(Pitch=12000,Yaw=5666,Roll=2334)
	DrawType=DT_STATICMESH

    ShakeRadius=2000.000000
	ViewRollTime=0.200000
	RollMag=20.000000
	RollRate=100.000000
	OffsetMagVertical=20.000000
	OffsetRateVertical=800.000000
	OffsetMagHorizontal=20.000000
	OffsetRateHorizontal=800.000000
	OffsetIterations=10.000000

	bBlowingUp=false

	FuseTimeMin=5.0
	FuseTimeMax=6.0
	MessageInterval=0.5

	AttachTagName=righthand_grenade_us

	IndoorLobHeight=128.0
	CeilingAdjust=128.0
	GravityFactor=0.5
	MaxLobHeight=350.0
	MinLobHeight=200.0
	MaxTargetRange=3072.0
	MaxThrowStrength=1600.0
	MinThrowStrength=500.0
	MaxWallHeight=144.0
	MaxWindowHeight=200.0
	WallAngleThreshold=0.50
	WallHeightAdjust=(Max=14.0,Min=8.0)
	MaxStrengthPitch=5462 // ~ 30 deg.
	bDoLobCalc=false
	ScaleDistanceCheckUpdate = 0.0
	ScaleDistanceModifier = 0.3
}
