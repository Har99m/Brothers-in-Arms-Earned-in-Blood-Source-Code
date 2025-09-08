//*********************************************************
// gbxWeaponShells.uc
//
// Author: Stephen Palmer
// 9/20/2003
//
// Base class for weapon shell objects.  Emitters that produce
// a shell casing for a specific weapon or weapon type.
//
//*********************************************************
class gbxWeaponShells extends gbxRepeatableEmitter
	transient;



function Destroyed() {

	if (Owner.IsA('gbxWeapon'))
		gbxWeapon(Owner).ShellsDestroyed();
	else
	if (Owner.IsA('gbxWeaponAttachment'))
		gbxWeaponAttachment(Owner).ShellsDestroyed();

	Super.Destroyed();
}

defaultproperties
{
	bNoDelete=false
    RemoteRole=ROLE_None
	bUnlit=true
	Mass=+4.0
	PlaySoundPct = .4
}
