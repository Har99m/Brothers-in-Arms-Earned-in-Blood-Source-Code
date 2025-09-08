class AnimNotify_DisarmWeapon extends AnimNotify_Scripted;



var() name		BoneName;

simulated function DisarmWeaponFromPawn(AnimPawn P)
{
	if (P != None)
	{
		P.DisarmWeapon( BoneName );
	}
}

event Notify( Actor Owner )
{
	if (Owner.IsA('AnimPawn'))
	{
		DisarmWeaponFromPawn( AnimPawn(Owner) );
	}
}
