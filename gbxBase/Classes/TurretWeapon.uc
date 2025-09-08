//=============================================================================
// Base class for stationary turret-mounted weapons such as the MG42 and
// the Browning .30 cal.
//
// Author: Neil Johnson, Gearbox Software.
//=============================================================================
class TurretWeapon extends gbxWeapon
	abstract
	native;


//---------------------------------------------------------
// Variables
//---------------------------------------------------------
var EJobType		PlayersJob;
var Sound			FireLoopSound;
var String			FireLoopSoundName;
var Sound			StereoFireLoopSound;
var String			StereoFireLoopSoundName;
var	int				FireLoopSoundHandle;
var Sound			FireOneBulletSound;
var String			FireOneBulletSoundName;
var Sound			StereoFireOneBulletSound;
var String			StereoFireOneBulletSoundName;

var	bool			bIgnoreSuppression;
var bool			bTurretEnabled;
var bool			bHasBlownUp;
var bool			bUseShotProtection;
var float			Zone1OuterRadius,				// Distances defining three 'kill zones' for the turret.
					Zone2OuterRadius,				// (Zone 1 == closest to turret; Zone 3 == farthest).
					Zone3OuterRadius;
var float			NoShotProtectionDist;			// Distance outside of which attackers cannot hit the gunner.
var float			ShotProtectionCosTheta;
var float			EnemyTooCloseDist;
var const float		DistanceThresh;					// Max acceptable distance from the mount point before mounting.
var const Vector	MountOffset;					// Location relative to this weapon at which a Pawn should be in order to mount the weapon.

var EMountAction	MyMountAction, MyDismountAction;

var gbxContextUseTrigger	MyTNTTrigger;
var bool					bIsTNTPlanted;	// GBX:RSC - add TNT polling

// GBX:RSC - add TNT polling
function bool HasTNTBeenPlanted()
{
	log( "TurretWeapon::HasTNTBeenPlanted() returned " $ bIsTNTPlanted, 'RSC' );
	return bIsTNTPlanted;
}

function NotifyTNTPlanted( bool IsPlanted )
{
	log( "TurretWeapon::NotifyTNTPlanted() - " $ IsPlanted, 'RSC' );
	bIsTNTPlanted = IsPlanted;
}

function EJobType GetPlayerJobName()
{
	return PlayersJob;
}

// Has this turret been claimed by someone?
function bool HasPendingGunner();

// Is this turret being used?
function bool IsInUse();

// Claim the turret.
//function ClaimAsGunner( gbxPawn gbxP );

// Claimed successfully?
function bool HasClaimedAsGunner( gbxPawn gbxP );

// Make the turret weapon rotate to face a particular rotation.
function FaceRotation( Rotator Rot );

// Set up a pawn in preparation to mount this weapon.
function PreparePawnToMount(gbxPawn gbxP);

// Perform the actual mounting (after the mount animation has finished).
function CompleteMount( gbxPawn gbxP );

// Do weapon-specific logic to undo setup actions if the mount failed.
function MountFailed( gbxPawn gbxP );

// Set up a pawn in preparation to dismount this weapon.
function PreparePawnToDismount( gbxPawn gbxP );

// Clean up after dismounting.
function CompleteDismount( gbxPawn gbxP );

// Report that the pawn manning this weapon has died.
function GunnerDied( gbxPawn gbxP );

// Return the mount point in worldspace.
//function Vector GetMountPoint();

function ActorLite GetMountPoint();

function bool TryToPlaceGunner( gbxPawn TheGunner ) { return false; }

// Determine if close enough to begin mount.
function bool IsCloseEnoughToMount( Vector PawnLocation );

// Determine if facing correct direction to begin mount.
function bool IsFacingRightDirection( gbxPawn gbxP );

simulated function SpecialCalcView( gbxPawn thePawn, out actor ViewActor, out vector CameraLocation, out rotator CameraRotation );

// For use with player pawns; get the current direction of fire.
function Rotator GetFireRotation();

// Adjust the aim vector for error.
function Rotator AdjustAimSpecial( Ammunition Ammo, Vector ProjStart, Rotator AimRotator, int WeaponAimError );

// Called by TurretVolumes when pawns enter and leave the volumes.
function CandidateAcquired( gbxPawn Candidate );
function CandidateLost( gbxPawn Candidate );

function EMountAction GetMountAction() { return MyMountAction; }
function EMountAction GetDismountAction() { return MyDismountAction; }

event bool IsZoomed();

function Vector GetBaseVector();

function NotifyCrewMemberDied( gbxPawn gbxP );
function NotifyForceDismount( optional bool bDoNothingIfHumanControlled );
function PostRender( Canvas TheCanvas );

function ForceCrewDismount( optional Pawn InstigatedBy );

function bool PawnIsInCrew( Pawn P ) { return false; }

function bool NeverAllowShotProtectionFor( class<DamageType> DamageType ) { return true; }
function bool CanBeDestroyedBy( class<DamageType> DamageType ) { return false; }

//---------------------------------------------------------
//	EnableTurret
//---------------------------------------------------------
function EnableTurret( bool bEnabled )
{
	//Log( " TurretWeapon::EnableTurret() bEnabled="$bEnabled, 'MP' );
	bTurretEnabled = bEnabled;
}

//---------------------------------------------------------
//	IsEnabled
//---------------------------------------------------------
function bool IsEnabled()
{
	//Log( " TurretWeapon::IsEnabled() bTurretEnabled="$bTurretEnabled, 'MP' );
	return bTurretEnabled;
}

//---------------------------------------------------------
//	BlowUp
//---------------------------------------------------------
function SetBlownUp()
{
	bHasBlownUp = true;
	if ( MyTNTTrigger != None )
		MyTNTTrigger.Destroy();
}

//---------------------------------------------------------
//	BlowUp
//---------------------------------------------------------
function BlowUp( Pawn EventInstigator )
{
	bHasBlownUp = true;
	if ( MyTNTTrigger != None )
		MyTNTTrigger.Destroy();
}

//---------------------------------------------------------
//	HasBlownUp
//---------------------------------------------------------
function bool HasBlownUp()
{
	return bHasBlownUp;
}

//---------------------------------------------------------
//	AttachToPawn
//---------------------------------------------------------
simulated function AttachToPawn(Pawn P, optional bool bDontInitAttachment)
{
	// Most of the code here is copied as is from Inventory::AttachToPawn().
	// However, it skips over the AttachToPawn() stuff, because turret weapons
	// can't be attached.
	//
	if ( ThirdPersonActor == None )
	{
		ThirdPersonActor = Spawn(AttachmentClass,Owner);
		InventoryAttachment(ThirdPersonActor).InitFor(self);
	}

	ThirdPersonActor.SetLocation(P.Location);
	ThirdPersonActor.SetBase(P);

	gbxWeaponAttachment(ThirdPersonActor).SetAmmoType(FireMode[0].AmmoClass, FireMode[0].FlashEmitterClass);
}

//---------------------------------------------------------
//	TakeDamage
//---------------------------------------------------------
event TakeDamage( int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, class<DamageType> DamageType, optional name HitBoxName)
{
	if ( CanBeDestroyedBy( DamageType ) )
	{
		BlowUp( EventInstigator );
	}
}

//---------------------------------------------------------
//	RejectDamageRequest
//---------------------------------------------------------
function bool RejectDamageRequest( Pawn Shooter, Pawn Victim, class<DamageType> DamageType ) 
{ 
	local float DotVal;

	if ( !bUseShotProtection )
		return false;

	if ( !PawnIsInCrew( Victim ) )
		return false;

	// No rejection for heavy explosives.
	if ( NeverAllowShotProtectionFor( DamageType ) )
		return false;
	
	// Only reject requests for AI-controlled crew members.
	if ( !Victim.IsHumanControlled() )
	{		
		DotVal = Vector( Rotation ) Dot Normal( Shooter.Location - Victim.Location );
		if ( DotVal > ShotProtectionCosTheta && 
			 VSize( Shooter.Location - Victim.Location ) > NoShotProtectionDist )
		{
			return true;
		}
		else
		{
			return false;
		}
	}
	else
	{
		return false;
	}
}

function GetBestBurstLength( ESuppressionLevel SuppressionLevel, out float MinLen, out float MaxLen );
function GetBestPauseTime( ESuppressionLevel SuppressionLevel, out float MinLen, out float MaxLen );

function Vector GetViewOrigin()
{
	if ( Instigator != None )
		return Instigator.Location;
	else
		return Vect(0,0,0);
}

function ReloadFinished() {}

simulated function bool AttachBombToTurret(Pawn User, Vector AttachVector, Rotator AttachDir);

simulated function bool CanPlantBomb( Pawn User )
{
	return false;
}

function bool IsMachineGun() { return false; }
function bool IsAntiTank() { return false; }
function bool IsAntiAir() { return false; }
function bool IsPak88() { return false; }
function bool IsMortar() { return false; }
event bool TargetIsInMyConeOfFire( gbxPawn aTarget, optional bool bUseNarrowHysteresis ) { return false; }
function bool PointIsInMyConeOfFire( Vector TargetLoc, optional bool bUseNarrowHysteresis ) { return false; }

simulated function CalcOffsetWeaponCollision()
{
	local vector X,Y,Z, vecStart;
	
	GetAxes(Instigator.GetViewRotation(),X,Y,Z);
	vecStart = Location;
	vecStart.Z = GetFireStart(X, Y, Z).Z;
	OffsetWeaponCollision( vecStart, X, false );
//	OffsetWeaponCollision( Instigator.Location, X );

	if (m_fZoomed && (ClientState != WS_ZoomOut))
	{
		m_flDrawOffset = 0.0f;
	}
}

//=========================================================
//	Default Properties
//=========================================================
defaultproperties
{
	bHidden=false
	bOnlyOwnerSee=false
	bStationary=true

	bCollideActors=false
	bBlockActors=false
	bBlockPlayers=false
	bBlockKarma=false

	bWorldGeometry=false
	bHardAttach=true
	Physics=PHYS_Rotating

	m_eWeaponType=WeaponPrimary
	bSniping=false
	bCanThrow=false

	bTurretEnabled=true
	bIgnoreSuppression=false

	DistanceThresh=(X=0,Y=0,Z=0)
	ShotProtectionCosTheta=0.7071
	
	bIsTNTPlanted=false;
}
