class AnimNotify_RearmWeapon extends AnimNotify_Scripted;



var() name		BoneName;

simulated function RearmWeaponFromPawn(AnimPawn P)
{
	if (P != None)
	{
		P.RearmWeapon( BoneName );
	}
}

event Notify( Actor Owner )
{
	if (Owner.IsA('AnimPawn'))
	{
		RearmWeaponFromPawn( AnimPawn(Owner) );
	}
}
