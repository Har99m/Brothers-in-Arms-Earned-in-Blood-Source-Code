//=============================================================================
// Main AI controller for the Pak 88 Loader.
//
// Author: Nick Chinnici 
// Gearbox Software.
//=============================================================================

class FireDEPAK88_ extends InstantFire;

var class<gbxMuzzleFlash> MuzzleFlashClass;

var float	ShellVelocity;

//---------------------------------------------------------
//	PostNetBeginPlay
//---------------------------------------------------------
function PostNetBeginPlay()
{

	Super.PostNetBeginPlay();
}

function PlayFiring()
{
	if (!WeapDEPAK88_(Weapon).OKToFire())
		return;  //NAC: it is not ok to fire, we have not given the player time to get back on his feet
	Super.PlayFiring();

	// DANGER: Super's version of this function MIGHT play the animation if you're in first-person mode.
	Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);

	WeapDEPAK88_( Weapon ).PlayFiring();
	Spawn( MuzzleFlashClass,,, Weapon.GetBoneCoords('Barrel_01').origin, TurretWeapon( Weapon ).GetFireRotation() );
	WeapDEPAK88_( Weapon ).PlayReloading();
}

function StopFiring()
{	
	Super.StopFiring();
}


function DoFireEffect()
{
	local ProjectileDEPAK88_ aShell;
	local Rotator Aim;
	local Vector StartTrace;
	local int bSkipDoTrace;

	if (!WeapDEPAK88_(Weapon).OKToFire())
		return;  //NAC: it is not ok to fire, we have not given the player time to get back on his feet

	StartTrace = Weapon.GetBoneCoords('Barrel_01').origin;

	if (gbxPawn(Instigator) != None)
		gbxPawn(Instigator).LastAimRotator = Aim;
		
	Aim = AdjustAimNew( StartTrace, bSkipDoTrace );
	spawn(class'Pak88SmokeAndDust', None,, StartTrace, TurretWeapon( Weapon ).GetFireRotation());
	aShell = Spawn( class'ProjectileDEPAK88_',,, StartTrace, Aim );
	aShell.LaunchingWeapon = Weapon;
}


simulated function PlayReloading()
{
	if ( Weapon.IsReloading() )
		return;
	

	WeapDEPAK88_( Weapon ).PlayReloading();

    // TBD: reloading sound here

	Weapon.ClientState = WS_Reloading;
	bIsReloading = true;

	if (WeaponAttachment(Weapon.ThirdPersonActor) != None)
		Weapon.IncrementFlashCount(WeaponAttachment(Weapon.ThirdPersonActor).WEAP_StateReload);	
}


function float MaxRange()
{
	return 18000;
}

function DoTrace(Vector Start, Rotator Dir, optional out Vector End, optional out Vector EndDir)
{
}

defaultproperties
{
	AmmoClass=class'AmmoDEFlakvierling'
	MuzzleFlashClass=class'MuzzleFlashPak88_'
	
	FireAnim=Fire
	FireAnimRate=1.0
	AmmoPerFire=1

	AIFireRateSP=9.0
	AIFireRateMP=9.0

	TraceRange=18000

	FireSoundName="W_88GUN.FIRE"

	ShellVelocity = 2000;

}
