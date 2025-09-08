class AnimNotify_ReattachWeapon extends AnimNotify_Scripted;



var() name		BoneName;

simulated function ReattachWeaponFromPawn(AnimPawn P)
{
	if (P != None)
	{
		P.ReattachWeapon( BoneName );
	}
}

event Notify( Actor Owner )
{
	if (Owner.IsA('AnimPawn'))
	{
		ReattachWeaponFromPawn( AnimPawn(Owner) );
	}
}

defaultproperties
{
	BoneName="weapon_bone"
}
