class gbxWeaponPickup extends WeaponPickup
	abstract;



enum WeaponType
{
	WeaponPrimary,
	WeaponSecondary,
	WeaponTrophy,
	WeaponHidden
};

const WAIT_FOR_PICKUP_TIME = 1.0;
const DROP_CUE_PLAY_INTERVAL = 0.5;
const KARMA_ATREST_TIME = 2.0;

const MP_DROPPED_WEAPON_MIN_SECONDS_BEFORE_DISAPPEAR = 65;

var() WeaponType	m_eWeaponType;		// What active mode is the hud in now?
var() Pawn			m_aTouchPawn;		// What is the pawn we were last touching?
var() bool			bDisabled;
var bool			bInWater;
var float			m_flLastOwned;

var float			NextDropCuePlayTime;
var Cue				DropCue;
var String			DropCueName;
var Cue				DropWaterCue;
var String			DropWaterCueName;
var float			AtRestStartTime;

simulated function PreBeginPlay()
{
	Super.PreBeginPlay();

	if (Level.NetMode != NM_Standalone)
	{
		SetCollisionSize(10.0f, CollisionHeight);
	}
}

simulated function PostLoadGame()
{
	Super.PostLoadGame();

	// It's a bit silly, but if this weapon was placed by the mapper, we need to adjust the collision size back up
	// so that the player can pick it up easily.  This is silly because we're essentially shrinking this thing, then
	// re-expanding it in single player map placed drops.
	SetCollisionSize(default.CollisionRadius, CollisionHeight);
}

/* CheckIfPickupValid()
	Verify that this item can actually be picked up
*/
function bool CheckIfPickupValid( Pawn Other )
{
	local Weapon	aWeapon;  //NAC added 
	local int		nCount;
	local Inventory	anInv;

	if ((m_flLastOwned + WAIT_FOR_PICKUP_TIME) > Level.TimeSeconds)
		return false;

	// SJP: We allow pickup if you've already got the weapon (for more ammo)
	if ( Weapon(Other.FindInventoryType(InventoryType) ) != none )
	{
		//// NAC: If we have full ammo, don't pick it up
		aWeapon = Weapon(Other.FindInventoryType(InventoryType) );
		if (aWeapon.Ammo[0].AmmoAmount == aWeapon.Ammo[0].MaxAmmo)
			return false;
		return true;
	}

	if (m_eWeaponType == WeaponPrimary)
	{
		nCount = 0;
		anInv = Other.Inventory;
		while (anInv != None)
		{
			if (gbxWeapon(anInv) != None)
				if (gbxWeapon(anInv).m_eWeaponType == WeaponPrimary)
					nCount++;
			anInv = anInv.Inventory;
		}
//		aWeapon = Other.Inventory.NextWeapon( None, Other.Weapon );
//		if ((m_eWeaponType == WeaponPrimary) && ((aWeapon != None) && (Other.Weapon != None)))
//			return false;
		if (nCount >= 2)
			return false;
	}

	if (m_eWeaponType == WeaponTrophy)
		return false;

	return true;
}

/* SJP - this override broke WeaponStay in a bad way
function StartSleeping()
{
    GotoState('Sleeping');
}
*/

event KVelDropBelow()
{
	AtRestStartTime = Level.TimeSeconds;	
}

event KImpact( actor other, vector pos, vector impactVel, vector impactNorm )
{
	Super.KImpact( other, pos, impactVel, impactNorm );

	// Log( "****SJP: "$Name: BIA15_PC $":Kimpact() actor = "$other$", pos = "$pos$", impactNorm = "$impactNorm$" ("$VSize(impactVel)$")", 'SJP' );

	if( Level.TimeSeconds > NextDropCuePlayTime && DropCueName != "" )
	{
		if( DropCue == None )
		{
			DropCue = LoadSound( DropCueName );
		}

		if( DropCue != None )
		{
			PlaySoundCue( DropCue, SLOT_None );
		}

		NextDropCuePlayTime = Level.TimeSeconds + DROP_CUE_PLAY_INTERVAL;
	}
}

function InitDroppedPickupFor(Inventory Inv)
{
	Super.InitDroppedPickupFor( Inv );

	SetPhysics(PHYS_Falling);

	bAlwaysRelevant = false;
	bOnlyReplicateHidden = false;
	bUpdateSimulatedPosition = true;
    bDropped = true;
	bIgnoreEncroachers=false; // handles case of dropping stuff on lifts etc
	NextDropCuePlayTime = 0.25; // Delay the sound so it doesn't play if we collide with the actor that dropped it 

	m_flLastOwned = Level.TimeSeconds;
	
	//SDJ 07/09/2004: In MP we need dropped weapon's to disappear after a while.
	if (Level.NetMode == NM_StandAlone)
	{
		LifeSpan = 0;
	}
	else
	{
		LifeSpan = MP_DROPPED_WEAPON_MIN_SECONDS_BEFORE_DISAPPEAR;
	}
	
	bFixedRotationDir=false;
	bRotatetoDesired=false;
	Velocity = Inv.Velocity;
	//RotationRate = Inv.RotationRate;
	RotationRate.Yaw = 0;
	RotationRate.Pitch = 0;
	RotationRate.Roll = 0;
//	DesiredRotation.Yaw = Rotation.Yaw + (Rand(16000) - 8000);
	DesiredRotation.Yaw = 0;
	DesiredRotation.Pitch = 0;
	DesiredRotation.Roll = 0;
	
	AtRestStartTime = 0.0;
}

event Landed(vector HitLocation, Vector HitNormal)
{
	Super.Landed(HitLocation, HitNormal);

//	if (Level.NetMode != NM_Standalone)
//	{
		SetCollisionSize(default.CollisionRadius, CollisionHeight);
//	}
}

//=============================================================================
// Pickup state: this inventory item is sitting on the ground.

auto state Pickup
{
	// When touched by an actor.
	simulated function Touch( actor Other )
	{
		local PlayerController		aController;
		local bool					fState;
		local Weapon				AlreadyHas;

		local Inventory Copy;

		if (Other == None)
			return;

		//DHW + -- Added to supress pickup messages while mounted on a turret
		//      -- If you are a pawn and you are manning the turrent or preparing to mount the turret
		//      -- then bail out early and set your primary weapon select to false to dispell messages
		if (Other.IsA('gbxPawn') && 
			(gbxPawn(Other).bIsManningTurret || gbxPawn(Other).bHasStartedMountAnim))
		{	
			gbxPawn(Other).m_fPrimaryWeaponSelect = false;
			return;
		}
		//DHW -


		if (Pawn(Other) != None)
		{
			// This fix's problems when multiple players are touching the same weapon.
			// Only one player can be the m_aTouchPawn at a time.
			if (m_aTouchPawn != Pawn(Other))
				UnTouch(m_aTouchPawn);
			m_aTouchPawn = Pawn(Other);
		}
		
		//DHW + -- Throw out the weapon if the pawn has signaled that they wish to do so.  The throw is in 
		//      -- the touch to make sure the two operations (throw & pickup) are atomic.
		if (AnimPawn(Other).bthrowWeapon > 0.0f)
		{
			gbxPlayerController(Pawn(Other).controller).ServerThrowWeapon();
			AnimPawn(Other).bthrowWeapon = 0.0f;
		}
		//DHW -

		if (Level.NetMode != NM_Client)
		{
			if (m_aTouchPawn != None)
				AlreadyHas = Weapon(m_aTouchPawn.FindInventoryType(InventoryType));
			else
				AlreadyHas = None;

			// If touched by a player pawn, let him pick this up.
			if( (AlreadyHas != None) || ValidTouch(Other) )
			{
				if (Pawn(Other) != None && ValidTouch(Other) )
				{
					Copy = SpawnCopy(Pawn(Other));
					if (Copy != None)
					{
						AnnouncePickup(Pawn(Other));
						SetRespawn();
						Copy.PickupFunction(Pawn(Other));
					}
					else
					{
						log("Unable to create copy of pickup weapon!");
					}
				}
				fState = false;
			}
			else
				fState = true;
		}

		if (m_aTouchPawn != None)
		{
			aController = PlayerController(m_aTouchPawn.Controller);
			if (aController != None)
			{			
				if ((m_eWeaponType == WeaponPrimary) && (aController.myHUD != None))
				{
					if (Level.NetMode != NM_Client)
					{
						gbxPawn(Other).m_fPrimaryWeaponSelect = fState;				
					}

					//DHW+ -- Added a blocking check so that only the first weapon touched updates the name field
					if (!gbxPawn(Other).bhasWeaponName)
					{
						gbxPawn(Other).m_szWeaponName = default.PickupName;
						gbxPawn(Other).bhasWeaponName = true;
					}
					//DHW-
				}
				else if ((m_eWeaponType == WeaponTrophy) && (aController.myHUD != None))
				{			
					if (Level.NetMode != NM_Client)
					{
						gbxPawn(Other).m_fTrophySelect = fState;
					}
				}
			}
		}
	
	}

	// When touched by an actor.
	function UnTouch( actor Other )
	{
		local PlayerController	 aController;

		Super.UnTouch( Other );

		// Only if the actor untouching is the current m_aTouchPawn
		if (Other != m_aTouchPawn)
			return;

		if (Pawn(Other) != None)
			m_aTouchPawn = None;

		if (Pawn(Other) != None)
		{
			aController = PlayerController(Pawn(Other).Controller);

			if (aController != None)
			{
				if (m_eWeaponType == WeaponPrimary)
					gbxPawn(Other).m_fPrimaryWeaponSelect = false;
				else if (m_eWeaponType == WeaponTrophy)
					gbxPawn(Other).m_fTrophySelect = false;
			}
		}
	}

	function Tick(float DeltaTime)
	{
		// Disable this pickup item before we are destroyed.
		if( LifeSpan != 0.f && LifeSpan <= 5.0f )
		{
			if( m_aTouchPawn != None )
			{
				UnTouch( m_aTouchPawn );
			}

			GotoState( 'AboutToDie' );
		}
		else
		{
			if (m_aTouchPawn != None)
			{
				Touch( m_aTouchPawn );
			}
		}
	}

	//DHW + -- This code is intended to make machine guns black holes for weapon drops
	//      -- It has been temporarily removed pending the suppress message fix
	//function BeginState()
	//{
	//	local gbxContextUseTrigger T;

	//	if ( bDropped )
 //       {
	//		foreach AllActors( class'gbxContextUseTrigger', T )
	//		{
	//			if ( T.m_eUseType == UseMG42 && VSizeIgnoreZ( Location - T.Location ) <= T.CollisionRadius )
	//				GotoState('FadeOut');
	//		}
	//	}
	//}
	//DHW -

	function BeginState()
	{
		Super.BeginState();
		// BB - Check to see if the weapon is already in water when it is thrown
		if(PhysicsVolume.bWaterVolume)
			bInWater=true;
	}


	function Timer()
	{
	}
}

state FallingPickup
{
	function Tick( float DeltaTime )
	{
		local PhysicsVolume V;
		local Vector HitLoc, HitNormal;

		Super.Tick( DeltaTime );
		
		// BB - If the weapon falls into a water volume spawn the ripple at the top
		//		of the volume and play the sound.

		if(!bInWater)
		{
			ForEach TouchingActors(class'PhysicsVolume',V)
			{
				if ( V.bWaterVolume )
				{
					//PlaySound(WaterStep, SLOT_Interact, 1, false, 75.0, 1.0);
					
					//Create water ring at the top of the water volume
					if(!V.TraceThisActor(HitLoc, HitNormal,Location, Location+500*vect(0,0,1.0)))
					{
							if( DropWaterCue == None )
							{
								DropWaterCue = LoadSound( DropWaterCueName );
							}

							if( DropWaterCue != None )
							{
								PlaySoundCue( DropWaterCue, SLOT_None );
							}


							Spawn(class'gbxEffects.WaterSplashLarge',,,HitLoc,rot(16384,0,0));
							bInWater=true;
					}
				}
			
			}
		
		}
		// -BB

		// Detect when we're at rest after karma simulation.  For non-karma (MP) mode, see Engine.Pickup.Landed().
		if( AtRestStartTime > 0.0 )
		{
			if( Level.TimeSeconds - AtRestStartTime > KARMA_ATREST_TIME )
			{
				// Log( "****SJP: "$Self.Name:  $" Now at rest, moving to the 'Pickup' state.", 'SJP' );
				SetPhysics( PHYS_None );
				GotoState( 'Pickup' );
			}
		}
	}
}

state AboutToDie
{
	function BeginState()
	{
		Super.BeginState();
		bHidden = true;
	}
	function Timer(){}
	function Touch( Actor other ){}
	function UnTouch( Actor other ){}
}

function float PlaySpawnEffect()
{
// GBX:PAD: Removing EnhancedReSpawn effect script
//	spawn( class 'EnhancedReSpawn',self,, Location );
	return 0.3;
}

function PickupItem( Pawn aPawn )
{
	local Inventory Copy;

	Copy = SpawnCopy(aPawn);
	AnnouncePickup(aPawn);
    SetRespawn();
	Copy.PickupFunction(aPawn);
}

event Trigger(actor Other, Pawn EventInstigator)
{
	bDisabled = !bDisabled;
}

function AddPhysics( Pawn LastOwner, optional vector StartingVelocity )
{
	// This is not the epitomy of elegance, but by building a new KarmaParms object in defaultproperties,
	// we were experiencing random crashes when the pickup object was created.  Creating the new KarmaParams
	// object here seems to have licked that problem.  I'll take fugliness over crashing anyday.
	KParams = new(Self,"PickupKarmaParams")class'KarmaParams';

	if( KParams != None && KarmaParams(KParams) != None )
	{
		KarmaParams(KParams).KMass=1.0;
		KarmaParams(KParams).KStartEnabled=false;
	        KarmaParams(KParams).bHighDetailOnly=false;
	        KarmaParams(KParams).KFriction=0.75000;
	        KarmaParams(KParams).KRestitution=0.0; //0.020000;
		KarmaParams(KParams).bKStayUpright=false;
		KarmaParams(KParams).KLinearDamping=0.2;
		KarmaParams(KParams).KAngularDamping=0.6; //0.25
		KarmaParams(KParams).KVelDropBelowThreshold=5.0;
		KarmaParams(KParams).KImpactThreshold=100.0;
		KarmaParams(KParams).KBuoyancy=0.2;
		KarmaParams(KParams).bDoSafeTime=true;
		KarmaParams(KParams).KStartLinVel = StartingVelocity;
		KarmaParams(KParams).KStartAngVel = Normal( Location - (LastOwner.Location + LastOwner.EyePosition()) ) * 256.0;
		KarmaParams(KParams).bKNonSphericalInertia=false;

		bCollideWorld = False;

		SetPhysics(PHYS_Karma);

		KWake();
	}
}

// GBX:SJP: need to clear the m_aTouchPawn when the weapon goes to sleep, otherwise if weapon respawn is true, the weapon will be automatically picked up by the Tick()
// function in 'state Pickup', regardless of where the weapon is in the world.
State Sleeping
{
	function BeginState()
	{
		m_aTouchPawn = None;
		bHidden = true;
	}
}

defaultproperties
{
	CollisionRadius=+0075.000000
	CollisionHeight=+008.000000

	MessageClass=class'PickupMessagePlus'
	Physics=PHYS_None

	bDisabled=false

	DropCueName="GEAR.DROPRIFLE"
	DropWaterCueName="IMPACTS.SPLASH_LARGE"
	NextDropCuePlayTime=0.0

	bProjTarget=True
	bBlockActors=false
	bBlockPlayers=False
	bWorldGeometry=False
	bBlockKarma=true
	bCollideActors=true
	bCollideWorld=True
}
