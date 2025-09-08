class ACTION_ReattachWeapon extends ScriptedAction;



var(Action) name		BoneName;

simulated function ReattachWeaponFromPawn(AnimPawn P)
{
	if (P != None)
	{
		P.ReattachWeapon( BoneName );
	}
}

function bool InitActionFor(ScriptedController C)
{
	if (C.Pawn.IsA('AnimPawn'))
	{
		ReattachWeaponFromPawn( AnimPawn(C.Pawn) );
	}

	return false;
}

defaultproperties
{
	BoneName="rifle_hold"
}
