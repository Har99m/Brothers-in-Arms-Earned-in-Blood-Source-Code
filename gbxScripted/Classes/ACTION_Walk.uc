class ACTION_Walk extends ScriptedAction;



function bool InitActionFor(ScriptedController C)
{
	C.Pawn.ShouldCrouch(false);
//	if (WargamePawn(C.Pawn) != None)
//		WargamePawn(C.Pawn).SetCreeping(false);
	C.Pawn.SetWalking(true);
	return false;
}

defaultproperties
{
	ActionString="walk"
	bValidForTrigger=false
}
