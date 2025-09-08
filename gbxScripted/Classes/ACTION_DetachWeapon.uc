class ACTION_DetachWeapon extends ScriptedAction;



var(Action) name		BoneName;

simulated function DetachWeaponFromPawn(AnimPawn P)
{
	if (P != None)
	{
		P.DetachWeapon( BoneName );
	}
}

function bool InitActionFor(ScriptedController C)
{
	if (C.Pawn.IsA('AnimPawn'))
	{
		DetachWeaponFromPawn( AnimPawn(C.Pawn) );
	}

	return false;
}

defaultproperties
{
}
