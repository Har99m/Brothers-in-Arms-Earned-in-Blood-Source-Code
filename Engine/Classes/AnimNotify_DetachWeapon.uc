class AnimNotify_DetachWeapon extends AnimNotify_Scripted;



var() name		BoneName;

simulated function DetachWeaponFromPawn(AnimPawn P)
{
	if (P != None)
	{
		P.DetachWeapon( BoneName );
	}
}

event Notify( Actor Owner )
{
	if (Owner.IsA('AnimPawn'))
	{
		DetachWeaponFromPawn( AnimPawn(Owner) );
	}
}
