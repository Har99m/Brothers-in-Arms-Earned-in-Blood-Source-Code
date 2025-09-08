class ACTION_Reload extends ScriptedAction;



function bool InitActionFor(ScriptedController C)
{
	if ((C.Pawn == None) || (C.Pawn.Weapon == None))
		return false;

	if ( (C.Pawn != None) && (C.Pawn.Weapon != None) )
		C.Pawn.Weapon.ClientForceReload();
	return false;
}

defaultproperties
{
}

