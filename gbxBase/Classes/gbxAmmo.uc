// ====================================================================
//  Class:  gbxBase.gbxAmmo
//
//  <Enter a description here>
//
// (c) 2001, Epic Games, Inc - All Rights Reserved
// ====================================================================

class gbxAmmo extends Ammunition
		Abstract;




//---------------------------------------------------------
// Variables
//---------------------------------------------------------
var float					WeaponFovKick;			// How much FOVAngle should be adjusted when a shot is fired
var float					WeaponFovKickZoomed;	// How much FOVAngle should be adjusted when a shot is fired when zoomed in
var vector					WeaponKick;				// How much Pitch (Z) and Yaw (X) are applied when a shot is fired.  Negative Values apply
var vector					WeaponKickMin;			// Randomized min Pitch (Z) and Yaw (X) are applied when a shot is fired.  Negative Values apply
var vector					WeaponKickMax;			// Randomized max Pitch (Z) and Yaw (X) are applied when a shot is fired.  Negative Values apply
var vector					WeaponKickZoomed;		// How much Pitch (Z) and Yaw (X) are applied when a shot is fired when zoomed.  Negative Values apply
var vector					WeaponKickZoomedMin;	// Randomized min Pitch (Z) and Yaw (X) are applied when a shot is fired when zoomed.  Negative Values apply
var vector					WeaponKickZoomedMax;	// Randomized max Pitch (Z) and Yaw (X) are applied when a shot is fired when zoomed.  Negative Values apply
var float					KickRecoverRate;		// How fast the kick should move back to center
var float					KickRecoverRateZoomed;	// How fast the kick should move back to center when zoomed
var EWeaponCategory			WeaponCategory;			// GBX:naj - added 5/13/03 - Used with the material-types system to determine what kind of impact to spawn.
var class<gbxWeaponShells>	AmmoShellClass;			// A class for the shell casing for this type of ammo
var class<gbxBulletTracer>	BulletTracerClass;		// A class for the bullet tracers for this type of ammo
var() bool					bUnlimited;				// Unlimited ammo doesn't deplete.
var() bool					bUnlimitedForAI;		// This ammo is unlimited when AI guys use it.
var() bool					bRandomizeWeaponKick;	// WeaponKick and WeaponKickZoomed are randomized slightly (using WeaponKickMin/WeaponKickMax and WeaponKickZoomedMin WeaponKickZoomedMax)

simulated function ApplyKick()
{
	local float diff_x, diff_y, diff_z;
	local vector v_kick;

	if ( gbxPawn(Instigator) != None )
	{
		if (gbxWeapon(Instigator.Weapon).m_fZoomed)
		{
			if (bRandomizeWeaponKick)
			{
				diff_x = WeaponKickZoomedMax.x - WeaponKickZoomedMin.x;
				diff_y = WeaponKickZoomedMax.y - WeaponKickZoomedMin.y;
				diff_z = WeaponKickZoomedMax.z - WeaponKickZoomedMin.z;

				v_kick.x = WeaponKickZoomedMin.x + FRand() * diff_x;
				v_kick.y = WeaponKickZoomedMin.y + FRand() * diff_y;
				v_kick.z = WeaponKickZoomedMin.z + FRand() * diff_z;
			}
			else
			{
				v_kick = WeaponKickZoomed;
			}

			gbxPawn(Instigator).ClientKickView( v_kick, KickRecoverRate, WeaponFovKickZoomed );
		}
		else  // else, not zoomed
		{
			if (bRandomizeWeaponKick)
			{
				diff_x = WeaponKickMax.x - WeaponKickMin.x;
				diff_y = WeaponKickMax.y - WeaponKickMin.y;
				diff_z = WeaponKickMax.z - WeaponKickMin.z;

				v_kick.x = WeaponKickMin.x + FRand() * diff_x;
				v_kick.y = WeaponKickMin.y + FRand() * diff_y;
				v_kick.z = WeaponKickMin.z + FRand() * diff_z;
			}
			else
			{
				v_kick = WeaponKick;
			}

			gbxPawn(Instigator).ClientKickView( v_kick, KickRecoverRate, WeaponFovKick );
		}
	}
}

simulated function bool UseAmmo(int AmountNeeded, optional bool bAmountNeededIsMax)
{
	if ( bUnlimited || ( bUnlimitedForAI && AIController( Instigator.Controller ) != None ))		// TODO safe to ignore bAmountNeededIsMax?
	{
		return true;
	}
	else return Super.UseAmmo( AmountNeeded, bAmountNeededIsMax );
}

function bool HandlePickupQuery( Pickup Item )
{
    local Ammo A;
    local int AdjustedAmount;

    A = Ammo( Item );

    if( A == None )
        return( Super.HandlePickupQuery( Item ) );

    if( AmmoAmount == MaxAmmo )
        return( true );

    AddAmmo( A.AmmoAmount );

	if ( Inventory != None )
	    Inventory.HandlePickupQuery( Item );

    // Only BulletAmmo will announce and SetRespawn
    AdjustedAmount = A.AmmoAmount;
    if( MaxAmmo > default.MaxAmmo ) // ammo affinity
    {
        AdjustedAmount = Ceil(float(AdjustedAmount) * MaxAmmo / default.MaxAmmo);
    }
//	A.AnnouncePickup(Pawn(Owner), AdjustedAmount);
    Item.SetRespawn();

	return( true );
}

defaultproperties
{
	WeaponFovKick=0.0
	WeaponFovKickZoomed=0.0
	WeaponKick=(x=0,y=0,z=0)
	WeaponKickMin=(x=0,y=0,z=0)
	WeaponKickMax=(x=0,y=0,z=0)
	WeaponKickZoomed=(x=0,y=0,z=0)
	WeaponKickZoomedMin=(x=0,y=0,z=0)
	WeaponKickZoomedMax=(x=0,y=0,z=0)
	WeaponCategory=WC_None
	KickRecoverRate = 3.0;
	KickRecoverRateZoomed = 5.0;
	bRandomizeWeaponKick=false

	bUnlimitedForAI=true

	bReplicateInstigator=true
}
