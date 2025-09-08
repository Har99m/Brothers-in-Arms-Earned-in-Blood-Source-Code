//=============================================================================
// gbxSVehicle
// karma physics subclass of vehicle, including networking support
//=============================================================================

class gbxSVehicle extends gbxVehicle
	native
	abstract;

cpptext
{
#ifdef WITH_KARMA
	// Actor interface.
	virtual void PostBeginPlay();
	virtual void Destroy();
	virtual void PostNetReceive();
	virtual void PostNetReceiveLocation();
    virtual void PostEditChange();
	virtual void setPhysics(BYTE NewPhysics, AActor *NewFloor, FVector NewFloorV);
	virtual void TickSimulated( FLOAT DeltaSeconds );
	virtual void TickAuthoritative( FLOAT DeltaSeconds );
	virtual UBOOL Tick(FLOAT DeltaTime, enum ELevelTick TickType);
	virtual void physKarma(FLOAT DeltaTime);
	virtual void preContactUpdate();
	virtual void preKarmaStep(FLOAT DeltaTime);
	virtual UBOOL ReachedDestination(FVector Dir, UActorLite* GoalActor);
	virtual void ClaimUnClaimNavPoints(void);

	// SVehicle interface.
	virtual void UpdateVehicle(FLOAT DeltaTime);
	virtual void KTermSVehicleDynamics();
#endif

}

var () editinline export	array<SVehicleWheel>		Wheels; // Wheel data

var	const bool			bVehicleOnGround; // OUTPUT: True if _any_ SVehicleWheel is currently touching the ground (ignores contacts with chassis etc)

//// PHYSICS ////
var () float	VehicleMass;
var () float	FlipTorque, FlipTime;
var float FlipScale, FlipTimeLeft;
var vector FlipAxis;
var float LastCheckUpsideDownTime;

var()	float	FTScale;

var		VehicleKarmaWakeTrigger KarmaWakeTrigger;
var		float	KarmaSleepTime;  // time when this Karma actor should change to PHYS_None


//// PROXIMITY VIEWSHAKE ////
var()				float			ViewShakeRadius; // Distance from vehicle origin that view starts to shake.
var()				rotator			ViewShakeRotMag;
var()				float			ViewShakeRotFreq;
var()				vector			ViewShakeOffsetMag;
var()				float			ViewShakeOffsetFreq;
var					float			ViewShakeLastCheck; // Internal

// BOOLS //
var()	bool                        bEnableProximityViewShake;
var()   bool                        bOnlyViewShakeIfDriven;
var     bool                        bEjectPassengersWhenFlipped;
var		bool						bGermanTanksDontStopAtOneHealth;

//// HEADLIGHTS ////
var		float						ShadowCullDistance;
var		array<gbxHeadlightCorona>	HeadlightCorona;
var()	array<vector>				HeadlightCoronaOffset;
var()	Material					HeadlightCoronaMaterial;
var()	float						HeadlightCoronaMaxSize;
var()	bool						bUseHeadlights;
var()	float						HeadlightScaling;

var		gbxHeadlightProjector		HeadlightProjector;
var()	Material					HeadlightProjectorMaterial; // If null, do not create projector.
var()	vector						HeadlightProjectorOffset;
var()	rotator						HeadlightProjectorRotation;
var()	float						HeadlightProjectorScale;

var()	array<ActorLite> MyClaimedNavPoints;  // NavigationPoints that are currently claimed by this Tank
var()	array<ActorLite> MyBlockedNavPoints;	// NavigationPoints that the tank is currently sitting on top of (blocked for pathfinding)
var		float		fClaimNavPointTime;
var()	float		ClaimNavPointRadius;
var()	float		fForwardConeDot;			// Indicates the width of a forward-looking cone used to claim pathnodes.
var()	float		fForwardConeRadiusSquared;	// The squared-length of the forward-looking cone.


native function ClaimUnClaimNavPoints();

// Useful function for plotting data to real-time graph on screen.
native final function GraphData(string DataName, float DataValue);

// You got some new info from the server (ie. VehicleState has some new info).
event VehicleStateReceived();

// Do script car model stuff here - but DONT create/destroy anything.
native event UpdateVehicle( float DeltaTime );

// Do any general vehicle set-up when it gets spawned.
simulated function PostNetBeginPlay()
{
	local int i;

    Super.PostNetBeginPlay();

	// Make sure params are up to date.
	SVehicleUpdateParams();

	if(Level.NetMode != NM_DedicatedServer && bUseHeadlights && !(Level.bDropDetail || (Level.DetailMode == DM_Low)))
	{
		HeadlightCorona.Length = HeadlightCoronaOffset.Length;

		for(i=0; i<HeadlightCoronaOffset.Length; i++)
		{
			HeadlightCorona[i] = spawn( class'gbxHeadlightCorona', self,, Location + (HeadlightCoronaOffset[i] >> Rotation) );
			HeadlightCorona[i].SetBase(self);
			HeadlightCorona[i].SetRelativeRotation(rot(0,0,0));
			HeadlightCorona[i].Skins[0] = HeadlightCoronaMaterial;
			HeadlightCorona[i].MaxCoronaSize = HeadlightCoronaMaxSize * HeadlightScaling;
		}

		if(HeadlightProjectorMaterial != None && Level.DetailMode == DM_SuperHigh)
		{
			HeadlightProjector = spawn( class'gbxHeadlightProjector', self,, Location + (HeadlightProjectorOffset >> Rotation) );
			HeadlightProjector.SetBase(self);
			HeadlightProjector.SetRelativeRotation( HeadlightProjectorRotation );
			HeadlightProjector.ProjTexture = HeadlightProjectorMaterial;
			HeadlightProjector.SetDrawScale(HeadlightProjectorScale);
			HeadlightProjector.CullDistance	= ShadowCullDistance;
		}
	}

	if (Level.NetMode != NM_Client)
	{
		// spawn the Karma Wake Up Trigger...
		KarmaWakeTrigger = spawn(class'VehicleKarmaWakeTrigger', self,, Location, Rotation);
		if (KarmaWakeTrigger != None)
		{
			KarmaWakeTrigger.MyVehicle = self;
			KarmaWakeTrigger.SetCollisionSize(VehicleCollisionRadius * 1.5, VehicleCollisionHeight);
			KarmaWakeTrigger.SetBase(self);
		}

		KarmaSleepTime = Level.TimeSeconds + 1.0f;  // go to sleep in 1.0 seconds
	}

	fClaimNavPointTime = 0.0f;
	ClaimNavPointRadius = VehicleCollisionRadius * 2.0f;
}

function JumpOffPawn() {}

// Called when a parameter of the overall articulated actor has changed (like PostEditChange)
// The script must then call KUpdateConstraintParams or Actor Karma mutators as appropriate.
simulated event SVehicleUpdateParams()
{
	local int i;

	KSetMass(VehicleMass);

	// This code just for making it easy to position coronas etc.
	if(Level.NetMode != NM_DedicatedServer)
	{
		for(i=0; i<HeadlightCorona.Length; i++)
		{
			HeadlightCorona[i].SetBase(None);
			HeadlightCorona[i].SetLocation( Location + (HeadlightCoronaOffset[i] >> Rotation) );
			HeadlightCorona[i].SetBase(self);
			HeadlightCorona[i].Skins[0] = HeadlightCoronaMaterial;
			HeadlightCorona[i].MaxCoronaSize = HeadlightCoronaMaxSize * HeadlightScaling;
		}

		if(HeadlightProjector != None)
		{
			HeadlightProjector.SetBase(None);
			HeadlightProjector.SetLocation( Location + (HeadlightProjectorOffset >> Rotation) );
			HeadlightProjector.SetBase(self);
			HeadlightProjector.SetRelativeRotation( HeadlightProjectorRotation );
			HeadlightProjector.ProjTexture = HeadlightProjectorMaterial;
			HeadlightProjector.SetDrawScale(HeadlightProjectorScale);
		}
	}
}

// The pawn Driver has tried to take control of this vehicle
function bool TryToDrive(Pawn P)
{
	if (FlipTimeLeft > 0)
		return false;

	if (NeedsFlip())
	{
		Flip(vector(P.Rotation), 1);
		return false;
	}

	return super.TryToDrive(P);
}

function Flip(vector HitNormal, float ForceScale)
{
	if (!bCanFlip)
		return;

	FlipTimeLeft = FlipTime;
	FlipScale = ForceScale;
	FlipAxis = HitNormal;
	FlipAxis.Z = 0;
//jlb	enable('Tick');
}

simulated function KApplyForce(out vector Force, out vector Torque)
{
	local float torqueScale;
	local vector worldUp, torqueAxis;

	Super.KApplyForce(Force, Torque);

	if (FlipTimeLeft <= 0)
		return;

	worldUp = vect(0, 0, 1) >> Rotation;

	torqueAxis = Normal(FlipAxis Cross worldUp);

	// Torque scaled by how far over we are.
	// This will be between 0 and PI - so convert to between 0 and 1.
	torqueScale = Acos(worldUp Dot vect(0, 0, 1))/3.1416;

	Torque = FlipScale * FlipTorque * torqueScale * torqueAxis;
}

simulated function Tick(float deltaTime)
{
	local int index;

	Super.Tick(deltaTime);

	if (FlipTimeLeft > 0)
	{
		KWake();
		FlipTimeLeft -= deltaTime;
//jlb		if (FlipTimeLeft <= 0 && !bDriving)
//jlb			disable('Tick');
	}

	if (fClaimNavPointTime <= Level.TimeSeconds)
	{
		fClaimNavPointTime = Level.TimeSeconds + 0.5f;

		ClaimUnClaimNavPoints();
	}

	if (KarmaWakeTrigger != None)
	{
		for (index = (KarmaWakeTrigger.touchers.Length-1); index >= 0 ; index--)
		{
			if (VSize(KarmaWakeTrigger.touchers[index].Location - Location) < (VehicleCollisionRadius * 3.0))
			{
				if (KarmaSleepTime < 0)  // is the vehicle already asleep?
				{
					SetPhysics(PHYS_Karma);
					KWake();  // wake it up
				}

				// keep extending the karam sleep time while something that touched the trigger is still near me
				KarmaSleepTime = Level.TimeSeconds + 1.0f;  // go to sleep in 1.0 seconds
			}
			else
			{
				KarmaWakeTrigger.touchers.Remove(index, 1);
			}
		}
	}

	if ((VSize(Velocity) > 50.0) || (abs(Throttle) > 0.01f) || (abs(Steering) > 0.01f))
	{
		if (Physics != PHYS_Karma)  // is the vehicle already asleep?
		{
			SetPhysics(PHYS_Karma);
			KWake();  // wake it up
		}

		KarmaSleepTime = Level.TimeSeconds + 1.0f;  // as long as the vehicle is moving, keep it simulating
	}

	if ((KarmaSleepTime > 0.0f) && (KarmaSleepTime < Level.TimeSeconds))
	{
		SetPhysics(PHYS_None);  // put Karma to sleep

		KarmaSleepTime = -1.0;
	}
}

simulated function Destroyed()
{
	local int i;

	// unclaim any claimed NavigationPoints...
	for (i = 0; i < MyClaimedNavPoints.Length; i++)
	{
		if (MyClaimedNavPoints[i].bIsNavigationPoint)
			NavigationPoint(MyClaimedNavPoints[i]).Claimant = None;
		else if (MyClaimedNavPoints[i].bIsNavigationPointLite)
			NavigationPointLite(MyClaimedNavPoints[i]).Claimant = None;
	}

	// unblock any blocked NavigationPoints...
	for (i = 0; i < MyBlockedNavPoints.Length; i++)
	{
		if (MyBlockedNavPoints[i].bIsNavigationPoint)
			NavigationPoint(MyBlockedNavPoints[i]).bVehicleBlocked = false;
		else if (MyBlockedNavPoints[i].bIsNavigationPointLite)
			NavigationPointLite(MyBlockedNavPoints[i]).bVehicleBlocked = false;
	}

	if (KarmaWakeTrigger != None)
		KarmaWakeTrigger.Destroy();

    // Destroy the effects
	if(Level.NetMode != NM_DedicatedServer)
	{
		for(i=0;i<HeadlightCorona.Length;i++)
			HeadlightCorona[i].Destroy();
		HeadlightCorona.Length = 0;

		if(HeadlightProjector != None)
			HeadlightProjector.Destroy();
	}

	TriggerEvent(Event, self, None);

	super.Destroyed();
}

function bool HasBeenFiredAtByAT( gbxPawn Attacker, gbxWeapon AttackingWeapon )
{
	return bHasBeenFiredAtByAT;
}

function SetFiredAtByAT( gbxPawn Attacker, gbxWeapon AttackingWeapon )
{
	bHasBeenFiredAtByAT = true;
}

function GrenadeHasBeenPlanted(Pawn GrenadePlanter)
{
	// tell the controller that the grenade has been planted...
	if (gbxAIController(Controller) != None)
	{
		gbxAIController(Controller).GrenadeHasBeenPlanted(GrenadePlanter);
	}
}

function vector	GetCollisionExtent()
{
	local vector Extent;

	Extent = VehicleCollisionRadius * vect(1,1,0);
	Extent.Z = VehicleCollisionHeight;
	return Extent;
}

event PawnUnClaimNavPoint( gbxPawn OtherPawn )  // needed by native code
{
	OtherPawn.UnClaimNavPoint();  // unclaim this Pawn's claimed NavPoint
}

event ControllerCoverPointStolen( gbxAIController OtherController, ActorLite Nav )  // needed by native code
{
	OtherController.CoverPointStolen( Nav );
}

simulated function Died(Controller Killer, class<DamageType> damageType, vector HitLocation)
{
	local int i;
	local Pawn NavPointClaimant;
	local float distance;

	// unclaim any claimed navigation points that are outside the VehilceCollisionRadius of the tank...
	// (the tank still claims the navigation points that sit directly underneath it)
	for (i = MyClaimedNavPoints.Length-1; i >= 0; i--)
	{
		NavPointClaimant = None;
		if (MyClaimedNavPoints[i].bIsNavigationPoint)
			NavPointClaimant = NavigationPoint(MyClaimedNavPoints[i]).Claimant;
		else if (MyClaimedNavPoints[i].bIsNavigationPointLite)
			NavPointClaimant = NavigationPointLite(MyClaimedNavPoints[i]).Claimant;

		if (NavPointClaimant == self)
		{
			if (MyClaimedNavPoints[i].bIsNavigationPoint)
				distance = VSize(NavigationPoint(MyClaimedNavPoints[i]).Location - Location);
			else if (MyClaimedNavPoints[i].bIsNavigationPointLite)
				distance = VSize(NavigationPointLite(MyClaimedNavPoints[i]).Location - Location);

			if (distance > (VehicleCollisionRadius * 1.2f))  // add a 20% fudge factor to VehicleCollisionRadius
			{
				if (MyClaimedNavPoints[i].bIsNavigationPoint)
					NavigationPoint(MyClaimedNavPoints[i]).Claimant = None;
				else if (MyClaimedNavPoints[i].bIsNavigationPointLite)
					NavigationPointLite(MyClaimedNavPoints[i]).Claimant = None;

				MyClaimedNavPoints.Remove(i, 1);
			}
		}
	}

	super.Died(Killer, damageType, HitLocation);
}

// Includes properties from KActor
defaultproperties
{
	VehicleMass=1.0
    Physics=PHYS_Karma
	bEdShouldSnap=True
	bStatic=False
	bShadowCast=False
	bCollideActors=True
	bCollideWorld=False
    bProjTarget=True
	bBlockActors=True
	bBlockNonZeroExtentTraces=True
	bBlockZeroExtentTraces=True
	bWorldGeometry=False
	bBlockKarma=True
	bAcceptsProjectors=True
	bCanBeBaseForPawns=True
	bAlwaysRelevant=false
	RemoteRole=ROLE_SimulatedProxy
	bNetInitialRotation=True
	bSpecialCalcView=True
//jlb	bDramaticLighting=True
	FTScale=0.03
	FlipTorque=300
	FlipTime=2

	// this needs to be true to collide with AI Pawns
	bCollideSkeletalMesh=true

	ShadowCullDistance=1500.0

	fForwardConeDot=0.95
	fForwardConeRadiusSquared=1000000.0
}
