class WeaponAttachment extends InventoryAttachment
	native
	nativereplication;



const WEAP_StateFiring = 1;
const WEAP_StateMelee = 2;
const WEAP_StateReload = 3;
const WEAP_StateThrow = 4;
const WEAP_StateDeploy = 5;
const WEAP_StateHolster = 6;

var		byte	FlashCount;			// when incremented, draw muzzle flash for current frame
var		byte	SpawnHitCount;		// when incremented, spawn hit effect at mHitLocation
var		bool	bAutoFire;			// When set to true.. begin auto fire sequence (used to play looping anims)
var		int		FiringMode;			// replicated to identify what type of firing/reload animations to play
var		float	FiringSpeed;		// used by human animations to determine the appropriate speed to play firing animations
var		vector  mHitLocation;		// used for spawning hit effects client side


// GBX:naj - added 8/12/03
// GBX:sjp - update 10/18/03
var	Name	MuzzleTagName;			// Name of attachment tag that defines the muzzle location in 3rd person
var Name	ViewMuzzleTagName;		// Name of attachment tag that defines the muzzle location in 1st person

var	Name	ChamberTagName;			// Name of attachment tag that defines the chamber location in 3rd person
var Name	ViewChamberTagName;		// Name of attachment tag that defiens the chamber location in 1st person

var Vector	StaticMuzzleOffset;
var float	StaticMuzzleCrouchHeightAdjust;

// PSV: 7/7/2005 Moved here from AttachmentDEMG42_
var Vector MuzzleOffset;

replication
{
	// Things the server should send to the client.
	reliable if( bNetDirty && !bNetOwner && (Role==ROLE_Authority) )
		FlashCount, FiringMode, bAutoFire;

	reliable if ( bNetDirty && (Role==ROLE_Authority) )
		mHitLocation, SpawnHitCount;
}

simulated function Destroyed()
{
	Instigator = None;  // prevent references to/in destroyed objects
	SetOwner(None);

    Super.Destroyed();
}

simulated function HitEffectNotify(Effects e);

/*
ThirdPersonEffects called by Pawn's C++ tick if FlashCount incremented
becomes true
OR called locally for local player
*/
simulated event ThirdPersonEffects()
{
	// spawn 3rd person effects

	// have Pawn play firing anim
	if ( Instigator != None )
		Instigator.PlayFiring(1.0,FiringMode);
}

// GBX:naj - added 8/12/03
simulated function Vector GetMuzzleLocationWorld()
{
	local Coords C;
	local Vector vecLoc;

	if ( Instigator.IsFirstPerson() )
	{
		C = Instigator.Weapon.GetAttachmentTagWorldCoords( ViewMuzzleTagName );
		return C.Origin;
	}
	else
	{
		if (Instigator.DrawType == DT_StaticMesh)
		{
			vecLoc = Instigator.Location + (Vector(Instigator.Rotation) * StaticMuzzleOffset.X);
			vecLoc.Z = vecLoc.Z + StaticMuzzleOffset.Z;
			if (Instigator.bIsCrouched)
				vecLoc.Z = vecLoc.Z + StaticMuzzleCrouchHeightAdjust;
			return vecLoc;
		}
		else
		{
			C = Instigator.GetAttachmentTagWorldCoords( MuzzleTagName );
			return C.Origin;
		}
	}
}

// GBX:SJP - use this for things like ejected shells
simulated function Vector GetChamberLocationWorld()
{
	local Coords C;
	local Vector vecLoc;

	if ( Instigator.IsFirstPerson() )
	{
		C = Instigator.Weapon.GetAttachmentTagWorldCoords( ViewChamberTagName );
		return C.Origin;
	}
	else
	{
		if (Instigator.DrawType == DT_StaticMesh)
		{
			vecLoc = Instigator.Location + (Vector(Instigator.Rotation) * StaticMuzzleOffset.X);
			vecLoc.Z = vecLoc.Z + StaticMuzzleOffset.Z;
			if (Instigator.bIsCrouched)
				vecLoc.Z = vecLoc.Z + StaticMuzzleCrouchHeightAdjust;
			return vecLoc;
		}
		else
		{
			C = Instigator.GetAttachmentTagWorldCoords( ChamberTagName );
			return C.Origin;
		}
	}
}

// GBX:PAD: a hook for letting the attachment set up properties for the Pawn it's attached to.
simulated function SetupInstigatorProperties()
{
}

// From UT2k3 2004-08-16 JWS
/* UpdateHit
- used to update properties so hit effect can be spawn client side
*/
event UpdateHit(Actor HitActor, vector HitLocation, vector HitNormal, material HitMaterial, bool HitWater);

simulated function DoImpactEffects();

defaultproperties
{
	bReplicateInstigator=true
	FiringSpeed=+1.0
    bActorShadows=true

	MuzzleTagName=rifle_muzzle
	ChamberTagName=rifle_chamber
	ViewMuzzleTagName=view_muzzle
	ViewChamberTagName=view_chamber

	StaticMuzzleOffset=(X=150.000000,Y=0.0000,Z=55.0000)
	StaticMuzzleCrouchHeightAdjust=-30.0f

	bAlphaFogable=True
    bAlphaFogBlend=true
}
